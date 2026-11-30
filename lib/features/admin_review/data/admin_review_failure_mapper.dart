import 'package:medarkan/core/error/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _adminErrorCodes = {
  'forbidden',
  'request_not_found',
  'invalid_state',
  'already_claimed',
  'not_claimed_by_you',
  'cannot_review_own',
  'invalid_decision',
  'invalid_reason',
  'registration_number_taken',
  'invalid_expiry',
  'license_taken',
};

Failure mapAdminPostgrestFailure(PostgrestException error) {
  final code = _adminErrorCodes.contains(error.message)
      ? error.message
      : 'unknown';
  return ServerFailure(message: code, code: code);
}
