import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_claim.dart';
import 'package:medarkan/features/admin_review/domain/entities/admin_review_kind_descriptor.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_evidence_holder.dart';
import 'package:medarkan/features/admin_review/presentation/utils/admin_review_session.dart';

const requestId = '550e8400-e29b-41d4-a716-446655440000';
final claim = AdminClaim(
  requestId: requestId,
  userId: '650e8400-e29b-41d4-a716-446655440000',
  kind: 'pharmacist',
  documentType: 'syndicate_card',
  submittedAt: DateTime.utc(2026, 10, 16),
  submittedFullName: 'Private applicant',
  registrationNumber: 'Private number',
  branchId: 1,
  claimedExpiryDate: null,
  challengeCode: 'Private code',
  uploadBatchId: '750e8400-e29b-41d4-a716-446655440000',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a claim completing after disposal is still released', () async {
    final pendingClaim = Completer<ApiResult<AdminClaim>>();
    var releases = 0;
    final session = AdminReviewSession<AdminClaim>(
      requestId: requestId,
      descriptor: AdminReviewKindDescriptor.practitioner,
      claim: (_) => pendingClaim.future,
      release: (_) async {
        releases++;
        return const ApiResult.success(null);
      },
      decide: (_, __, ___) async => const ApiResult.success(null),
      download: (_, __) async => throw UnimplementedError(),
      evidenceHolder: AdminEvidenceHolder(),
    );

    final claiming = session.claim();
    await session.dispose();
    pendingClaim.complete(ApiResult.success(claim));
    await claiming;

    expect(releases, 1);
  });
}
