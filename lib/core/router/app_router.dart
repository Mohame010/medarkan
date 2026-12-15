import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_redirect.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_state.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/screens/email_login_screen.dart';
import 'package:medarkan/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:medarkan/features/auth/presentation/screens/phone_login_screen.dart';
import 'package:medarkan/features/auth/presentation/screens/role_resolution_error_screen.dart';
import 'package:medarkan/features/auth/presentation/screens/splash_screen.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_feed_cubit.dart';
import 'package:medarkan/features/applications/presentation/screens/my_applications_screen.dart';
import 'package:medarkan/features/applications/presentation/screens/owner_applications_screen.dart';
import 'package:medarkan/features/applications/presentation/screens/owner_applications_feed_screen.dart';
import 'package:medarkan/features/home/presentation/cubit/home_cubit.dart';
import 'package:medarkan/features/home/presentation/screens/home_screen.dart';
import 'package:medarkan/features/privacy/presentation/screens/privacy_policy_screen.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:medarkan/features/plans/presentation/screens/plans_screen.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';
import 'package:medarkan/features/career_consultations/presentation/screens/career_consultations_screen.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_browse_screen.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_details_screen.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_form_screen.dart';
import 'package:medarkan/features/jobs/presentation/screens/job_list_screen.dart';
import 'package:medarkan/features/jobs/presentation/screens/seeker_job_details_screen.dart';
import 'package:medarkan/features/jobs/presentation/screens/saved_jobs_screen.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_cubit.dart';
import 'package:medarkan/features/onboarding/presentation/screens/role_selection_screen.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:medarkan/features/notifications/presentation/screens/notification_inbox_screen.dart';
import 'package:medarkan/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:medarkan/features/registration/presentation/cubit/intern_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/screens/intern_registration_screen.dart';
import 'package:medarkan/features/registration/presentation/screens/pharmacist_registration_screen.dart';
import 'package:medarkan/features/registration/presentation/screens/pharmacy_owner_registration_screen.dart';
import 'package:medarkan/features/registration/presentation/screens/legal_consultant_registration_screen.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/verification/presentation/widgets/verification_security_shell.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/presentation/screens/verification_flow_screen.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_mfa_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_legal_consultations_screen.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_gate_shell.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_mfa_screen.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_queue_screen.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_review_screen.dart';
import 'package:medarkan/features/admin_review/presentation/screens/admin_pharmacy_review_screen.dart';
import 'package:medarkan/core/router/admin_route_guard.dart';
import 'package:medarkan/core/verification/verification_upload_path.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_details_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_form_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_list_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_owner_gate_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_details_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_form_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_list_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_location_screen.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_owner_gate_shell.dart';
import 'package:medarkan/features/pharmacies/presentation/screens/pharmacy_verification_flow_screen.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_admin_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_admin_screen.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_owner_screen.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_requests_screen.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_owner_applicants_screen.dart';
import 'package:medarkan/features/urgent/presentation/screens/urgent_responses_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_requests_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_request_details_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_proposals_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_match_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/consultant_profile_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_create_request_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_requests_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_request_details_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_owner_review_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_directory_screen.dart';
import 'package:medarkan/features/legal_consultations/presentation/screens/legal_directory_consultant_screen.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_legal_specialties_use_case.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';

abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter({
    required AuthCubit authCubit,
    required Listenable refreshListenable,
  }) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.initial,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        return appRedirect(
          authState: authCubit.state,
          location: state.matchedLocation,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.privacyPolicy,
          builder: (context, state) => const PrivacyPolicyScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<RoleSelectionCubit>(),
            child: const RoleSelectionScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.registerPharmacist,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<PharmacistRegistrationCubit>(),
            child: const PharmacistRegistrationScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.registerIntern,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<InternRegistrationCubit>(),
            child: const InternRegistrationScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.registerPharmacyOwner,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<PharmacyOwnerRegistrationCubit>(),
            child: const PharmacyOwnerRegistrationScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.registerLegalConsultant,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<LegalConsultantRegistrationCubit>(),
            child: const LegalConsultantRegistrationScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.phoneLogin,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<PhoneLoginCubit>(),
            child: const PhoneLoginScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.emailLogin,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<EmailLoginCubit>(),
            child: const EmailLoginScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.otpVerification,
          builder: (context, state) {
            final target = _resolveOtpTarget(state);
            if (target == null) {
              return BlocProvider(
                create: (_) => sl<RoleSelectionCubit>(),
                child: const RoleSelectionScreen(),
              );
            }
            return BlocProvider(
              create: (_) => sl<OtpVerificationCubit>(param1: target),
              child: const OtpVerificationScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.roleResolutionError,
          builder: (context, state) => const RoleResolutionErrorScreen(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<HomeCubit>()),
              BlocProvider(
                create: (ctx) {
                  final cubit = sl<ConsultantDashboardCubit>();
                  final authState = ctx.read<AuthCubit>().state;
                  if (authState is Authenticated &&
                      authState.roles.contains('legal_consultant')) {
                    cubit.load();
                  }
                  return cubit;
                },
              ),
              BlocProvider(
                create: (ctx) {
                  final authState = ctx.read<AuthCubit>().state;
                  final kind =
                      authState is Authenticated &&
                          authState.roles.contains('legal_consultant')
                      ? VerificationKind.consultant
                      : VerificationKind.practitioner;
                  return sl<VerificationStatusCubit>(param1: kind)..load();
                },
              ),
              BlocProvider(create: (_) => sl<AdminEntryCubit>()..load()),
              BlocProvider(
                lazy: false,
                create: (ctx) {
                  final authState = ctx.read<AuthCubit>().state;
                  final cubit = sl<SeekerJobSearchCubit>();
                  final isPractitioner =
                      authState is Authenticated &&
                      (authState.roles.contains('pharmacist') ||
                          authState.roles.contains('intern'));
                  if (isPractitioner) {
                    cubit.load();
                  }
                  return cubit;
                },
              ),
              BlocProvider(
                lazy: false,
                create: (ctx) {
                  final authState = ctx.read<AuthCubit>().state;
                  final cubit = sl<JobListCubit>();
                  final isOwner =
                      authState is Authenticated &&
                      authState.roles.contains('pharmacy_owner');
                  if (isOwner) {
                    cubit.load();
                  }
                  return cubit;
                },
              ),
              BlocProvider(
                create: (_) =>
                    sl<SavedJobsCubit>()..load(includeApplicationStates: false),
              ),
              BlocProvider(create: (_) => sl<UrgentListCubit>()),
              BlocProvider(
                create: (_) => sl<UnreadNotificationsCubit>()..refresh(),
              ),
              BlocProvider(
                create: (_) => sl<LegalOwnerEntitlementsCubit>()..load(),
              ),
              BlocProvider(
                create: (ctx) {
                  final cubit = sl<LegalOwnerRequestListCubit>();
                  final auth = ctx.read<AuthCubit>().state;
                  if (auth is Authenticated &&
                      (auth.roles.contains('pharmacy_owner') ||
                          auth.roles.contains('pharmacist'))) {
                    cubit.load();
                  }
                  return cubit;
                },
              ),
              BlocProvider(
                create: (ctx) {
                  final cubit = sl<OwnerApplicationsFeedCubit>();
                  final auth = ctx.read<AuthCubit>().state;
                  if (auth is Authenticated &&
                      auth.roles.contains('pharmacy_owner')) {
                    cubit.load();
                  }
                  return cubit;
                },
              ),
              BlocProvider(create: (_) => sl<MyApplicationsCubit>()),
              BlocProvider(create: (_) => sl<PlansCubit>()..load()),
            ],
            child: const HomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (_, __) => BlocProvider(
            create: (_) => sl<NotificationInboxCubit>()..load(),
            child: const NotificationInboxScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.legalRequests,
          builder: (_, state) => _LegalRequestsRoute(
            directOnly: false,
            initialUrgency: state.uri.queryParameters['urgency'],
          ),
        ),
        GoRoute(
          path: AppRoutes.legalOwnerRequests,
          builder: (_, __) => BlocProvider(
            create: (_) => sl<LegalOwnerRequestListCubit>()..load(),
            child: const LegalOwnerRequestsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.legalOwnerCreate,
          builder: (context, state) {
            final holder = sl<LegalOwnerMemoryHolder>();
            final target = state.uri.queryParameters['consultantId'];
            return _LegalOwnerCreateRoute(holder: holder, target: target);
          },
        ),
        GoRoute(
          path: AppRoutes.legalOwnerRequest,
          redirect: (_, s) => isValidJobRouteId(s.pathParameters['requestId'])
              ? null
              : AppRoutes.legalOwnerRequests,
          builder: (context, state) {
            final id = state.pathParameters['requestId']!;
            final holder = sl<LegalOwnerMemoryHolder>();
            return _LegalOwnerRequestRoute(id: id, holder: holder);
          },
        ),
        GoRoute(
          path: AppRoutes.legalOwnerReview,
          redirect: (_, s) => isValidJobRouteId(s.pathParameters['requestId'])
              ? null
              : AppRoutes.legalOwnerRequests,
          builder: (context, state) {
            final id = state.pathParameters['requestId']!;
            final holder = sl<LegalOwnerMemoryHolder>();
            return _LegalOwnerReviewRoute(id: id, holder: holder);
          },
        ),
        GoRoute(
          path: AppRoutes.legalDirectory,
          builder: (_, __) => BlocProvider(
            create: (_) => sl<LegalDirectoryCubit>()..load(),
            child: const LegalDirectoryScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.legalDirectoryConsultant,
          redirect: (_, s) =>
              isValidJobRouteId(s.pathParameters['consultantId'])
              ? null
              : AppRoutes.legalDirectory,
          builder: (_, s) => RepositoryProvider.value(
            value: sl<LegalOwnerRepository>(),
            child: LegalDirectoryConsultantScreen(
              consultantId: s.pathParameters['consultantId']!,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.legalDirectInquiries,
          builder: (_, __) => const _LegalRequestsRoute(directOnly: true),
        ),
        GoRoute(
          path: AppRoutes.legalRequest,
          redirect: (_, state) =>
              !isUuid(state.pathParameters['requestId'] ?? '')
              ? AppRoutes.legalRequests
              : null,
          builder: (_, state) => _LegalRequestDetailsRoute(
            requestId: state.pathParameters['requestId']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.legalProposals,
          builder: (_, __) => BlocProvider(
            create: (_) => sl<LegalProposalListCubit>()..load(),
            child: const LegalProposalsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.legalMatch,
          redirect: (_, state) =>
              !isUuid(state.pathParameters['requestId'] ?? '')
              ? AppRoutes.legalProposals
              : null,
          builder: (_, state) =>
              _LegalMatchRoute(requestId: state.pathParameters['requestId']!),
        ),
        GoRoute(
          path: AppRoutes.consultantProfile,
          builder: (_, __) => const _ConsultantProfileRoute(),
        ),
        GoRoute(
          path: AppRoutes.notificationPreferences,
          builder: (_, __) => BlocProvider(
            create: (_) => sl<NotificationPreferencesCubit>()..load(),
            child: const NotificationPreferencesScreen(),
          ),
        ),
        ShellRoute(
          builder: (_, __, child) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<SeekerJobSearchCubit>()),
              BlocProvider(create: (_) => sl<SavedJobsCubit>()..load()),
              BlocProvider(create: (_) => sl<UrgentListCubit>()),
            ],
            child: child,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.seekerJobs,
              builder: (_, __) => const JobBrowseScreen(),
            ),
            GoRoute(
              path: AppRoutes.seekerJobDetails,
              redirect: (_, state) =>
                  _invalidJobId(state) ? AppRoutes.seekerJobs : null,
              builder: (_, state) =>
                  _SeekerJobDetailsRoute(jobId: state.pathParameters['jobId']!),
            ),
            GoRoute(
              path: AppRoutes.myApplications,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<MyApplicationsCubit>(),
                child: const MyApplicationsScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.plans,
              builder: (_, __) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<PlansCubit>()..load()),
                  BlocProvider(
                    create: (_) =>
                        sl<MyApplicationsCubit>()..refreshEntitlements(),
                  ),
                ],
                child: const PlansScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.careerConsultations,
              builder: (_, state) => BlocProvider(
                create: (_) =>
                    sl<CareerConsultationsCubit>(param1: false)..load(),
                child: CareerConsultationsScreen(
                  admin: false,
                  ratingId: isValidUuid(state.uri.queryParameters['rate'] ?? '')
                      ? state.uri.queryParameters['rate']
                      : null,
                ),
              ),
            ),
            GoRoute(
              path: AppRoutes.savedJobs,
              builder: (_, __) => const SavedJobsScreen(),
            ),
            GoRoute(
              path: AppRoutes.urgentRequests,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<UrgentListCubit>(),
                child: const UrgentRequestsScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.urgentResponses,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<UrgentResponsesCubit>(),
                child: const UrgentResponsesScreen(),
              ),
            ),
          ],
        ),
        ShellRoute(
          builder: (context, state, child) =>
              VerificationSecurityShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.verification,
              builder: (_, __) => const VerificationFlowScreen(),
            ),
            GoRoute(
              path: AppRoutes.verificationDetails,
              builder: (_, __) => const VerificationFlowScreen(initialPage: 1),
            ),
            GoRoute(
              path: AppRoutes.verificationCode,
              builder: (_, __) => const VerificationFlowScreen(initialPage: 1),
            ),
            GoRoute(
              path: AppRoutes.verificationCapture,
              builder: (_, __) => const VerificationFlowScreen(initialPage: 1),
            ),
            GoRoute(
              path: AppRoutes.verificationStatus,
              builder: (_, __) => const VerificationFlowScreen(initialPage: 3),
            ),
            GoRoute(
              path: AppRoutes.consultantVerification,
              builder: (_, state) => VerificationFlowScreen(
                initialPage: state.uri.queryParameters['status'] == 'true'
                    ? 3
                    : 0,
                kind: VerificationKind.consultant,
                renew: state.uri.queryParameters['renew'] == 'true',
              ),
            ),
          ],
        ),
        ShellRoute(
          builder: (context, state, child) => BlocProvider(
            create: (_) => sl<PharmacyOwnerGateCubit>()..load(),
            child: PharmacyOwnerGateShell(child: child),
          ),
          routes: [
            GoRoute(
              path: AppRoutes.pharmacies,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<PharmacyListCubit>(),
                child: const PharmacyListScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.urgentOwner,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<UrgentOwnerCubit>(),
                child: const UrgentOwnerScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.urgentOwnerApplicants,
              builder: (_, state) => BlocProvider(
                create: (_) => sl<UrgentOwnerCubit>(),
                child: UrgentOwnerApplicantsScreen(
                  requestId: state.pathParameters['requestId']!,
                ),
              ),
            ),
            GoRoute(
              path: AppRoutes.pharmacyAdd,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<PharmacyFormCubit>(param1: null),
                child: const PharmacyFormScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.jobs,
              builder: (_, state) {
                final pharmacyId = state.uri.queryParameters['pharmacyId'];
                return BlocProvider(
                  create: (_) => sl<JobListCubit>(),
                  child: JobListScreen(
                    initialPharmacyId: pharmacyId != null && isUuid(pharmacyId)
                        ? pharmacyId
                        : null,
                  ),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.jobCreate,
              builder: (_, state) {
                final pharmacyId = state.uri.queryParameters['pharmacyId'];
                return BlocProvider(
                  create: (_) => sl<JobFormCubit>(param1: null),
                  child: JobFormScreen(
                    initialPharmacyId: pharmacyId != null && isUuid(pharmacyId)
                        ? pharmacyId
                        : null,
                  ),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.jobEdit,
              redirect: (_, state) =>
                  _invalidJobId(state) ? AppRoutes.jobs : null,
              builder: (_, state) => BlocProvider(
                create: (_) =>
                    sl<JobFormCubit>(param1: state.pathParameters['jobId']!),
                child: const JobFormScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.jobDetails,
              redirect: (_, state) =>
                  _invalidJobId(state) ? AppRoutes.jobs : null,
              builder: (_, state) => BlocProvider(
                create: (_) =>
                    sl<JobDetailsCubit>(param1: state.pathParameters['jobId']!),
                child: const JobDetailsScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.ownerApplications,
              redirect: (_, state) =>
                  _invalidJobId(state) ? AppRoutes.jobs : null,
              builder: (_, state) => BlocProvider(
                create: (_) => sl<OwnerApplicationsCubit>(
                  param1: state.pathParameters['jobId']!,
                ),
                child: const OwnerApplicationsScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.ownerApplicationsFeed,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<OwnerApplicationsFeedCubit>()..load(),
                child: const OwnerApplicationsFeedScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.pharmacyDetails,
              redirect: (_, state) =>
                  _invalidPharmacyId(state) ? AppRoutes.pharmacies : null,
              builder: (_, state) => BlocProvider(
                create: (_) => sl<PharmacyDetailsCubit>(
                  param1: state.pathParameters['pharmacyId']!,
                ),
                child: const PharmacyDetailsScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.pharmacyLocation,
              redirect: (_, state) =>
                  _invalidPharmacyId(state) ? AppRoutes.pharmacies : null,
              builder: (_, state) => BlocProvider(
                create: (_) => sl<PharmacyLocationCubit>(
                  param1: state.pathParameters['pharmacyId']!,
                ),
                child: const PharmacyLocationScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.pharmacyEdit,
              redirect: (_, state) =>
                  _invalidPharmacyId(state) ? AppRoutes.pharmacies : null,
              builder: (_, state) => BlocProvider(
                create: (_) => sl<PharmacyFormCubit>(
                  param1: state.pathParameters['pharmacyId'],
                ),
                child: const PharmacyFormScreen(),
              ),
            ),
            ShellRoute(
              builder: (_, __, child) =>
                  VerificationSecurityShell(child: child),
              routes: [
                GoRoute(
                  path: AppRoutes.pharmacyVerification,
                  redirect: (_, state) =>
                      _invalidPharmacyId(state) ? AppRoutes.pharmacies : null,
                  builder: (_, state) => BlocProvider(
                    create: (_) => sl<PharmacyVerificationCubit>(
                      param1: state.pathParameters['pharmacyId']!,
                    ),
                    child: const PharmacyVerificationFlowScreen(),
                  ),
                ),
              ],
            ),
          ],
        ),
        ShellRoute(
          builder: (context, state, child) => BlocProvider(
            create: (_) => sl<AdminGateCubit>()..load(),
            child: AdminGateShell(
              location: state.matchedLocation,
              child: child,
            ),
          ),
          routes: [
            GoRoute(
              path: AppRoutes.adminMfa,
              builder: (context, state) => BlocProvider(
                create: (_) => sl<AdminMfaCubit>()..load(),
                child: const AdminMfaScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.adminCareerConsultations,
              builder: (_, __) => BlocProvider(
                create: (_) =>
                    sl<CareerConsultationsCubit>(param1: true)..load(),
                child: const CareerConsultationsScreen(admin: true),
              ),
            ),
            ShellRoute(
              builder: (_, __, child) => BlocProvider(
                create: (_) => sl<AdminPharmacyQueueCubit>(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: AppRoutes.adminQueue,
                  builder: (context, state) => BlocProvider(
                    create: (_) => sl<AdminQueueCubit>(
                      param1: AdminReviewKind.practitioner,
                    )..load(),
                    child: const AdminQueueScreen(),
                  ),
                ),
                GoRoute(
                  path: AppRoutes.adminPharmacyReview,
                  redirect: (_, state) {
                    final requestId = state.pathParameters['requestId'];
                    return requestId == null || !isValidUuid(requestId)
                        ? AppRoutes.adminQueue
                        : null;
                  },
                  builder: (context, state) {
                    final requestId = state.pathParameters['requestId']!;
                    return BlocProvider(
                      create: (_) =>
                          sl<AdminPharmacyReviewCubit>(param1: requestId)
                            ..load(),
                      child: const AdminPharmacyReviewScreen(),
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              path: AppRoutes.adminReview,
              redirect: (_, state) {
                final requestId = state.pathParameters['requestId'];
                return requestId == null || !isValidUuid(requestId)
                    ? AppRoutes.adminQueue
                    : null;
              },
              builder: (context, state) {
                final requestId = state.pathParameters['requestId']!;
                return BlocProvider(
                  create: (_) =>
                      sl<AdminReviewCubit>(param1: requestId)..load(),
                  child: const AdminReviewScreen(),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.adminConsultantReview,
              redirect: (_, state) {
                final requestId = state.pathParameters['requestId'];
                return requestId == null || !isValidUuid(requestId)
                    ? AppRoutes.adminQueue
                    : null;
              },
              builder: (context, state) {
                final requestId = state.pathParameters['requestId']!;
                return BlocProvider(
                  create: (_) => sl<AdminReviewCubit>(
                    param1: requestId,
                    param2: AdminReviewKind.consultant,
                  )..load(),
                  child: const AdminReviewScreen(),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.adminUrgentPayments,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<UrgentAdminCubit>(),
                child: const UrgentAdminScreen(),
              ),
            ),
            GoRoute(
              path: AppRoutes.adminLegalConsultations,
              builder: (_, __) => BlocProvider(
                create: (_) => sl<AdminLegalConsultationsCubit>()..load(),
                child: const AdminLegalConsultationsScreen(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static OtpTarget? _resolveOtpTarget(GoRouterState state) {
    if (state.extra is OtpTarget) {
      return state.extra as OtpTarget;
    }
    final phone =
        state.uri.queryParameters['phone'] ??
        state.uri.queryParameters['destination'];
    if (phone != null && phone.isNotEmpty) {
      return PhoneTarget(phone);
    }
    final email = state.uri.queryParameters['email'];
    if (email != null && email.isNotEmpty) {
      return EmailTarget(email);
    }
    final draft = sl<RegistrationDraftStore>().draft;
    if (draft != null && draft.phone.isNotEmpty) {
      return PhoneTarget(draft.phone);
    }
    return null;
  }

  static bool _invalidPharmacyId(GoRouterState state) {
    final id = state.pathParameters['pharmacyId'];
    return id == null || !isUuid(id);
  }

  static bool _invalidJobId(GoRouterState state) {
    final id = state.pathParameters['jobId'];
    return !isValidJobRouteId(id);
  }
}

class _SeekerJobDetailsRoute extends StatelessWidget {
  const _SeekerJobDetailsRoute({required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<SeekerJobDetailsCubit>(
      param1: jobId,
      param2: context.read<SeekerJobSearchCubit>().distanceFor(jobId),
    ),
    child: const SeekerJobDetailsScreen(),
  );
}

class _LegalOwnerCreateRoute extends StatefulWidget {
  const _LegalOwnerCreateRoute({required this.holder, this.target});
  final LegalOwnerMemoryHolder holder;
  final String? target;
  @override
  State<_LegalOwnerCreateRoute> createState() => _LegalOwnerCreateRouteState();
}

class _LegalOwnerCreateRouteState extends State<_LegalOwnerCreateRoute> {
  late Future<
    ({
      List<LegalSpecialty> specialties,
      List<Pharmacy> pharmacies,
      String? errorCode,
    })
  >
  _lookups = _loadLookups();

  Future<
    ({
      List<LegalSpecialty> specialties,
      List<Pharmacy> pharmacies,
      String? errorCode,
    })
  >
  _loadLookups() async {
    final auth = context.read<AuthCubit>().state;
    final isOwner =
        auth is Authenticated && auth.roles.contains('pharmacy_owner');
    final specialtiesFuture = sl<GetLegalSpecialtiesUseCase>()();
    final pharmaciesFuture = isOwner
        ? sl<ListMyPharmaciesUseCase>()()
        : Future.value(const ApiResult.success(<Pharmacy>[]));
    final specialties = await specialtiesFuture;
    final pharmacies = await pharmaciesFuture;
    if (specialties.isFailure || pharmacies.isFailure) {
      return (
        specialties: const <LegalSpecialty>[],
        pharmacies: const <Pharmacy>[],
        errorCode:
            specialties.failureOrNull?.code ??
            pharmacies.failureOrNull?.code ??
            'unknown',
      );
    }
    return (
      specialties: specialties.dataOrNull ?? const [],
      pharmacies: pharmacies.dataOrNull ?? const [],
      errorCode: null,
    );
  }

  @override
  void dispose() {
    widget.holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<
        ({
          List<LegalSpecialty> specialties,
          List<Pharmacy> pharmacies,
          String? errorCode,
        })
      >(
        future: _lookups,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: SafeArea(child: AppLoadingSkeleton(rows: 6)),
            );
          }
          final lookups = snapshot.data;
          if (snapshot.hasError ||
              lookups == null ||
              lookups.errorCode != null) {
            return Scaffold(
              body: SafeArea(
                child: AppStateView(
                  icon: Icons.error_outline,
                  title: context.l10n.notificationsErrorTitle,
                  body: lookups?.errorCode ?? context.l10n.unexpectedError,
                  actionLabel: context.l10n.retryButton,
                  onAction: () => setState(() => _lookups = _loadLookups()),
                ),
              ),
            );
          }
          final auth = context.read<AuthCubit>().state;
          final allowNoPharmacy =
              auth is Authenticated && auth.roles.contains('pharmacist');
          return BlocProvider(
            create: (_) => sl<LegalRequestDraftCubit>(param1: widget.holder),
            child: LegalOwnerCreateRequestScreen(
              holder: widget.holder,
              specialties: lookups.specialties,
              pharmacies: lookups.pharmacies,
              targetConsultantId: widget.target,
              allowNoPharmacy: allowNoPharmacy,
            ),
          );
        },
      );
}

class _LegalOwnerRequestRoute extends StatefulWidget {
  const _LegalOwnerRequestRoute({required this.id, required this.holder});
  final String id;
  final LegalOwnerMemoryHolder holder;
  @override
  State<_LegalOwnerRequestRoute> createState() =>
      _LegalOwnerRequestRouteState();
}

class _LegalOwnerRequestRouteState extends State<_LegalOwnerRequestRoute> {
  @override
  void dispose() {
    widget.holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<LegalOwnerRequestDetailsCubit>(
      param1: widget.id,
      param2: widget.holder,
    )..load(),
    child: LegalOwnerRequestDetailsScreen(holder: widget.holder),
  );
}

class _LegalOwnerReviewRoute extends StatefulWidget {
  const _LegalOwnerReviewRoute({required this.id, required this.holder});
  final String id;
  final LegalOwnerMemoryHolder holder;
  @override
  State<_LegalOwnerReviewRoute> createState() => _LegalOwnerReviewRouteState();
}

class _LegalOwnerReviewRouteState extends State<_LegalOwnerReviewRoute> {
  @override
  void dispose() {
    widget.holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<LegalOwnerRequestDetailsCubit>(
      param1: widget.id,
      param2: widget.holder,
    )..load(),
    child: const LegalOwnerReviewScreen(),
  );
}

class _LegalRequestsRoute extends StatefulWidget {
  const _LegalRequestsRoute({required this.directOnly, this.initialUrgency});
  final bool directOnly;
  final String? initialUrgency;
  @override
  State<_LegalRequestsRoute> createState() => _LegalRequestsRouteState();
}

class _LegalRequestsRouteState extends State<_LegalRequestsRoute> {
  late final LegalConsultationMemoryHolder _holder =
      sl<LegalConsultationMemoryHolder>();
  late final Future<LegalRequestLookups> _lookups = _loadLookups();

  Future<LegalRequestLookups> _loadLookups() async {
    final specialties = await sl<GetLegalSpecialtiesUseCase>()();
    final governorates = await sl<GetGovernoratesUseCase>()();
    return LegalRequestLookups(
      specialties: specialties.dataOrNull ?? const [],
      governorates: governorates.dataOrNull ?? const [],
    );
  }

  @override
  void dispose() {
    _holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<LegalRequestLookups>(
    future: _lookups,
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return RepositoryProvider.value(
        value: snapshot.data!,
        child: BlocProvider(
          create: (_) {
            final cubit = sl<LegalRequestListCubit>(
              param1: widget.directOnly,
              param2: _holder,
            );
            final urgency = widget.initialUrgency;
            if (!widget.directOnly &&
                (urgency == 'urgent' || urgency == 'normal')) {
              cubit.applyFilters(LegalRequestFilters(urgency: urgency));
            } else {
              cubit.load();
            }
            return cubit;
          },
          child: LegalRequestsScreen(
            holder: _holder,
            directOnly: widget.directOnly,
          ),
        ),
      );
    },
  );
}

class _LegalRequestDetailsRoute extends StatefulWidget {
  const _LegalRequestDetailsRoute({required this.requestId});
  final String requestId;
  @override
  State<_LegalRequestDetailsRoute> createState() =>
      _LegalRequestDetailsRouteState();
}

class _LegalRequestDetailsRouteState extends State<_LegalRequestDetailsRoute> {
  late final LegalConsultationMemoryHolder _holder =
      sl<LegalConsultationMemoryHolder>();
  @override
  void dispose() {
    _holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<LegalRequestDetailsCubit>(param1: widget.requestId, param2: _holder)
          ..load(),
    child: LegalRequestDetailsScreen(holder: _holder),
  );
}

class _LegalMatchRoute extends StatefulWidget {
  const _LegalMatchRoute({required this.requestId});
  final String requestId;
  @override
  State<_LegalMatchRoute> createState() => _LegalMatchRouteState();
}

class _LegalMatchRouteState extends State<_LegalMatchRoute> {
  late final LegalConsultationMemoryHolder _holder =
      sl<LegalConsultationMemoryHolder>();
  @override
  void dispose() {
    _holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<LegalMatchCubit>(param1: widget.requestId, param2: _holder)..load(),
    child: LegalMatchScreen(holder: _holder),
  );
}

class _ConsultantProfileRoute extends StatefulWidget {
  const _ConsultantProfileRoute();
  @override
  State<_ConsultantProfileRoute> createState() =>
      _ConsultantProfileRouteState();
}

class _ConsultantProfileRouteState extends State<_ConsultantProfileRoute> {
  late final LegalConsultationMemoryHolder _holder =
      sl<LegalConsultationMemoryHolder>();
  @override
  void dispose() {
    _holder.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: sl<GetLegalSpecialtiesUseCase>()(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final result = snapshot.data!;
      return BlocProvider(
        create: (_) => sl<ConsultantProfileCubit>(param1: _holder)..load(),
        child: ConsultantProfileScreen(
          specialties: result.dataOrNull ?? const [],
          holder: _holder,
        ),
      );
    },
  );
}
