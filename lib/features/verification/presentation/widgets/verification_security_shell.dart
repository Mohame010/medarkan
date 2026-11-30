import 'package:flutter/widgets.dart';
import 'package:medarkan/core/widgets/secure_screen_shell.dart';

class VerificationSecurityShell extends StatelessWidget {
  const VerificationSecurityShell({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => SecureScreenShell(child: child);
}
