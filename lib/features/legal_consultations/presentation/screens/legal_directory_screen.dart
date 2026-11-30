import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/legal_consultations/presentation/cubit/legal_owner_cubits.dart';

class LegalDirectoryScreen extends StatelessWidget {
  const LegalDirectoryScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenWrapper(
    appBar: AppBar(title: Text(context.l10n.legalDirectoryTitle)),
    child: BlocBuilder<LegalDirectoryCubit, LegalDirectoryState>(
      builder: (context, state) {
        if (state.status == LegalOwnerLoad.loading)
          return const AppLoadingSkeleton(rows: 6);
        if (state.items.isEmpty)
          return Center(child: Text(context.l10n.legalDirectoryEmpty));
        return ListView.separated(
          itemCount: state.items.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, i) {
            final c = state.items[i];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.balance)),
              title: Text(c.fullName),
              subtitle: Text(
                '${c.years} ${context.l10n.legalOwnerYears} · ${c.ratingAvg.toStringAsFixed(1)} ★ · ${c.ratePiasters ~/ 100} EGP',
              ),
              trailing: c.isNew
                  ? Chip(label: Text(context.l10n.legalNewConsultant))
                  : null,
              onTap: () => context.push(
                AppRoutes.legalDirectoryConsultantLocation(c.id),
              ),
            );
          },
        );
      },
    ),
  );
}
