import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';

class PharmacyVerificationSuccessScreen extends StatelessWidget {
  const PharmacyVerificationSuccessScreen({required this.onDone, super.key});
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ScreenWrapper(
      appBar: AppBar(title: Text(l10n.pharmacyVerificationTitle)),
      bottomNavigationBar: AppButton(
        text: l10n.pharmacySubmissionDoneAction,
        onPressed: onDone,
      ),
      child: AppStateView(
        icon: Icons.mark_email_read_outlined,
        title: l10n.pharmacySubmissionSuccessTitle,
        body: l10n.pharmacySubmissionSuccessBody,
      ),
    );
  }
}
