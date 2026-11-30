import 'package:equatable/equatable.dart';
import 'package:medarkan/features/verification/domain/entities/verification_document_type.dart';

class VerificationSession extends Equatable {
  const VerificationSession({
    required this.requestId,
    required this.document,
    required this.challengeCode,
    required this.challengeExpiresAt,
    required this.uploadBatchId,
  });

  final String requestId;
  final VerificationDocument document;
  final String challengeCode;
  final DateTime challengeExpiresAt;
  final String uploadBatchId;

  @override
  List<Object?> get props => [
    requestId,
    document,
    challengeCode,
    challengeExpiresAt,
    uploadBatchId,
  ];
}
