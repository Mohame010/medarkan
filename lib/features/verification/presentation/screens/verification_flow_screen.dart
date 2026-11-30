import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_capture_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_details_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_capture_screen.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_details_screen.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_intro_screen.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_status_screen.dart';

class VerificationFlowScreen extends StatefulWidget {
  const VerificationFlowScreen({
    this.initialPage = 0,
    this.kind = VerificationKind.practitioner,
    this.renew = false,
    super.key,
  });

  final int initialPage;
  final VerificationKind kind;
  final bool renew;

  @override
  State<VerificationFlowScreen> createState() => _VerificationFlowScreenState();
}

class _VerificationFlowScreenState extends State<VerificationFlowScreen> {
  late final PageController _controller;
  VerificationDocument? _document;
  int _detailsRevision = 0;
  int _statusRevision = 0;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _controller = PageController(initialPage: widget.initialPage);
  }

  Future<void> _goTo(int page) async {
    if (!_controller.hasClients) return;
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  void _verificationStarted(VerificationDocument document) {
    setState(() => _document = VerificationDocument(
      type: document.type,
      registrationNumber: document.registrationNumber,
      branchId: document.branchId,
      claimedExpiryDate: document.claimedExpiryDate,
      claimedExpiryYear: document.claimedExpiryYear,
      renew: widget.renew,
    ));
    _goTo(2);
  }

  void _showDetails() {
    setState(() {
      _document = null;
      _detailsRevision++;
    });
    _goTo(1);
  }

  void _showStatus() {
    setState(() => _statusRevision++);
    _goTo(3);
  }

  void _handleBack() {
    switch (_currentPage) {
      case 1:
        _goTo(0);
        return;
      case 2:
        _showDetails();
        return;
      default:
        return;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentPage == 0 || _currentPage == 3,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (page) => setState(() => _currentPage = page),
        children: [
          VerificationIntroScreen(
            key: const ValueKey('verification-intro'),
            onNext: () => _goTo(1),
          ),
          BlocProvider(
            key: ValueKey('verification-details-$_detailsRevision'),
            create: (_) => sl<VerificationDetailsCubit>(param1: widget.kind)..load(),
            child: VerificationDetailsScreen(onStarted: _verificationStarted),
          ),
          _DocumentStep(
            document: _document,
            childBuilder: (document) => BlocProvider(
              key: ValueKey('verification-capture-$_detailsRevision'),
              create: (_) => sl<VerificationCaptureCubit>(param1: document),
              child: VerificationCaptureScreen(onSubmitted: _showStatus),
            ),
          ),
          BlocProvider(
            key: ValueKey('verification-status-$_statusRevision'),
            create: (_) => sl<VerificationStatusCubit>(param1: widget.kind)..load(),
            child: VerificationStatusScreen(
              onDraft: _showDetails,
              onRestart: _showDetails,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentStep extends StatelessWidget {
  const _DocumentStep({required this.document, required this.childBuilder});

  final VerificationDocument? document;
  final Widget Function(VerificationDocument document) childBuilder;

  @override
  Widget build(BuildContext context) {
    final selected = document;
    return selected == null
        ? const Scaffold(body: Center(child: CircularProgressIndicator()))
        : childBuilder(selected);
  }
}
