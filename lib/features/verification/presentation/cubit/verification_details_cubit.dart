import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/auth/domain/usecases/get_my_roles_use_case.dart';
import 'package:medarkan/features/home/domain/usecases/get_my_profile_use_case.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/usecases/get_syndicate_branches_use_case.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';
import 'package:medarkan/features/verification/domain/entities/verification_request.dart';
import 'package:medarkan/features/verification/domain/usecases/get_my_verification_request_use_case.dart';

sealed class VerificationDetailsState {}

final class VerificationDetailsInitial extends VerificationDetailsState {}

final class VerificationDetailsLoading extends VerificationDetailsState {}

class VerificationDetailsReady extends VerificationDetailsState {
  VerificationDetailsReady({
    required this.fullName,
    required this.allowedTypes,
    this.request,
    this.branches = const [],
    this.registrationError,
    this.branchError,
    this.expiryError,
  });

  final String fullName;
  final List<VerificationDocumentType> allowedTypes;
  final VerificationRequest? request;
  final List<SyndicateBranch> branches;
  final String? registrationError;
  final String? branchError;
  final String? expiryError;

  VerificationDocumentType get initialType =>
      request?.documentType ?? allowedTypes.first;

  VerificationDetailsReady copyWith({
    String? registrationError,
    String? branchError,
    String? expiryError,
  }) => VerificationDetailsReady(
    fullName: fullName,
    allowedTypes: allowedTypes,
    request: request,
    branches: branches,
    registrationError: registrationError,
    branchError: branchError,
    expiryError: expiryError,
  );
}

final class VerificationDetailsSuccess extends VerificationDetailsState {
  VerificationDetailsSuccess(this.document);
  final VerificationDocument document;
}

final class VerificationDetailsFailure extends VerificationDetailsState {
  VerificationDetailsFailure(this.code);
  final String code;
}

class VerificationDetailsCubit extends Cubit<VerificationDetailsState> {
  VerificationDetailsCubit({
    required GetMyVerificationRequestUseCase getRequest,
    required GetSyndicateBranchesUseCase getBranches,
    required GetMyProfileUseCase getProfile,
    required GetMyRolesUseCase getRoles,
    this.kind = VerificationKind.practitioner,
  }) : _getRequest = getRequest,
       _getBranches = getBranches,
       _getProfile = getProfile,
       _getRoles = getRoles,
       super(VerificationDetailsInitial());

  final GetMyVerificationRequestUseCase _getRequest;
  final GetSyndicateBranchesUseCase _getBranches;
  final GetMyProfileUseCase _getProfile;
  final GetMyRolesUseCase _getRoles;
  final VerificationKind kind;

  Future<void> load() async {
    emit(VerificationDetailsLoading());
    try {
      final profile = await _getProfile();
      final roles = await _getRoles();
      final request = await _getRequest(kind: kind);
      if (isClosed) return;

      if (profile.isFailure || roles.isFailure || request.isFailure) {
        emit(
          VerificationDetailsFailure(
            profile.failureOrNull?.code ??
                roles.failureOrNull?.code ??
                request.failureOrNull?.code ??
                'unknown',
          ),
        );
        return;
      }

      final roleCodes = roles.dataOrNull ?? const [];
      final allowedTypes = kind == VerificationKind.consultant &&
              roleCodes.contains('legal_consultant')
          ? const [VerificationDocumentType.consultantBar]
          : VerificationDocumentType.allowedForRoles(roleCodes);
      if (allowedTypes.isEmpty) {
        emit(VerificationDetailsFailure('wrong_role'));
        return;
      }

      final needsBranches = allowedTypes.contains(
        VerificationDocumentType.syndicateCard,
      );
      final branches = needsBranches ? await _getBranches() : null;
      if (isClosed) return;
      if ((branches?.isFailure ?? false) ||
          (needsBranches && (branches?.dataOrNull?.isEmpty ?? true))) {
        AppLogger.debug(
          'load failed: branchLookupCode=${branches?.failureOrNull?.code ?? 'empty'}',
          tag: 'VerificationDetails',
        );
        emit(
          VerificationDetailsFailure(
            branches?.failureOrNull?.code ?? 'unknown_reference',
          ),
        );
        return;
      }

      AppLogger.debug(
        'load ready: branchCount=${branches?.dataOrNull?.length ?? 0}',
        tag: 'VerificationDetails',
      );

      emit(
        VerificationDetailsReady(
          fullName: profile.dataOrNull!.fullName,
          allowedTypes: allowedTypes,
          request: request.dataOrNull,
          branches: branches?.dataOrNull ?? const [],
        ),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Verification details load failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed) emit(VerificationDetailsFailure('unknown'));
    }
  }

  Future<void> submit({
    required VerificationDocument document,
    required bool consent,
  }) async {
    final current = state;
    if (current is! VerificationDetailsReady ||
        !current.allowedTypes.contains(document.type)) {
      AppLogger.debug(
        'submit ignored: stateOrDocumentTypeInvalid',
        tag: 'VerificationDetails',
      );
      return;
    }

    AppLogger.debug(
      'submit: type=${document.type.code}, branchSelected=${document.branchId != null}, '
      'branchInLoadedLookup=${current.branches.any((branch) => branch.id == document.branchId)}',
      tag: 'VerificationDetails',
    );

    final registrationError =
        document.type.requiresSyndicateDetails &&
            (document.registrationNumber?.trim().isEmpty ?? true)
        ? 'validationRequiredField'
        : null;
    final branchError =
        document.type.requiresSyndicateDetails && document.branchId == null
        ? 'validationRequiredField'
        : null;
    final expiryError = document.type.requiresSyndicateDetails
        ? document.claimedExpiryDate == null
              ? 'validationRequiredField'
              : null
        : document.claimedExpiryYear == null
        ? 'validationYearInvalid'
        : null;
    if (registrationError != null ||
        branchError != null ||
        expiryError != null ||
        !consent) {
      AppLogger.debug(
        'submit blocked locally: registrationMissing=${registrationError != null}, '
        'branchMissing=${branchError != null}, expiryMissing=${expiryError != null}',
        tag: 'VerificationDetails',
      );
      emit(
        current.copyWith(
          registrationError: registrationError,
          branchError: branchError,
          expiryError: expiryError,
        ),
      );
      return;
    }

    emit(VerificationDetailsSuccess(document));
  }
}
