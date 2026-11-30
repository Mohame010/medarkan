final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);

bool isUuid(String value) => _uuidPattern.hasMatch(value);

String buildVerificationUploadPath({
  required String userId,
  required String uploadBatchId,
  required String fileName,
}) {
  if (!isUuid(userId) || !isUuid(uploadBatchId)) {
    throw const FormatException('invalid_uuid');
  }
  if (!RegExp(r'^[a-z-]+[.]jpg$').hasMatch(fileName)) {
    throw const FormatException('invalid_slot');
  }
  return '$userId/$uploadBatchId/$fileName';
}
