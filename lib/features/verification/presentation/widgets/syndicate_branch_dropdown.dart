import 'package:flutter/material.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_colors.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';

class SyndicateBranchDropdown extends StatelessWidget {
  const SyndicateBranchDropdown({
    required this.branches,
    required this.selectedBranchId,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final List<SyndicateBranch> branches;
  final int? selectedBranchId;
  final ValueChanged<int?> onChanged;
  final String? errorText;

  Future<void> _openSearch(BuildContext context) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SyndicateBranchSearchSheet(
        branches: branches,
        selectedBranchId: selectedBranchId,
      ),
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final primaryColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final mutedColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textMutedLight;
    final fillColor = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.inputBackground;
    final selected = selectedBranchId == null
        ? null
        : branches.where((branch) => branch.id == selectedBranchId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: l10n.verificationSyndicateBranchLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: () => _openSearch(context),
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: errorText,
              hintText: l10n.verificationSyndicateBranchHint,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: mutedColor,
              ),
              filled: true,
              fillColor: fillColor,
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              prefixIcon: const Icon(Icons.location_city_outlined),
              prefixIconColor: mutedColor,
              suffixIcon: IconButton(
                tooltip: l10n.verificationSearchBranches,
                onPressed: () => _openSearch(context),
                icon: const Icon(Icons.search_rounded),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide.none,
              ),
            ),
            child: Text(
              selected == null
                  ? l10n.verificationSearchBranches
                  : isArabic
                  ? selected.nameAr
                  : selected.nameEn,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: selected == null ? mutedColor : primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SyndicateBranchSearchSheet extends StatefulWidget {
  const _SyndicateBranchSearchSheet({
    required this.branches,
    required this.selectedBranchId,
  });

  final List<SyndicateBranch> branches;
  final int? selectedBranchId;

  @override
  State<_SyndicateBranchSearchSheet> createState() =>
      _SyndicateBranchSearchSheetState();
}

class _SyndicateBranchSearchSheetState
    extends State<_SyndicateBranchSearchSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final query = _query.trim().toLowerCase();
    final filtered = widget.branches
        .where((branch) {
          final ar = branch.nameAr.toLowerCase();
          final en = branch.nameEn.toLowerCase();
          return query.isEmpty || ar.contains(query) || en.contains(query);
        })
        .toList(growable: false);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusLg),
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.verificationSearchBranches,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.verificationSearchBranchesHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.clear_rounded),
                        ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(l10n.verificationNoBranchesFound))
                    : ListView.separated(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final branch = filtered[index];
                          final selected = branch.id == widget.selectedBranchId;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: selected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            title: Text(
                              isArabic ? branch.nameAr : branch.nameEn,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => Navigator.of(context).pop(branch.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
