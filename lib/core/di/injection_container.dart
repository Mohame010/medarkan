import 'package:get_it/get_it.dart';
import 'package:medarkan/features/admin_review/data/repositories/admin_legal_consultations_repository_impl.dart';
import 'package:medarkan/features/admin_review/data/repositories/admin_mfa_repository_impl.dart';
import 'package:medarkan/features/admin_review/data/repositories/admin_review_repository_impl.dart';
import 'package:medarkan/features/admin_review/data/repositories/admin_pharmacy_review_repository_impl.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_legal_consultations_repository.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_mfa_repository.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/repositories/admin_pharmacy_review_repository.dart';
import 'package:medarkan/features/admin_review/domain/usecases/admin_legal_consultations_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_pharmacy_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_pharmacy_queue_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/claim_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/cleanup_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/decide_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/download_admin_evidence_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/get_admin_status_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/list_admin_queue_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/prepare_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/refresh_admin_session_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/release_admin_verification_use_case.dart';
import 'package:medarkan/features/admin_review/domain/usecases/verify_admin_mfa_use_case.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_legal_consultations_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_entry_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_gate_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_mfa_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_queue_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/cubit/admin_pharmacy_review_cubit.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/theme/cubit/theme_cubit.dart';
import 'package:medarkan/core/location/location_service.dart';
import 'package:medarkan/core/location/egypt_location_repository.dart';
import 'package:medarkan/core/location/supabase_egypt_location_repository.dart';
import 'package:medarkan/core/notifications/notification_session_coordinator.dart';
import 'package:medarkan/core/notifications/notification_tap_coordinator.dart';
import 'package:medarkan/core/storage/secure_storage_service.dart';
import 'package:medarkan/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:medarkan/features/auth/data/datasources/otp_request_limiter.dart';
import 'package:medarkan/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:medarkan/features/auth/domain/entities/otp_target.dart';
import 'package:medarkan/features/auth/domain/repositories/auth_repository.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/observe_auth_state_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/send_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/send_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/get_otp_availability_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_email_otp_use_case.dart';
import 'package:medarkan/features/auth/domain/usecases/verify_phone_otp_use_case.dart';
import 'package:medarkan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/email_login_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/otp_verification_cubit.dart';
import 'package:medarkan/features/auth/presentation/cubit/phone_login_cubit.dart';
import 'package:medarkan/features/applications/data/repositories/application_repository_impl.dart';
import 'package:medarkan/features/applications/domain/repositories/application_repository.dart';
import 'package:medarkan/features/applications/domain/usecases/applications_use_case.dart';
import 'package:medarkan/features/applications/presentation/cubit/my_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_cubit.dart';
import 'package:medarkan/features/applications/presentation/cubit/owner_applications_feed_cubit.dart';
import 'package:medarkan/features/home/data/repositories/profile_repository_impl.dart';
import 'package:medarkan/features/home/domain/repositories/profile_repository.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/home/presentation/cubit/home_cubit.dart';
import 'package:medarkan/features/plans/data/repositories/plan_repository_impl.dart';
import 'package:medarkan/features/plans/domain/repositories/plan_repository.dart';
import 'package:medarkan/features/plans/domain/usecases/plans_use_case.dart';
import 'package:medarkan/features/plans/presentation/cubit/plans_cubit.dart';
import 'package:medarkan/features/career_consultations/data/career_consultation_repository_impl.dart';
import 'package:medarkan/features/career_consultations/domain/repositories/career_consultation_repository.dart';
import 'package:medarkan/features/career_consultations/domain/usecases/career_consultations_use_case.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';
import 'package:medarkan/features/jobs/data/repositories/job_repository_impl.dart';
import 'package:medarkan/features/jobs/data/datasources/saved_jobs_local_data_source.dart';
import 'package:medarkan/features/jobs/data/repositories/saved_job_repository_impl.dart';
import 'package:medarkan/features/jobs/data/repositories/seeker_job_repository_impl.dart';
import 'package:medarkan/features/jobs/domain/repositories/job_repository.dart';
import 'package:medarkan/features/jobs/domain/repositories/saved_job_repository.dart';
import 'package:medarkan/features/jobs/domain/repositories/seeker_job_repository.dart';
import 'package:medarkan/features/jobs/domain/usecases/get_seeker_job_details_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/owner_jobs_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/search_jobs_use_case.dart';
import 'package:medarkan/features/jobs/domain/usecases/saved_jobs_use_case.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_form_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/job_list_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_details_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/seeker_job_search_cubit.dart';
import 'package:medarkan/features/jobs/presentation/cubit/saved_jobs_cubit.dart';
import 'package:medarkan/features/pharmacies/data/repositories/pharmacy_repository_impl.dart';
import 'package:medarkan/features/pharmacies/data/services/geolocator_pharmacy_location_service.dart';
import 'package:medarkan/features/pharmacies/domain/repositories/pharmacy_repository.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/add_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/capture_pharmacy_location_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_request_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/get_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/list_my_pharmacies_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/start_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/submit_pharmacy_verification_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/update_pharmacy_use_case.dart';
import 'package:medarkan/features/pharmacies/domain/usecases/upload_pharmacy_evidence_use_case.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_details_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_form_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_list_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_location_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_owner_gate_cubit.dart';
import 'package:medarkan/features/pharmacies/presentation/cubit/pharmacy_verification_cubit.dart';
import 'package:medarkan/features/lookups/data/repositories/lookup_repository_impl.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_governorates_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_universities_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_bar_branches_use_case.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_legal_specialties_use_case.dart';
import 'package:medarkan/features/onboarding/presentation/cubit/role_selection_cubit.dart';
import 'package:medarkan/features/urgent/data/urgent_repository_impl.dart';
import 'package:medarkan/features/urgent/data/urgent_history_local_data_source.dart';
import 'package:medarkan/features/urgent/domain/repositories/urgent_repository.dart';
import 'package:medarkan/features/urgent/domain/usecases/urgent_service_use_case.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_admin_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_responses_cubit.dart';
import 'package:medarkan/features/notifications/data/repositories/awesome_notification_device_repository.dart';
import 'package:medarkan/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_device_repository.dart';
import 'package:medarkan/features/notifications/domain/repositories/notification_repository.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_inbox_use_case.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_preferences_use_case.dart';
import 'package:medarkan/features/notifications/domain/usecases/notification_token_use_case.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_inbox_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/notification_preferences_cubit.dart';
import 'package:medarkan/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:medarkan/features/registration/data/datasources/registration_draft_store_impl.dart';
import 'package:medarkan/features/registration/data/repositories/registration_repository_impl.dart';
import 'package:medarkan/features/registration/domain/repositories/registration_repository.dart';
import 'package:medarkan/features/registration/domain/stores/registration_draft_store.dart';
import 'package:medarkan/features/registration/domain/usecases/clear_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/prepare_registration_use_case.dart';
import 'package:medarkan/features/registration/domain/usecases/submit_registration_draft_use_case.dart';
import 'package:medarkan/features/registration/presentation/cubit/intern_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacist_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/pharmacy_owner_registration_cubit.dart';
import 'package:medarkan/features/registration/presentation/cubit/legal_consultant_registration_cubit.dart';
import 'package:medarkan/features/legal_consultations/data/legal_consultant_repository_impl.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_consultant_repository.dart';
import 'package:medarkan/features/legal_consultations/data/legal_owner_repository_impl.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_owner_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_owner_memory_holder.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';
import 'package:medarkan/features/verification/data/repositories/verification_media_repository_impl.dart';
import 'package:medarkan/features/verification/data/repositories/verification_repository_impl.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_media_repository.dart';
import 'package:medarkan/features/verification/domain/repositories/verification_repository.dart';
import 'package:medarkan/features/verification/domain/usecases/capture_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/cleanup_verification_files_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/prepare_verification_photo_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/start_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/submit_verification_use_case.dart';
import 'package:medarkan/features/verification/domain/usecases/upload_verification_file_use_case.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_capture_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_details_cubit.dart';
import 'package:medarkan/features/verification/presentation/cubit/verification_status_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // Storage & In-Memory Stores
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  sl.registerLazySingleton<EgyptLocationRepository>(
    () => SupabaseEgyptLocationRepository(),
  );

  sl.registerLazySingleton<RegistrationDraftStore>(
    () => RegistrationDraftStoreImpl(),
  );
  sl.registerLazySingleton<SavedJobsLocalDataSource>(
    () => SavedJobsLocalDataSource(secureStorage: sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<UrgentHistoryLocalDataSource>(
    () => UrgentHistoryLocalDataSource(
      storage: sl<SecureStorageService>(),
      client: Supabase.instance.client,
    ),
  );

  // Data Sources
  sl.registerLazySingleton<OtpRequestLimiter>(
    () => OtpRequestLimiter(storage: sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => SupabaseAuthRemoteDataSource(
      otpRequestLimiter: sl<OtpRequestLimiter>(),
    ),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl<AuthRemoteDataSource>()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<NotificationDeviceRepository>(
    AwesomeNotificationDeviceRepository.new,
  );
  sl.registerLazySingleton<LookupRepository>(
    () => LookupRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<VerificationRepository>(
    () => VerificationRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<VerificationMediaRepository>(
    () => VerificationMediaRepositoryImpl(),
  );
  sl.registerLazySingleton<RegistrationRepository>(
    () => RegistrationRepositoryImpl(supabaseClient: Supabase.instance.client),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(supabaseClient: Supabase.instance.client),
  );
  sl.registerLazySingleton<LegalConsultantRepository>(
    () => LegalConsultantRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<LegalOwnerRepository>(
    () => LegalOwnerRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<PharmacyRepository>(
    () => PharmacyRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<AppLocationService>(
    () => GeolocatorPharmacyLocationService(),
  );
  sl.registerLazySingleton<JobRepository>(
    () => JobRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<SeekerJobRepository>(
    () => SeekerJobRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<SavedJobRepository>(
    () => SavedJobRepositoryImpl(
      local: sl<SavedJobsLocalDataSource>(),
      client: Supabase.instance.client,
    ),
  );
  sl.registerLazySingleton<ApplicationRepository>(
    () => ApplicationRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<PlanRepository>(
    () => PlanRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<CareerConsultationRepository>(
    () => CareerConsultationRepositoryImpl(Supabase.instance.client),
  );
  sl.registerLazySingleton<UrgentRepository>(
    () => UrgentRepositoryImpl(Supabase.instance.client),
  );
  sl.registerLazySingleton<AdminReviewRepository>(
    () => AdminReviewRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<AdminLegalConsultationsRepository>(
    () => AdminLegalConsultationsRepositoryImpl(
      client: Supabase.instance.client,
    ),
  );
  sl.registerLazySingleton<AdminPharmacyReviewRepository>(
    () => AdminPharmacyReviewRepositoryImpl(client: Supabase.instance.client),
  );
  sl.registerLazySingleton<AdminMfaRepository>(
    () => AdminMfaRepositoryImpl(client: Supabase.instance.client),
  );

  // Use Cases - Auth
  sl.registerLazySingleton<SendPhoneOtpUseCase>(
    () => SendPhoneOtpUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<VerifyPhoneOtpUseCase>(
    () => VerifyPhoneOtpUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SendEmailOtpUseCase>(
    () => SendEmailOtpUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<VerifyEmailOtpUseCase>(
    () => VerifyEmailOtpUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(
      repository: sl<AuthRepository>(),
      notificationToken: sl<NotificationTokenUseCase>(),
    ),
  );
  sl.registerLazySingleton<ObserveAuthStateUseCase>(
    () => ObserveAuthStateUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<GetMyRolesUseCase>(
    () => GetMyRolesUseCase(sl<AuthRepository>()),
  );

  // Use Cases - Notifications
  sl.registerLazySingleton<NotificationInboxUseCase>(
    () => NotificationInboxUseCase(sl<NotificationRepository>()),
  );
  sl.registerLazySingleton<NotificationPreferencesUseCase>(
    () => NotificationPreferencesUseCase(
      repository: sl<NotificationRepository>(),
      deviceRepository: sl<NotificationDeviceRepository>(),
    ),
  );
  sl.registerLazySingleton<NotificationTokenUseCase>(
    () => NotificationTokenUseCase(
      authRepository: sl<AuthRepository>(),
      notificationRepository: sl<NotificationRepository>(),
      deviceRepository: sl<NotificationDeviceRepository>(),
    ),
  );
  sl.registerLazySingleton<NotificationTapCoordinator>(
    NotificationTapCoordinator.new,
  );
  sl.registerLazySingleton<NotificationSessionCoordinator>(
    () => NotificationSessionCoordinator(
      observeAuthState: sl<ObserveAuthStateUseCase>(),
      tokenUseCase: sl<NotificationTokenUseCase>(),
    ),
  );

  // Use Cases - Lookups
  sl.registerLazySingleton<GetGovernoratesUseCase>(
    () => GetGovernoratesUseCase(sl<LookupRepository>()),
  );
  sl.registerLazySingleton<GetUniversitiesUseCase>(
    () => GetUniversitiesUseCase(sl<LookupRepository>()),
  );
  sl.registerLazySingleton<GetSyndicateBranchesUseCase>(
    () => GetSyndicateBranchesUseCase(sl<LookupRepository>()),
  );
  sl.registerLazySingleton<GetBarBranchesUseCase>(
    () => GetBarBranchesUseCase(sl<LookupRepository>()),
  );
  sl.registerLazySingleton<GetLegalSpecialtiesUseCase>(
    () => GetLegalSpecialtiesUseCase(sl<LookupRepository>()),
  );

  sl.registerLazySingleton<GetMyVerificationRequestUseCase>(
    () => GetMyVerificationRequestUseCase(sl<VerificationRepository>()),
  );
  sl.registerLazySingleton<StartVerificationUseCase>(
    () => StartVerificationUseCase(sl<VerificationRepository>()),
  );
  sl.registerLazySingleton<UploadVerificationFileUseCase>(
    () => UploadVerificationFileUseCase(sl<VerificationRepository>()),
  );
  sl.registerLazySingleton<SubmitVerificationUseCase>(
    () => SubmitVerificationUseCase(sl<VerificationRepository>()),
  );
  sl.registerLazySingleton<CaptureVerificationPhotoUseCase>(
    () => CaptureVerificationPhotoUseCase(sl<VerificationMediaRepository>()),
  );
  sl.registerLazySingleton<PrepareVerificationPhotoUseCase>(
    () => PrepareVerificationPhotoUseCase(sl<VerificationMediaRepository>()),
  );
  sl.registerLazySingleton<CleanupVerificationFilesUseCase>(
    () => CleanupVerificationFilesUseCase(sl<VerificationMediaRepository>()),
  );

  // Use Cases - Registration
  sl.registerLazySingleton<PrepareRegistrationUseCase>(
    () => PrepareRegistrationUseCase(
      authRepository: sl<AuthRepository>(),
      registrationRepository: sl<RegistrationRepository>(),
      draftStore: sl<RegistrationDraftStore>(),
      submitDraft: sl<SubmitRegistrationDraftUseCase>(),
    ),
  );
  sl.registerLazySingleton<SubmitRegistrationDraftUseCase>(
    () => SubmitRegistrationDraftUseCase(
      draftStore: sl<RegistrationDraftStore>(),
      registrationRepository: sl<RegistrationRepository>(),
      authRepository: sl<AuthRepository>(),
    ),
  );
  sl.registerLazySingleton<GetOtpAvailabilityUseCase>(
    () => GetOtpAvailabilityUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<ClearRegistrationDraftUseCase>(
    () =>
        ClearRegistrationDraftUseCase(draftStore: sl<RegistrationDraftStore>()),
  );

  // Use Cases - Home
  sl.registerLazySingleton<GetMyProfileUseCase>(
    () => GetMyProfileUseCase(sl<ProfileRepository>()),
  );

  // Use Cases - Pharmacies
  sl.registerLazySingleton<ListMyPharmaciesUseCase>(
    () => ListMyPharmaciesUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<GetPharmacyUseCase>(
    () => GetPharmacyUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<GetPharmacyRequestUseCase>(
    () => GetPharmacyRequestUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<AddPharmacyUseCase>(
    () => AddPharmacyUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<UpdatePharmacyUseCase>(
    () => UpdatePharmacyUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<StartPharmacyVerificationUseCase>(
    () => StartPharmacyVerificationUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<UploadPharmacyEvidenceUseCase>(
    () => UploadPharmacyEvidenceUseCase(sl<PharmacyRepository>()),
  );
  sl.registerLazySingleton<SubmitPharmacyVerificationUseCase>(
    () => SubmitPharmacyVerificationUseCase(sl<PharmacyRepository>()),
  );
  sl.registerFactory<CapturePharmacyLocationUseCase>(
    () => CapturePharmacyLocationUseCase(
      locationService: sl<AppLocationService>(),
      pharmacyRepository: sl<PharmacyRepository>(),
    ),
  );
  sl.registerLazySingleton<OwnerJobsUseCase>(
    () => OwnerJobsUseCase(sl<JobRepository>()),
  );
  sl.registerFactory<SearchJobsUseCase>(
    () => SearchJobsUseCase(
      repository: sl<SeekerJobRepository>(),
      locationService: sl<AppLocationService>(),
    ),
  );
  sl.registerLazySingleton<GetSeekerJobDetailsUseCase>(
    () => GetSeekerJobDetailsUseCase(sl<SeekerJobRepository>()),
  );
  sl.registerLazySingleton<ApplicationsUseCase>(
    () => ApplicationsUseCase(sl<ApplicationRepository>()),
  );
  sl.registerLazySingleton<PlansUseCase>(
    () => PlansUseCase(sl<PlanRepository>()),
  );
  sl.registerLazySingleton<CareerConsultationsUseCase>(
    () => CareerConsultationsUseCase(sl<CareerConsultationRepository>()),
  );
  sl.registerLazySingleton<SavedJobsUseCase>(
    () => SavedJobsUseCase(sl<SavedJobRepository>()),
  );
  sl.registerLazySingleton<UrgentServiceUseCase>(
    () => UrgentServiceUseCase(sl<UrgentRepository>()),
  );

  // Use Cases - Admin Review
  sl.registerLazySingleton<GetAdminStatusUseCase>(
    () => GetAdminStatusUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<ListAdminQueueUseCase>(
    () => ListAdminQueueUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<AdminLegalConsultationsUseCase>(
    () => AdminLegalConsultationsUseCase(
      sl<AdminLegalConsultationsRepository>(),
    ),
  );
  sl.registerLazySingleton<ClaimAdminVerificationUseCase>(
    () => ClaimAdminVerificationUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<ReleaseAdminVerificationUseCase>(
    () => ReleaseAdminVerificationUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<DecideAdminVerificationUseCase>(
    () => DecideAdminVerificationUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<DownloadAdminEvidenceUseCase>(
    () => DownloadAdminEvidenceUseCase(sl<AdminReviewRepository>()),
  );
  sl.registerLazySingleton<ListAdminPharmacyQueueUseCase>(
    () => ListAdminPharmacyQueueUseCase(sl<AdminPharmacyReviewRepository>()),
  );
  sl.registerLazySingleton<ClaimAdminPharmacyVerificationUseCase>(
    () => ClaimAdminPharmacyVerificationUseCase(
      sl<AdminPharmacyReviewRepository>(),
    ),
  );
  sl.registerLazySingleton<ReleaseAdminPharmacyVerificationUseCase>(
    () => ReleaseAdminPharmacyVerificationUseCase(
      sl<AdminPharmacyReviewRepository>(),
    ),
  );
  sl.registerLazySingleton<DecideAdminPharmacyVerificationUseCase>(
    () => DecideAdminPharmacyVerificationUseCase(
      sl<AdminPharmacyReviewRepository>(),
    ),
  );
  sl.registerLazySingleton<DownloadAdminPharmacyEvidenceUseCase>(
    () => DownloadAdminPharmacyEvidenceUseCase(
      sl<AdminPharmacyReviewRepository>(),
    ),
  );
  sl.registerLazySingleton<PrepareAdminMfaUseCase>(
    () => PrepareAdminMfaUseCase(sl<AdminMfaRepository>()),
  );
  sl.registerLazySingleton<VerifyAdminMfaUseCase>(
    () => VerifyAdminMfaUseCase(sl<AdminMfaRepository>()),
  );
  sl.registerLazySingleton<CleanupAdminMfaUseCase>(
    () => CleanupAdminMfaUseCase(sl<AdminMfaRepository>()),
  );
  sl.registerLazySingleton<RefreshAdminSessionUseCase>(
    () => RefreshAdminSessionUseCase(sl<AdminMfaRepository>()),
  );

  // App-wide Cubits
  sl.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(storage: sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(storage: sl<SecureStorageService>()),
  );

  sl.registerFactory<AuthCubit>(
    () => AuthCubit(
      observeAuthStateUseCase: sl<ObserveAuthStateUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
      getMyRolesUseCase: sl<GetMyRolesUseCase>(),
      registrationDraftStore: sl<RegistrationDraftStore>(),
    ),
  );

  // Feature Cubits
  sl.registerFactory<RoleSelectionCubit>(() => RoleSelectionCubit());
  sl.registerFactory<PharmacistRegistrationCubit>(
    () => PharmacistRegistrationCubit(
      getGovernoratesUseCase: sl<GetGovernoratesUseCase>(),
      getUniversitiesUseCase: sl<GetUniversitiesUseCase>(),
      prepareRegistrationUseCase: sl<PrepareRegistrationUseCase>(),
      clearRegistrationDraftUseCase: sl<ClearRegistrationDraftUseCase>(),
    ),
  );
  sl.registerFactory<InternRegistrationCubit>(
    () => InternRegistrationCubit(
      getGovernoratesUseCase: sl<GetGovernoratesUseCase>(),
      getUniversitiesUseCase: sl<GetUniversitiesUseCase>(),
      prepareRegistrationUseCase: sl<PrepareRegistrationUseCase>(),
      clearRegistrationDraftUseCase: sl<ClearRegistrationDraftUseCase>(),
    ),
  );
  sl.registerFactory<PharmacyOwnerRegistrationCubit>(
    () => PharmacyOwnerRegistrationCubit(
      getGovernoratesUseCase: sl<GetGovernoratesUseCase>(),
      prepareRegistrationUseCase: sl<PrepareRegistrationUseCase>(),
      clearRegistrationDraftUseCase: sl<ClearRegistrationDraftUseCase>(),
    ),
  );
  sl.registerFactory<LegalConsultantRegistrationCubit>(
    () => LegalConsultantRegistrationCubit(
      getGovernorates: sl<GetGovernoratesUseCase>(),
      getBarBranches: sl<GetBarBranchesUseCase>(),
      getLegalSpecialties: sl<GetLegalSpecialtiesUseCase>(),
      prepareRegistration: sl<PrepareRegistrationUseCase>(),
      clearDraft: sl<ClearRegistrationDraftUseCase>(),
    ),
  );
  sl.registerFactory<ConsultantDashboardCubit>(
    () => ConsultantDashboardCubit(sl<LegalConsultantRepository>()),
  );
  sl.registerFactory<LegalOwnerEntitlementsCubit>(
    () => LegalOwnerEntitlementsCubit(sl<LegalOwnerRepository>()),
  );
  sl.registerFactory<LegalOwnerRequestListCubit>(
    () => LegalOwnerRequestListCubit(sl<LegalOwnerRepository>()),
  );
  sl.registerFactory<LegalDirectoryCubit>(
    () => LegalDirectoryCubit(sl<LegalOwnerRepository>()),
  );
  sl.registerFactory<LegalOwnerMemoryHolder>(LegalOwnerMemoryHolder.new);
  sl.registerFactoryParam<LegalRequestDraftCubit, LegalOwnerMemoryHolder, void>(
    (holder, _) => LegalRequestDraftCubit(sl<LegalOwnerRepository>(), holder),
  );
  sl.registerFactoryParam<
    LegalOwnerRequestDetailsCubit,
    String,
    LegalOwnerMemoryHolder
  >(
    (id, holder) =>
        LegalOwnerRequestDetailsCubit(sl<LegalOwnerRepository>(), id, holder),
  );
  sl.registerFactory<LegalConsultationMemoryHolder>(
    LegalConsultationMemoryHolder.new,
  );
  sl.registerFactoryParam<
    LegalRequestListCubit,
    bool,
    LegalConsultationMemoryHolder
  >(
    (directOnly, holder) => LegalRequestListCubit(
      repository: sl<LegalConsultantRepository>(),
      holder: holder,
      directOnly: directOnly,
    ),
  );
  sl.registerFactoryParam<
    LegalRequestDetailsCubit,
    String,
    LegalConsultationMemoryHolder
  >(
    (requestId, holder) => LegalRequestDetailsCubit(
      requestId: requestId,
      repository: sl<LegalConsultantRepository>(),
      holder: holder,
    ),
  );
  sl.registerFactory<LegalProposalListCubit>(
    () => LegalProposalListCubit(sl<LegalConsultantRepository>()),
  );
  sl.registerFactoryParam<
    LegalMatchCubit,
    String,
    LegalConsultationMemoryHolder
  >(
    (requestId, holder) => LegalMatchCubit(
      requestId: requestId,
      repository: sl<LegalConsultantRepository>(),
      holder: holder,
    ),
  );
  sl.registerFactoryParam<
    ConsultantProfileCubit,
    LegalConsultationMemoryHolder,
    void
  >(
    (holder, _) =>
        ConsultantProfileCubit(sl<LegalConsultantRepository>(), holder),
  );
  sl.registerFactory<PhoneLoginCubit>(
    () => PhoneLoginCubit(authRepository: sl<AuthRepository>()),
  );
  sl.registerFactory<EmailLoginCubit>(
    () => EmailLoginCubit(
      authRepository: sl<AuthRepository>(),
    ),
  );
  sl.registerFactoryParam<OtpVerificationCubit, OtpTarget, void>(
    (target, _) => OtpVerificationCubit(
      target: target,
      verifyPhoneOtpUseCase: sl<VerifyPhoneOtpUseCase>(),
      verifyEmailOtpUseCase: sl<VerifyEmailOtpUseCase>(),
      sendPhoneOtpUseCase: sl<SendPhoneOtpUseCase>(),
      sendEmailOtpUseCase: sl<SendEmailOtpUseCase>(),
      submitRegistrationDraftUseCase: sl<SubmitRegistrationDraftUseCase>(),
      clearRegistrationDraftUseCase: sl<ClearRegistrationDraftUseCase>(),
    ),
  );
  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      getMyProfileUseCase: sl<GetMyProfileUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
      getMyRolesUseCase: sl<GetMyRolesUseCase>(),
      listPharmaciesUseCase: sl<ListMyPharmaciesUseCase>(),
    ),
  );
  sl.registerFactory<NotificationInboxCubit>(
    () => NotificationInboxCubit(inbox: sl<NotificationInboxUseCase>()),
  );
  sl.registerFactory<NotificationPreferencesCubit>(
    () => NotificationPreferencesCubit(
      preferences: sl<NotificationPreferencesUseCase>(),
    ),
  );
  sl.registerFactory<UnreadNotificationsCubit>(
    () => UnreadNotificationsCubit(inbox: sl<NotificationInboxUseCase>()),
  );
  sl.registerFactory<PharmacyOwnerGateCubit>(
    () => PharmacyOwnerGateCubit(getRoles: sl<GetMyRolesUseCase>()),
  );
  sl.registerFactory<JobListCubit>(
    () => JobListCubit(
      jobs: sl<OwnerJobsUseCase>(),
      pharmacies: sl<ListMyPharmaciesUseCase>(),
    ),
  );
  sl.registerFactory<SeekerJobSearchCubit>(
    () => SeekerJobSearchCubit(
      jobs: sl<SearchJobsUseCase>(),
      getRoles: sl<GetMyRolesUseCase>(),
      getGovernorates: sl<GetGovernoratesUseCase>(),
      applications: sl<ApplicationsUseCase>(),
    ),
  );
  sl.registerFactory<SavedJobsCubit>(
    () => SavedJobsCubit(
      savedJobs: sl<SavedJobsUseCase>(),
      applications: sl<ApplicationsUseCase>(),
    ),
  );
  sl.registerFactoryParam<SeekerJobDetailsCubit, String, double?>(
    (jobId, distanceKm) => SeekerJobDetailsCubit(
      jobId: jobId,
      distanceKm: distanceKm,
      getDetails: sl<GetSeekerJobDetailsUseCase>(),
      applications: sl<ApplicationsUseCase>(),
      savedJobs: sl<SavedJobsUseCase>(),
    ),
  );
  sl.registerFactory<MyApplicationsCubit>(
    () => MyApplicationsCubit(applications: sl<ApplicationsUseCase>()),
  );
  sl.registerFactory<PlansCubit>(() => PlansCubit(sl<PlansUseCase>()));
  sl.registerFactoryParam<CareerConsultationsCubit, bool, void>(
    (admin, _) => CareerConsultationsCubit(
      sl<CareerConsultationsUseCase>(),
      admin: admin,
    ),
  );
  sl.registerFactory<UrgentListCubit>(
    () => UrgentListCubit(service: sl<UrgentServiceUseCase>()),
  );
  sl.registerFactory<UrgentOwnerCubit>(
    () => UrgentOwnerCubit(
      service: sl<UrgentServiceUseCase>(),
      pharmacies: sl<ListMyPharmaciesUseCase>(),
      locations: sl<EgyptLocationRepository>(),
      history: sl<UrgentHistoryLocalDataSource>(),
    ),
  );
  sl.registerFactory<UrgentAdminCubit>(
    () => UrgentAdminCubit(sl<UrgentServiceUseCase>()),
  );
  sl.registerFactory<UrgentResponsesCubit>(
    () => UrgentResponsesCubit(sl<UrgentServiceUseCase>()),
  );
  sl.registerFactoryParam<OwnerApplicationsCubit, String, void>(
    (jobId, _) => OwnerApplicationsCubit(
      jobId: jobId,
      applications: sl<ApplicationsUseCase>(),
    ),
  );
  sl.registerFactory<OwnerApplicationsFeedCubit>(
    () => OwnerApplicationsFeedCubit(sl<ApplicationsUseCase>()),
  );
  sl.registerFactoryParam<JobFormCubit, String?, void>(
    (jobId, _) => JobFormCubit(
      jobId: jobId,
      jobs: sl<OwnerJobsUseCase>(),
      pharmacies: sl<ListMyPharmaciesUseCase>(),
      locations: sl<EgyptLocationRepository>(),
    ),
  );
  sl.registerFactoryParam<JobDetailsCubit, String, void>(
    (jobId, _) => JobDetailsCubit(jobId: jobId, jobs: sl<OwnerJobsUseCase>()),
  );
  sl.registerFactory<PharmacyListCubit>(
    () => PharmacyListCubit(
      listPharmacies: sl<ListMyPharmaciesUseCase>(),
      getGovernorates: sl<GetGovernoratesUseCase>(),
    ),
  );
  sl.registerFactoryParam<PharmacyFormCubit, String?, void>(
    (pharmacyId, _) => PharmacyFormCubit(
      pharmacyId: pharmacyId,
      getPharmacy: sl<GetPharmacyUseCase>(),
      getRequest: sl<GetPharmacyRequestUseCase>(),
      getGovernorates: sl<GetGovernoratesUseCase>(),
      add: sl<AddPharmacyUseCase>(),
      update: sl<UpdatePharmacyUseCase>(),
    ),
  );
  sl.registerFactoryParam<PharmacyDetailsCubit, String, void>(
    (pharmacyId, _) => PharmacyDetailsCubit(
      pharmacyId: pharmacyId,
      getPharmacy: sl<GetPharmacyUseCase>(),
      getRequest: sl<GetPharmacyRequestUseCase>(),
      getGovernorates: sl<GetGovernoratesUseCase>(),
    ),
  );
  sl.registerFactoryParam<PharmacyLocationCubit, String, void>(
    (pharmacyId, _) => PharmacyLocationCubit(
      pharmacyId: pharmacyId,
      getPharmacy: sl<GetPharmacyUseCase>(),
      captureLocation: sl<CapturePharmacyLocationUseCase>(),
    ),
  );
  sl.registerFactoryParam<PharmacyVerificationCubit, String, void>(
    (pharmacyId, _) => PharmacyVerificationCubit(
      pharmacyId: pharmacyId,
      getPharmacy: sl<GetPharmacyUseCase>(),
      getRequest: sl<GetPharmacyRequestUseCase>(),
      getProfile: sl<GetMyProfileUseCase>(),
      start: sl<StartPharmacyVerificationUseCase>(),
      capture: sl<CaptureVerificationPhotoUseCase>(),
      prepare: sl<PrepareVerificationPhotoUseCase>(),
      upload: sl<UploadPharmacyEvidenceUseCase>(),
      submit: sl<SubmitPharmacyVerificationUseCase>(),
      cleanup: sl<CleanupVerificationFilesUseCase>(),
    ),
  );
  sl.registerFactory<AdminEntryCubit>(
    () => AdminEntryCubit(getStatus: sl<GetAdminStatusUseCase>()),
  );
  sl.registerFactory<AdminLegalConsultationsCubit>(
    () => AdminLegalConsultationsCubit(sl<AdminLegalConsultationsUseCase>()),
  );
  sl.registerFactory<AdminGateCubit>(
    () => AdminGateCubit(getStatus: sl<GetAdminStatusUseCase>()),
  );
  sl.registerFactory<AdminMfaCubit>(
    () => AdminMfaCubit(
      prepare: sl<PrepareAdminMfaUseCase>(),
      verify: sl<VerifyAdminMfaUseCase>(),
      cleanup: sl<CleanupAdminMfaUseCase>(),
      refresh: sl<RefreshAdminSessionUseCase>(),
      getStatus: sl<GetAdminStatusUseCase>(),
    ),
  );
  sl.registerFactoryParam<AdminQueueCubit, AdminReviewKind, void>(
    (kind, _) =>
        AdminQueueCubit(listQueue: sl<ListAdminQueueUseCase>(), kind: kind),
  );
  sl.registerFactory<AdminPharmacyQueueCubit>(
    () =>
        AdminPharmacyQueueCubit(listQueue: sl<ListAdminPharmacyQueueUseCase>()),
  );
  sl.registerFactoryParam<AdminReviewCubit, String, AdminReviewKind?>(
    (requestId, kind) => AdminReviewCubit(
      requestId: requestId,
      claim: sl<ClaimAdminVerificationUseCase>(),
      release: sl<ReleaseAdminVerificationUseCase>(),
      decide: sl<DecideAdminVerificationUseCase>(),
      download: sl<DownloadAdminEvidenceUseCase>(),
      getBranches: sl<GetSyndicateBranchesUseCase>(),
      getBarBranches: sl<GetBarBranchesUseCase>(),
      kind: kind ?? AdminReviewKind.practitioner,
      evidenceHolder: AdminEvidenceHolder(),
    ),
  );
  sl.registerFactoryParam<AdminPharmacyReviewCubit, String, void>(
    (requestId, _) => AdminPharmacyReviewCubit(
      requestId: requestId,
      claim: sl<ClaimAdminPharmacyVerificationUseCase>(),
      release: sl<ReleaseAdminPharmacyVerificationUseCase>(),
      decide: sl<DecideAdminPharmacyVerificationUseCase>(),
      download: sl<DownloadAdminPharmacyEvidenceUseCase>(),
      getGovernorates: sl<GetGovernoratesUseCase>(),
      evidenceHolder: AdminEvidenceHolder(),
    ),
  );
  sl.registerFactoryParam<VerificationDetailsCubit, VerificationKind, void>(
    (kind, _) => VerificationDetailsCubit(
      getRequest: sl<GetMyVerificationRequestUseCase>(),
      getBranches: sl<GetSyndicateBranchesUseCase>(),
      getProfile: sl<GetMyProfileUseCase>(),
      getRoles: sl<GetMyRolesUseCase>(),
      kind: kind,
    ),
  );
  sl.registerFactoryParam<VerificationCaptureCubit, VerificationDocument, void>(
    (document, _) => VerificationCaptureCubit(
      document: document,
      getRequest: sl<GetMyVerificationRequestUseCase>(),
      start: sl<StartVerificationUseCase>(),
      capture: sl<CaptureVerificationPhotoUseCase>(),
      prepare: sl<PrepareVerificationPhotoUseCase>(),
      upload: sl<UploadVerificationFileUseCase>(),
      submit: sl<SubmitVerificationUseCase>(),
      cleanup: sl<CleanupVerificationFilesUseCase>(),
    ),
  );
  sl.registerFactoryParam<VerificationStatusCubit, VerificationKind, void>(
    (kind, _) => VerificationStatusCubit(
      getRequest: sl<GetMyVerificationRequestUseCase>(),
      kind: kind,
    ),
  );
}
