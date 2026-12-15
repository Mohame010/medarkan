import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/features/applications/domain/entities/google_drive_cv_link.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ApplicationCvScreen extends StatefulWidget {
  const ApplicationCvScreen({required this.url, super.key});
  final String url;

  @override
  State<ApplicationCvScreen> createState() => _ApplicationCvScreenState();
}

class _ApplicationCvScreenState extends State<ApplicationCvScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!GoogleDriveCvLink.isValid(widget.url) || widget.url.isEmpty) {
      _failed = true;
      return;
    }
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.disabled)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              Uri.tryParse(request.url)?.host == 'drive.google.com'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (_) {
            if (mounted) {
              setState(() {
                _loading = false;
                _failed = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.applicationsCvOpen)),
    body: _failed
        ? Center(child: Text(context.l10n.applicationsCvUnavailable))
        : Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_loading) const Center(child: CircularProgressIndicator()),
            ],
          ),
  );
}
