import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_button.dart';
import 'package:medarkan/core/widgets/app_icon_box.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_state.dart';

class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String _mapFailureToMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      InvalidEmailFailure() => l10n.errorInvalidEmail,
      RateLimitFailure(:final retryAfterSeconds) =>
        retryAfterSeconds == null
            ? l10n.errorRateLimit
            : l10n.errorOtpHourlyRateLimit((retryAfterSeconds + 59) ~/ 60),
      EmailSendFailure() => l10n.errorEmailSendFailed,
      AccountNotFoundFailure() => l10n.errorEmailAccountNotFound,
      NetworkFailure() => l10n.networkError,
      _ => l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocConsumer<EmailLoginCubit, EmailLoginState>(
      listener: (context, state) {
        if (state is EmailLoginFailure) {
          AppSnackBar.error(
            context,
            _mapFailureToMessage(context, state.failure),
          );
        } else if (state is EmailLoginSuccess) {
          context.push(
            Uri(
              path: AppRoutes.otpVerification,
              queryParameters: {'email': state.email},
            ).toString(),
            extra: EmailTarget(state.email),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is EmailLoginLoading;

        return ScreenWrapper(
          appBar: AppBar(title: Text(l10n.emailLoginTitle)),
          bottomNavigationBar: AppButton(
            text: l10n.sendOtpButton,
            isLoading: isLoading,
            onPressed: isLoading
                ? null
                : () => context.read<EmailLoginCubit>().submitEmail(
                    _emailController.text,
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppIconBox(
                  icon: Icons.mark_email_read_outlined,
                  tone: AppTone.primary,
                  size: AppSpacing.huge,
                  iconSize: 24,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.emailLoginTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.emailLoginSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField(
                controller: _emailController,
                label: l10n.emailInputLabel,
                hintText: l10n.emailInputHint,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                textDirection: TextDirection.ltr,
                prefixIcon: const Icon(Icons.email_outlined),
                onSubmitted: (_) {
                  if (!isLoading) {
                    context.read<EmailLoginCubit>().submitEmail(
                      _emailController.text,
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: TextButton(
                  onPressed: () =>
                      context.pushReplacement(AppRoutes.phoneLogin),
                  child: Text(l10n.usePhoneInstead),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
