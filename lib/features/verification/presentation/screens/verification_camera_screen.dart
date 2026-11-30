import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_challenge_card.dart';

/// Returns the captured image path. A null result means the user cancelled.
class VerificationCameraScreen extends StatefulWidget {
  const VerificationCameraScreen({
    required this.slot,
    this.challengeCode,
    this.challengeExpiresAt,
    super.key,
  });

  final VerificationEvidenceSlot slot;
  final String? challengeCode;
  final DateTime? challengeExpiresAt;

  @override
  State<VerificationCameraScreen> createState() =>
      _VerificationCameraScreenState();
}

class _VerificationCameraScreenState extends State<VerificationCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _capturing = false;
  String? _error;
  int _generation = 0;
  Future<void> _pendingDispose = Future<void>.value();
  bool _initializing = false;
  bool _restartWhenReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  Future<void> _initialize() async {
    if (_initializing) {
      _restartWhenReady = true;
      return;
    }
    _initializing = true;
    final generation = ++_generation;
    CameraController? controller;
    try {
      await _pendingDispose;
      if (!mounted || generation != _generation) return;
      final previous = _controller;
      _controller = null;
      if (previous != null) await previous.dispose();
      if (!mounted || generation != _generation) return;
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('no_camera', '');
      final desiredLens = widget.slot.useFrontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back;
      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == desiredLens,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      await controller.lockCaptureOrientation();
      if (!mounted || generation != _generation) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _error = null;
      });
    } on CameraException {
      if (controller != null) await controller.dispose();
      if (mounted && generation == _generation) {
        setState(() => _error = 'camera');
      }
    } catch (_) {
      if (controller != null) await controller.dispose();
      if (mounted && generation == _generation) {
        setState(() => _error = 'camera');
      }
    } finally {
      _initializing = false;
      if (mounted && _restartWhenReady) {
        _restartWhenReady = false;
        _initialize();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      ++_generation;
      final controller = _controller;
      _controller = null;
      if (controller != null) _pendingDispose = controller.dispose();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _initialize();
    }
  }

  Future<void> _takePicture() async {
    final expiry = widget.challengeExpiresAt;
    if (expiry != null && !DateTime.now().isBefore(expiry)) {
      setState(() => _error = 'expired');
      return;
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final image = await controller.takePicture();
      if (mounted) Navigator.of(context).pop(image.path);
    } on CameraException {
      if (mounted) setState(() => _error = 'camera');
    } catch (_) {
      if (mounted) setState(() => _error = 'camera');
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++_generation;
    final controller = _controller;
    if (controller != null) _pendingDispose = controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(l10n.verificationActionCapture)),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.slot.showChallengeInCamera &&
                widget.challengeCode != null &&
                widget.challengeExpiresAt != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: VerificationChallengeCard(
                  code: widget.challengeCode!,
                  expiresAt: widget.challengeExpiresAt!,
                  compact: false,
                ),
              ),
            Expanded(
              child: Center(
                child: _error != null
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error == 'expired'
                                ? l10n.verificationSessionExpired
                                : l10n.verificationCameraUnavailable,
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _error == 'expired'
                                ? () => Navigator.of(context).pop()
                                : () {
                                    setState(() => _error = null);
                                    _initialize();
                                  },
                            child: Text(
                              _error == 'expired'
                                  ? l10n.verificationBackToDetails
                                  : l10n.retryButton,
                            ),
                          ),
                        ],
                      )
                    : controller == null || !controller.value.isInitialized
                    ? const CircularProgressIndicator()
                    : CameraPreview(controller),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Semantics(
                button: true,
                label: l10n.verificationActionCapture,
                child: IconButton.filled(
                  onPressed: _error == null && controller != null && !_capturing
                      ? _takePicture
                      : null,
                  icon: const Icon(Icons.camera_alt),
                  iconSize: 36,
                  tooltip: l10n.verificationActionCapture,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
