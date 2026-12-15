import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/di/injection_container.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';

class HomeUrgentApplicantsSection extends StatelessWidget {
  const HomeUrgentApplicantsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<UrgentOwnerCubit>()..load(),
    child: const _UrgentApplicantsContent(),
  );
}

class _UrgentApplicantsContent extends StatefulWidget {
  const _UrgentApplicantsContent();

  @override
  State<_UrgentApplicantsContent> createState() =>
      _UrgentApplicantsContentState();
}

class _UrgentApplicantsContentState extends State<_UrgentApplicantsContent> {
  bool _showAll = false;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<UrgentOwnerCubit, UrgentOwnerState>(
    builder: (context, state) {
      final requests = state.requests
          .where((request) => request.status == 'live' || request.isSuccessful)
          .toList(growable: false);
      if (requests.isEmpty) return const SizedBox.shrink();
      final visibleRequests = _showAll ? requests : requests.take(3).toList();
      final l10n = context.l10n;
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.urgentOwnerApplicantsTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final request in visibleRequests) ...[
              if (request != visibleRequests.first)
                const SizedBox(height: AppSpacing.sm),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: Text(request.pharmacyName),
                  subtitle: Text(
                    '${request.area} · ${urgentStatusMessage(l10n, request.status)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await context.push(
                      AppRoutes.urgentOwnerApplicantsLocation(request.id),
                    );
                    if (context.mounted) {
                      context.read<UrgentOwnerCubit>().load();
                    }
                  },
                ),
              ),
            ],
            if (!_showAll && requests.length > 3) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text(l10n.urgentOwnerApplicantsShowMore),
              ),
            ],
          ],
        ),
      );
    },
  );
}
