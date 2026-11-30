import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_state.dart';
import 'package:medarkan/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:medarkan/features/registration/presentation/utils/legal_registration_l10n.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  String _currentCode = '';

  String _mapFailureToMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      InvalidOrExpiredOtpFailure() => l10n.errorInvalidOrExpiredOtp,
      RateLimitFailure(:final retryAfterSeconds) =>
        retryAfterSeconds == null
            ? l10n.errorRateLimit
            : l10n.errorOtpHourlyRateLimit((retryAfterSeconds + 59) ~/ 60),
      SmsSendFailure() => l10n.errorSmsSendFailed,
      EmailSendFailure() => l10n.errorEmailSendFailed,
      NetworkFailure() => l10n.networkError,
      RegistrationFailure(:final code) => switch (code) {
        'already_registered' => l10n.errorAlreadyRegistered,
        'invalid_role' => l10n.errorInvalidRole,
        'unknown_reference' => l10n.errorUnknownReference,
        'invalid_year' => l10n.errorInvalidYear,
        'invalid_name' => l10n.errorInvalidName,
        'invalid_pharmacy_name' => l10n.errorInvalidPharmacyName,
        'invalid_license_number' => l10n.errorInvalidLicenseNumber,
        'invalid_address' => l10n.errorInvalidAddress,
        'phone_mismatch' => l10n.errorPhoneMismatch,
        _ => legalRegistrationErrorMessage(l10n, code ?? '') ?? failure.message,
      },
      _ => l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<OtpVerificationCubit>();
    final isPhone = cubit.target is PhoneTarget;

    return ScaffoldMessenger(
      key: _scaffoldMessengerKey,
      child: BlocConsumer<OtpVerificationCubit, OtpVerificationState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.failure != current.failure,
        listener: (context, state) {
          if (state.status == OtpVerificationStatus.success) {
            _finishAuthentication(context);
          } else if (state.status == OtpVerificationStatus.failure &&
              state.failure != null) {
            AppSnackBar.error(
              context,
              _mapFailureToMessage(context, state.failure!),
            );
          }
        },
        builder: (context, state) {
          final isVerifying = state.status == OtpVerificationStatus.verifying;

          return ScreenWrapper(
            appBar: AppBar(title: Text(l10n.otpVerificationTitle)),
            bottomNavigationBar: AppButton(
              text: l10n.verifyButton,
              isLoading: isVerifying,
              onPressed: (_currentCode.length == 6 && !isVerifying)
                  ? () {
                      AppLogger.debug(
                        'Verify button pressed: codeLength=${_currentCode.length}',
                        tag: 'AuthOtp',
                      );
                      cubit.verifyOtp(_currentCode);
                    }
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppIconBox(
                    icon: Icons.verified_user_outlined,
                    tone: AppTone.primary,
                    size: AppSpacing.huge,
                    iconSize: 24,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.otpVerificationTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isPhone
                      ? l10n.otpVerificationSubtitlePhone
                      : l10n.otpVerificationSubtitleEmail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SelectableText(
                    cubit.target.destination,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                OtpCodeField(
                  onChanged: (code) => setState(() => _currentCode = code),
                  onCompleted: (code) {
                    AppLogger.debug(
                      'OTP field completed: codeLength=${code.length}; '
                      'auto-submit requested',
                      tag: 'AuthOtp',
                    );
                    setState(() => _currentCode = code);
                    cubit.verifyOtp(code);
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                _ResendAction(
                  canResend: state.canResend,
                  countdownSeconds: state.resendCountdownSeconds,
                  onResend: () => cubit.resendOtp(),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (isPhone)
                  Center(
                    child: TextButton(
                      onPressed: () {
                        cubit.cancelRegistrationDraft();
                        context.pushReplacement(AppRoutes.emailLogin);
                      },
                      child: Text(l10n.didNotReceiveCode),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _finishAuthentication(BuildContext context) async {
    final isRegistrationComplete = await context
        .read<AuthCubit>()
        .refreshRoles();
    if (!context.mounted || !isRegistrationComplete) return;
    context.go(AppRoutes.home);
  }
}

class _ResendAction extends StatelessWidget {
  const _ResendAction({
    required this.canResend,
    required this.countdownSeconds,
    required this.onResend,
  });

  final bool canResend;
  final int countdownSeconds;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (canResend) {
      return Center(
        child: TextButton(
          onPressed: onResend,
          child: Text(
            l10n.resendCodeButton,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    return Center(
      child: Text(
        l10n.resendCountdown(countdownSeconds),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
