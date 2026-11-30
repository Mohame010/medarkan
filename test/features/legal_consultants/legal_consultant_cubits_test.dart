import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/domain/repositories/legal_consultant_repository.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';

void main() {
  final request = LegalRequestSummary(
    id: '00000000-0000-4000-8000-000000000001',
    category: 'other',
    urgency: 'normal',
    governorateId: 1,
    title: 'A legal request',
    description: 'Private case description',
    attachmentCount: 1,
    isDirect: false,
    publishedAtRaw: '2026-11-08T08:00:00Z',
    expiresAt: DateTime.utc(2026, 11, 15),
  );

  test(
    'unverified consultants can view descriptions but cannot propose',
    () async {
      final repository = _FakeRepository(verified: false, requests: [request]);
      final holder = LegalConsultationMemoryHolder();
      final listCubit = LegalRequestListCubit(
        repository: repository,
        holder: holder,
      );

      await listCubit.load();

      expect(
        listCubit.state.items.single.description,
        'Private case description',
      );
      expect(holder.description(request.id), 'Private case description');
      await listCubit.close();

      final detailsCubit = LegalRequestDetailsCubit(
        requestId: request.id,
        repository: repository,
        holder: holder,
      );
      await detailsCubit.load();

      expect(detailsCubit.state.isVerified, isFalse);
      expect(detailsCubit.state.canPropose, isFalse);
      expect(holder.description(request.id), 'Private case description');
      await detailsCubit.close();
    },
  );

  test('proposal validation blocks contact information before RPC', () async {
    final repository = _FakeRepository(verified: true, requests: [request]);
    final cubit = LegalRequestDetailsCubit(
      requestId: request.id,
      repository: repository,
      holder: LegalConsultationMemoryHolder(),
    );

    expect(
      cubit.validateMessage('Call me on 01012345678'),
      'contact_info_not_allowed',
    );
    await cubit.submit(message: 'Call me on 01012345678', consent: true);
    expect(repository.submitCalls, 0);
    expect(cubit.state.errorCode, 'contact_info_not_allowed');
    await cubit.close();
  });

  test(
    'proposal validation accepts up to 1000 clean Arabic characters only',
    () async {
      final cubit = LegalRequestDetailsCubit(
        requestId: request.id,
        repository: _FakeRepository(verified: true, requests: [request]),
        holder: LegalConsultationMemoryHolder(),
      );

      expect(
        cubit.validateMessage('أستطيع مراجعة الطلب وتوضيح الخطوات.'),
        isNull,
      );
      expect(cubit.validateMessage(List.filled(1000, 'ا').join()), isNull);
      expect(
        cubit.validateMessage(List.filled(1001, 'ا').join()),
        'invalid_proposal',
      );
      expect(cubit.validateMessage('Review this 🙂'), 'invalid_proposal');
      await cubit.close();
    },
  );

  test(
    'consultant dashboard separates urgent and latest regular requests',
    () async {
      LegalRequestSummary makeRequest(String id, String urgency) =>
          LegalRequestSummary(
            id: id,
            category: 'general_civil',
            urgency: urgency,
            governorateId: 1,
            title: 'Request $id',
            description: null,
            attachmentCount: null,
            isDirect: false,
            publishedAtRaw: '2026-11-08T08:00:00Z',
            expiresAt: DateTime.utc(2026, 11, 15),
          );
      final requests = [
        makeRequest('urgent', 'urgent'),
        makeRequest('one', 'normal'),
        makeRequest('two', 'normal'),
        makeRequest('three', 'normal'),
        makeRequest('four', 'normal'),
      ];
      final cubit = ConsultantDashboardCubit(
        _FakeRepository(verified: true, requests: requests),
      );

      await cubit.load();

      expect(cubit.state.latestUrgentRequest?.id, 'urgent');
      expect(cubit.state.recentRequests.map((item) => item.id), [
        'one',
        'two',
        'three',
      ]);
      await cubit.close();
    },
  );

  test('direct proposal is labelled no-quota by request contract', () async {
    final direct = LegalRequestSummary(
      id: request.id,
      category: request.category,
      urgency: request.urgency,
      governorateId: request.governorateId,
      title: request.title,
      description: request.description,
      attachmentCount: request.attachmentCount,
      isDirect: true,
      publishedAtRaw: request.publishedAtRaw,
      expiresAt: DateTime.utc(2026, 11, 15),
    );
    final repository = _FakeRepository(verified: true, requests: [direct]);
    final holder = LegalConsultationMemoryHolder();
    final cubit = LegalRequestDetailsCubit(
      requestId: direct.id,
      repository: repository,
      holder: holder,
    );

    await cubit.load();

    expect(cubit.state.request!.isDirect, isTrue);
    expect(cubit.state.canPropose, isTrue);
    await cubit.close();
  });
}

class _FakeRepository implements LegalConsultantRepository {
  _FakeRepository({required this.verified, required this.requests});
  final bool verified;
  final List<LegalRequestSummary> requests;
  int submitCalls = 0;

  @override
  Future<ApiResult<ConsultantEntitlements>> entitlements() async =>
      ApiResult.success(
        ConsultantEntitlements(
          canPropose: verified,
          verificationState: verified ? 'verified' : 'unverified',
          freeLimit: 3,
          freeRemaining: 3,
          freeResetsAt: null,
          subscriptionRemaining: 0,
        ),
      );

  @override
  Future<ApiResult<List<LegalRequestSummary>>> listRequests({
    required LegalRequestFilters filters,
    String? afterPublishedAt,
    String? afterId,
    int limit = 20,
  }) async => ApiResult.success(requests);

  @override
  Future<ApiResult<LegalRequestSummary>> getRequest(String requestId) async =>
      ApiResult.success(requests.single);

  @override
  Future<ApiResult<String>> submitProposal({
    required String requestId,
    required String message,
    required bool consent,
    String? contactPhone,
  }) async {
    submitCalls++;
    return const ApiResult.success('00000000-0000-4000-8000-000000000002');
  }

  @override
  Future<ApiResult<void>> declineDirect(String requestId) async =>
      const ApiResult.success(null);
  @override
  Future<ApiResult<LegalMatch>> getMatch(String requestId) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<ConsultantOwnProfile>> getProfile() =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<LegalProposal>>> myProposals({
    String? afterCreatedAt,
    String? afterId,
    int limit = 20,
  }) async => const ApiResult.success([]);
  @override
  Future<ApiResult<List<ConsultantPlan>>> plans() async =>
      const ApiResult.success([]);
  @override
  Future<ApiResult<List<ConsultantReview>>> reviews({
    String? afterCreatedAt,
    String? afterRequestId,
    int limit = 20,
  }) async => const ApiResult.success([]);
  @override
  Future<ApiResult<void>> updateProfile({
    required List<String> specialties,
    required String bio,
    required int hourlyRatePiasters,
  }) async => const ApiResult.success(null);
  @override
  Future<ApiResult<void>> withdrawProposal(String proposalId) async =>
      const ApiResult.success(null);
}
