import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/utils/egyptian_phone_input_formatter.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_state.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _mapFailureToMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      InvalidPhoneFailure() => l10n.errorInvalidPhone,
      RateLimitFailure(:final retryAfterSeconds) =>
        retryAfterSeconds == null
            ? l10n.errorRateLimit
            : l10n.errorOtpHourlyRateLimit((retryAfterSeconds + 59) ~/ 60),
      SmsSendFailure() => l10n.errorSmsSendFailed,
      AccountNotFoundFailure() => l10n.errorAccountNotFound,
      NetworkFailure() => l10n.networkError,
      _ => l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocConsumer<PhoneLoginCubit, PhoneLoginState>(
      listener: (context, state) {
        if (state is PhoneLoginFailure) {
          AppSnackBar.error(
            context,
            _mapFailureToMessage(context, state.failure),
          );
        } else if (state is PhoneLoginSuccess) {
          context.push(
            Uri(
              path: AppRoutes.otpVerification,
              queryParameters: {'phone': state.normalizedPhone},
            ).toString(),
            extra: PhoneTarget(state.normalizedPhone),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is PhoneLoginLoading;
        final phoneError =
            state is PhoneLoginFailure && state.failure is InvalidPhoneFailure
            ? l10n.errorInvalidPhone
            : null;

        return ScreenWrapper(
          appBar: AppBar(title: Text(l10n.phoneLoginTitle)),
          bottomNavigationBar: AppButton(
            text: l10n.sendOtpButton,
            isLoading: isLoading,
            onPressed: isLoading
                ? null
                : () => context.read<PhoneLoginCubit>().submitPhone(
                    _phoneController.text,
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppIconBox(
                  icon: Icons.phone_android_rounded,
                  tone: AppTone.primary,
                  size: AppSpacing.huge,
                  iconSize: 24,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.phoneLoginTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.phoneLoginSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField(
                controller: _phoneController,
                label: l10n.phoneInputLabel,
                hintText: l10n.phoneInputHint,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                textDirection: TextDirection.ltr,
                prefixIcon: const Icon(Icons.phone_outlined),
                inputFormatters: [EgyptianPhoneInputFormatter()],
                maxLength: 13,
                errorText: phoneError,
                onSubmitted: (_) {
                  if (!isLoading) {
                    context.read<PhoneLoginCubit>().submitPhone(
                      _phoneController.text,
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: TextButton(
                  onPressed: () =>
                      context.pushReplacement(AppRoutes.emailLogin),
                  child: Text(l10n.useEmailInstead),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
