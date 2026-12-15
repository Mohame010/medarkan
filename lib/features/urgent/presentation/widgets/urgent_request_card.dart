import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/urgent/domain/entities/urgent_entities.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_card_pill.dart';

class UrgentRequestCard extends StatelessWidget {
  const UrgentRequestCard({
    required this.request,
    required this.onRespond,
    super.key,
    this.busy = false,
  });

  final UrgentRequest request;
  final VoidCallback? onRespond;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final currency = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(request.feePiasters / 100);

    final time = DateFormat.jm(
      l10n.localeName,
    ).format(request.startsAt.toLocal());

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: isDark
              ? AppColors.error.withAlpha(80)
              : AppColors.error.withAlpha(50),
          width: 1.2,
        ),
      ),
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: AppColors.error,
                          ),
                        ),
                        const TextSpan(text: '  '),
                        TextSpan(text: l10n.urgentTodayCoverage),
                      ],
                    ),
                    style: const TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
                if (request.distanceKm != null)
                  Text(
                    l10n.urgentDistance(
                      NumberFormat(
                        '0.#',
                        l10n.localeName,
                      ).format(request.distanceKm),
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? AppColors.primaryTealLight
                          : AppColors.primaryTeal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              request.pharmacyName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textMutedLight,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    '${request.area} • ${l10n.urgentSubtitleHint}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceVariantDark
                    : AppColors.softTealContainer.withAlpha(120),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.urgentFeeForShift,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.urgentPerShift(currency),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isDark
                              ? AppColors.primaryTealLight
                              : AppColors.primaryTealDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF352B12)
                          : AppColors.guildGoldContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: AppColors.guildGoldBorder),
                    ),
                    child: Text(
                      l10n.urgentShiftDurationValue(request.durationHours),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFFFD86B)
                            : AppColors.guildGoldText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Wrap(
            //   spacing: AppSpacing.sm,
            //   runSpacing: AppSpacing.xs,
            //   children: [
            //     UrgentCardPill(
            //       icon: Icons.payments_outlined,
            //       text: l10n.urgentInstantPayout,
            //     ),
            //     UrgentCardPill(
            //       icon: Icons.verified_user_outlined,
            //       text: l10n.urgentVerifiedInspection,
            //     ),
            //     UrgentCardPill(
            //       icon: Icons.schedule_outlined,
            //       text: l10n.urgentStartAtTime(time),
            //       highlighted: true,
            //     ),
            //   ],
            // ),
            // const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 44,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? theme.colorScheme.primary
                      : AppColors.primaryTeal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                onPressed: request.responded || busy ? null : onRespond,
                icon: busy
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        request.responded
                            ? Icons.check_circle_outline_rounded
                            : Icons.send_rounded,
                        size: 18,
                      ),
                label: Text(
                  request.responded
                      ? l10n.urgentResponded
                      : l10n.urgentAcceptImmediate,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
