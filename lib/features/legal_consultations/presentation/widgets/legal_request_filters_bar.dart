import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_consultant_cubits.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';

class LegalRequestFiltersBar extends StatefulWidget {
  const LegalRequestFiltersBar({required this.filters, super.key});

  final LegalRequestFilters filters;

  @override
  State<LegalRequestFiltersBar> createState() => _LegalRequestFiltersBarState();
}

class _LegalRequestFiltersBarState extends State<LegalRequestFiltersBar> {
  late final TextEditingController _searchController = TextEditingController(
    text: widget.filters.query ?? '',
  );
  Timer? _searchDebounce;

  @override
  void didUpdateWidget(covariant LegalRequestFiltersBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final query = widget.filters.query ?? '';
    if (query != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            maxLength: 80,
            onChanged: _scheduleSearch,
            decoration: InputDecoration(
              labelText: l10n.legalSearchRequests,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.legalClearFilters,
                      onPressed: () {
                        _searchController.clear();
                        _searchDebounce?.cancel();
                        _applySearch('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(l10n.legalOwnerRequestsFilterAll),
                selected: widget.filters.urgency == null,
                onSelected: (_) => _applyUrgency(null),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.priority_high_rounded, size: 18),
                label: Text(l10n.legalUrgent),
                selected: widget.filters.urgency == 'urgent',
                onSelected: (_) => _applyUrgency('urgent'),
              ),
              ChoiceChip(
                avatar: const Icon(Icons.schedule_outlined, size: 18),
                label: Text(l10n.legalNormal),
                selected: widget.filters.urgency == 'normal',
                onSelected: (_) => _applyUrgency('normal'),
              ),
              ActionChip(
                avatar: const Icon(Icons.balance_outlined, size: 18),
                label: Text(_categoryLabel(context)),
                onPressed: () => _showCategory(context),
              ),
              ActionChip(
                avatar: const Icon(Icons.location_on_outlined, size: 18),
                label: Text(_governorateLabel(context)),
                onPressed: () => _showGovernorate(context),
              ),
              if (widget.filters.category != null ||
                  widget.filters.governorateId != null ||
                  widget.filters.urgency != null ||
                  widget.filters.query?.isNotEmpty == true)
                TextButton(
                  onPressed: () => context
                      .read<LegalRequestListCubit>()
                      .applyFilters(const LegalRequestFilters()),
                  child: Text(l10n.legalClearFilters),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _categoryLabel(BuildContext context) {
    final category = widget.filters.category;
    if (category == null) return context.l10n.legalCategoryFilter;
    final specialty = context
        .read<LegalRequestLookups>()
        .specialties
        .where((item) => item.code == category)
        .firstOrNull;
    if (specialty == null) return context.l10n.legalAllCategories;
    return specialty.localizedName(Localizations.localeOf(context).languageCode);
  }

  String _governorateLabel(BuildContext context) {
    final id = widget.filters.governorateId;
    if (id == null) return context.l10n.governorateLabel;
    final governorate = context
        .read<LegalRequestLookups>()
        .governorates
        .where((item) => item.id == id)
        .firstOrNull;
    if (governorate == null) return context.l10n.legalAllGovernorates;
    return governorate.localizedName(
      Localizations.localeOf(context).languageCode,
    );
  }

  void _scheduleSearch(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _applySearch(value.trim()),
    );
  }

  Future<void> _applySearch(String query) async {
    if (!mounted) return;
    final filters = widget.filters;
    await context.read<LegalRequestListCubit>().applyFilters(
      LegalRequestFilters(
        category: filters.category,
        governorateId: filters.governorateId,
        urgency: filters.urgency,
        query: query.isEmpty ? null : query,
      ),
    );
  }

  Future<void> _applyUrgency(String? urgency) =>
      context.read<LegalRequestListCubit>().applyFilters(
        LegalRequestFilters(
          category: widget.filters.category,
          governorateId: widget.filters.governorateId,
          urgency: urgency,
          query: widget.filters.query,
        ),
      );

  Future<void> _showCategory(BuildContext context) async {
    final code = await showModalBottomSheet<String?>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(context.l10n.legalAllCategories),
              onTap: () => Navigator.pop(sheetContext, ''),
            ),
            for (final s in context.read<LegalRequestLookups>().specialties)
              ListTile(
                title: Text(
                  s.localizedName(Localizations.localeOf(context).languageCode),
                ),
                onTap: () => Navigator.pop(sheetContext, s.code),
              ),
          ],
        ),
      ),
    );
    if (!mounted || code == null) return;
    await context.read<LegalRequestListCubit>().applyFilters(
      LegalRequestFilters(
        category: code.isEmpty ? null : code,
        governorateId: widget.filters.governorateId,
        urgency: widget.filters.urgency,
        query: widget.filters.query,
      ),
    );
  }

  Future<void> _showGovernorate(BuildContext context) async {
    final id = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(context.l10n.legalAllGovernorates),
              onTap: () => Navigator.pop(sheetContext, -1),
            ),
            for (final g in context.read<LegalRequestLookups>().governorates)
              ListTile(
                title: Text(
                  g.localizedName(Localizations.localeOf(context).languageCode),
                ),
                onTap: () => Navigator.pop(sheetContext, g.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || id == null) return;
    await context.read<LegalRequestListCubit>().applyFilters(
      LegalRequestFilters(
        category: widget.filters.category,
        governorateId: id < 0 ? null : id,
        urgency: widget.filters.urgency,
        query: widget.filters.query,
      ),
    );
  }
}

class LegalRequestLookups {
  const LegalRequestLookups({
    required this.specialties,
    required this.governorates,
  });

  final List<LegalSpecialty> specialties;
  final List<Governorate> governorates;
}
