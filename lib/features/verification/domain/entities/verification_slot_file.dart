import 'package:equatable/equatable.dart';
import 'package:medarkan/core/verification/verification_evidence_slot.dart';

class VerificationSlotFile extends Equatable {
  const VerificationSlotFile({
    required this.slot,
    required this.originalPath,
    required this.uploadPath,
  });

  final VerificationEvidenceSlot slot;
  final String originalPath;
  final String uploadPath;

  @override
  List<Object?> get props => [slot, originalPath, uploadPath];
}
