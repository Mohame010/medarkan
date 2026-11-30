import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:medarkan/core/config/screen_security_config.dart';

class SecureScreenShell extends StatefulWidget {
  const SecureScreenShell({required this.child, super.key});

  final Widget child;

  @override
  State<SecureScreenShell> createState() => _SecureScreenShellState();
}

class _SecureScreenShellState extends State<SecureScreenShell>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('medarkan/verification_security');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setSecure(false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setSecure(false);
    }
  }

  Future<void> _setSecure(bool enabled) async {
    try {
      await _channel.invokeMethod(enabled ? 'enable' : 'disable');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setSecure(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
