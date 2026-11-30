import 'package:medarkan/core/l10n/generated/app_localizations.dart';

String urgentErrorMessage(AppLocalizations l10n, String? code) =>
    switch (code) {
      'not_verified' || 'credential_expired' => l10n.urgentNotVerifiedError,
      'wrong_role' ||
      'plan_not_found' ||
      'subscription_role_mismatch' => l10n.urgentWrongRoleError,
      'pharmacy_not_found' => l10n.urgentPharmacyMissingError,
      'pharmacy_not_verified' => l10n.urgentPharmacyUnverifiedError,
      'pharmacy_location_required' => l10n.urgentPharmacyLocationError,
      'pharmacy_suspended' => l10n.urgentPharmacySuspendedError,
      'request_expired' ||
      'request_not_live' ||
      'request_not_found' ||
      'response_not_found' ||
      'invalid_state' => l10n.urgentExpiredError,
      'consent_required' => l10n.urgentConsentError,
      'invalid_area' ||
      'invalid_location_details' ||
      'invalid_start_time' ||
      'invalid_duration' ||
      'invalid_fee' ||
      'invalid_eta' ||
      'invalid_outcome' ||
      'invalid_filter' => l10n.urgentInvalidFormError,
      'active_request_exists' => l10n.urgentActiveExistsError,
      'too_many_requests_today' ||
      'too_many_responses_today' => l10n.urgentTooManyError,
      'contact_phone_required' ||
      'invalid_phone' => l10n.urgentContactPhoneError,
      'already_responded' => l10n.urgentAlreadyRespondedError,
      'cannot_respond_own' => l10n.urgentOwnRequestError,
      'unauthorized' ||
      'profile_missing' ||
      'forbidden' => l10n.urgentForbiddenError,
      _ => l10n.urgentGenericError,
    };

String urgentStatusMessage(AppLocalizations l10n, String status) =>
    switch (status) {
      'awaiting_payment' => l10n.urgentPaymentPending,
      'live' => l10n.urgentLiveLabel,
      'matched' => l10n.urgentStatusMatched,
      'expired' => l10n.urgentStatusExpired,
      'cancelled' => l10n.urgentStatusCancelled,
      'completed' => l10n.urgentStatusCompleted,
      'no_show' => l10n.urgentStatusNoShow,
      _ => l10n.urgentGenericError,
    };

String urgentResponseStatusMessage(AppLocalizations l10n, String status) =>
    switch (status) {
      'chosen' => l10n.urgentChosen,
      'rejected' => l10n.urgentNotChosen,
      'withdrawn' => l10n.urgentStatusWithdrawn,
      _ => l10n.urgentWaiting,
    };
