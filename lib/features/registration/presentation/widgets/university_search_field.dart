import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/cubit/locale_cubit.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';

class UniversitySearchField extends StatelessWidget {
  const UniversitySearchField({
    super.key,
    required this.value,
    required this.universities,
    required this.onChanged,
    this.errorText,
  });

  final University? value;
  final List<University> universities;
  final ValueChanged<University?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.read<LocaleCubit>().state.locale.languageCode;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openPicker(context, languageCode),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: context.l10n.universityLabel,
          errorText: errorText,
          prefixIcon: const Icon(Icons.school_outlined),
          suffixIcon: const Icon(Icons.search),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        child: Text(
          value?.localizedName(languageCode) ?? context.l10n.selectUniversity,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: value == null
              ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                )
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context, String languageCode) async {
    final selected = await showModalBottomSheet<University>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _UniversityPicker(
        universities: universities,
        languageCode: languageCode,
      ),
    );
    if (selected != null) onChanged(selected);
  }
}

class _UniversityPicker extends StatefulWidget {
  const _UniversityPicker({
    required this.universities,
    required this.languageCode,
  });

  final List<University> universities;
  final String languageCode;

  @override
  State<_UniversityPicker> createState() => _UniversityPickerState();
}

class _UniversityPickerState extends State<_UniversityPicker> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() =>
      setState(() => _query = _searchController.text.trim().toLowerCase());

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.universities
        .where((university) {
          final name = university
              .localizedName(widget.languageCode)
              .toLowerCase();
          return _query.isEmpty || name.contains(_query);
        })
        .toList(growable: false);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.universityLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: context.l10n.searchLookupHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).deleteButtonTooltip,
                          onPressed: _searchController.clear,
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(context.l10n.noResultsFound))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final university = filtered[index];
                          return ListTile(
                            key: ValueKey(university.id),
                            minVerticalPadding: AppSpacing.sm,
                            leading: const Icon(Icons.school_outlined),
                            title: Text(
                              university.localizedName(widget.languageCode),
                            ),
                            onTap: () => Navigator.pop(context, university),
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
