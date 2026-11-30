import 'package:medarkan/core/l10n/l10n.dart';

String adminRelativeTime(AppLocalizations l10n, DateTime submittedAt) {
  final rawDifference = DateTime.now().difference(submittedAt.toLocal());
  final difference = rawDifference.isNegative ? Duration.zero : rawDifference;
  if (difference.inMinutes < 1) return l10n.adminSubmittedNow;
  if (difference.inHours < 1) {
    return l10n.adminSubmittedMinutesAgo(difference.inMinutes);
  }
  if (difference.inDays < 1) {
    return l10n.adminSubmittedHoursAgo(difference.inHours);
  }
  return l10n.adminSubmittedDaysAgo(difference.inDays);
}
