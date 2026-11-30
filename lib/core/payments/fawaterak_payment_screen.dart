import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FawaterakPaymentResult {
  const FawaterakPaymentResult({
    required this.isSuccess,
    this.isCancelled = false,
    this.isPending = false,
    this.invoiceId,
    this.errorMessage,
  });

  final bool isSuccess;
  final bool isCancelled;
  final bool isPending;
  final String? invoiceId;
  final String? errorMessage;

  factory FawaterakPaymentResult.success(String? invoiceId) =>
      FawaterakPaymentResult(isSuccess: true, invoiceId: invoiceId);

  factory FawaterakPaymentResult.failed(String? message) =>
      FawaterakPaymentResult(isSuccess: false, errorMessage: message);

  factory FawaterakPaymentResult.pending(String? invoiceId) =>
      FawaterakPaymentResult(
        isSuccess: false,
        isPending: true,
        invoiceId: invoiceId,
      );

  const FawaterakPaymentResult.cancelled()
    : isSuccess = false,
      isCancelled = true,
      isPending = false,
      invoiceId = null,
      errorMessage = null;
}

class FawaterakPaymentScreen extends StatefulWidget {
  const FawaterakPaymentScreen({
    super.key,
    required this.paymentUrl,
    required this.orderId,
    required this.checkPaymentStatus,
    this.invoiceId,
  });

  final String paymentUrl;
  final String orderId;
  final Future<bool> Function() checkPaymentStatus;
  final String? invoiceId;

  @override
  State<FawaterakPaymentScreen> createState() => _FawaterakPaymentScreenState();
}

class _FawaterakPaymentScreenState extends State<FawaterakPaymentScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _isLoading = true;
  bool _isVerifying = false;
  bool _isStatusCheckInFlight = false;
  bool _isConfirmationDelayed = false;
  bool _hasFinished = false;
  Timer? _pollTimer;

  static const String _defaultSuccessUrl = 'medarkan.app/fawaterak/success';
  static const String _defaultPendingUrl = 'medarkan.app/fawaterak/pending';
  static const String _defaultFailUrl = 'medarkan.app/fawaterak/fail';
  static const String _defaultCancelUrl = 'medarkan.app/fawaterak/cancel';

  @override
  void initState() {
    super.initState();
    _initWebView();
    _startStatusPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startStatusPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      if (_hasFinished || !mounted) {
        timer.cancel();
        return;
      }
      await _checkStatusSilently();
    });
  }

  Future<bool> _checkStatusSilently() async {
    if (_isStatusCheckInFlight || _hasFinished || !mounted) return false;
    _isStatusCheckInFlight = true;
    try {
      AppLogger.info(
        '[FawaterakPayment] polling started orderId=${widget.orderId} '
        'invoiceId=${widget.invoiceId}',
      );
      final isPaid = await widget.checkPaymentStatus();
      if (_hasFinished || !mounted) return false;
      if (isPaid) {
        _onPaymentSuccess();
        return true;
      }
    } catch (e, st) {
      AppLogger.warning(
        'Fawaterak status polling failed',
        error: e,
        stackTrace: st,
      );
    } finally {
      _isStatusCheckInFlight = false;
    }
    return false;
  }

  void _onPaymentSuccess() {
    _finish(FawaterakPaymentResult.success(widget.invoiceId));
  }

  void _finish(FawaterakPaymentResult result) {
    if (_hasFinished || !mounted) return;
    _pollTimer?.cancel();
    setState(() {
      _hasFinished = true;
      _isVerifying = false;
      _isConfirmationDelayed = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _progress = progress;
                if (progress >= 100) {
                  _isLoading = false;
                }
              });
            }
          },
          onPageStarted: (String url) {
            _checkRedirect(url);
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            _checkRedirect(url);
          },
          onNavigationRequest: (NavigationRequest request) {
            final handled = _checkRedirect(request.url);
            if (handled) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            AppLogger.warning('Fawaterak WebView Error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  bool _checkRedirect(String url) {
    if (_hasFinished) return true;

    final lowerUrl = url.toLowerCase();

    // 1. Redirect to success or pending URL
    if (lowerUrl.contains(_defaultSuccessUrl) ||
        lowerUrl.contains(_defaultPendingUrl) ||
        lowerUrl.contains('fawaterk.success') ||
        lowerUrl.contains('fawaterk.pending')) {
      _handleVerifyingRedirect();
      return true;
    }

    // 2. Redirect to fail URL
    if (lowerUrl.contains(_defaultFailUrl) ||
        lowerUrl.contains('fawaterk.fail')) {
      _finish(
        FawaterakPaymentResult.failed(context.l10n.fawaterakPaymentFailed),
      );
      return true;
    }

    // 3. Redirect to cancel URL
    if (lowerUrl.contains(_defaultCancelUrl) ||
        lowerUrl.contains('fawaterk.cancel')) {
      _finish(const FawaterakPaymentResult.cancelled());
      return true;
    }

    return false;
  }

  Future<void> _handleVerifyingRedirect() async {
    if (_isVerifying || _hasFinished) return;
    _pollTimer?.cancel();
    setState(() {
      _isVerifying = true;
      _isConfirmationDelayed = false;
    });

    // Give the provider webhook/status endpoint time to confirm the payment.
    for (var attempt = 0; attempt < 6; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      if (!mounted || _hasFinished) return;
      if (await _checkStatusSilently()) return;
    }

    if (mounted && !_hasFinished) {
      setState(() {
        _isVerifying = false;
        _isConfirmationDelayed = true;
      });
    }
  }

  void _returnWithPendingResult() {
    _finish(FawaterakPaymentResult.pending(widget.invoiceId));
  }

  Future<bool> _onWillPop() async {
    if (_hasFinished) return true;

    if (_isConfirmationDelayed) {
      _returnWithPendingResult();
      return false;
    }

    // Verify first before showing cancellation dialog
    final isPaid = await _checkStatusSilently();
    if (isPaid) return false;

    if (!mounted) return false;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.fawaterakCancelDialogTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          l10n.fawaterakCancelDialogBody,
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.fawaterakContinuePayment),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.fawaterakConfirmCancel),
          ),
        ],
      ),
    );

    if (shouldCancel == true) {
      _finish(const FawaterakPaymentResult.cancelled());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return PopScope(
      canPop: _hasFinished,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_hasFinished) {
          _onWillPop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.fawaterakSecureCheckout),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: l10n.fawaterakRefreshTooltip,
              onPressed: () async {
                final isPaid = await _checkStatusSilently();
                if (!isPaid && mounted) {
                  _controller.reload();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.cancelButton,
              onPressed: _onWillPop,
            ),
          ],
          bottom: _isLoading
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3.0),
                  child: LinearProgressIndicator(
                    value: _progress / 100.0,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  ),
                )
              : null,
        ),
        body: SafeArea(
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoading && _progress < 30)
                Container(
                  color: theme.colorScheme.surface,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.fawaterakConnecting,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_isVerifying)
                Container(
                  color: Colors.black45,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.xxl,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              l10n.fawaterakVerifyingPayment,
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (_isConfirmationDelayed)
                Container(
                  color: theme.colorScheme.surface,
                  padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.xxl,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              l10n.fawaterakConfirmationDelayedTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.fawaterakConfirmationDelayedBody,
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            FilledButton.icon(
                              onPressed: _handleVerifyingRedirect,
                              icon: const Icon(Icons.refresh),
                              label: Text(l10n.fawaterakCheckAgain),
                            ),
                            TextButton(
                              onPressed: _returnWithPendingResult,
                              child: Text(l10n.fawaterakReturnToRequests),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
