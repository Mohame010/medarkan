import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_list_cubit.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_home_strip.dart';

class HomeUrgentSection extends StatelessWidget {
  const HomeUrgentSection({this.bottomSpacing = 0, super.key});

  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UrgentListCubit, UrgentListState>(
      buildWhen: (prev, current) =>
          prev.items.isNotEmpty != current.items.isNotEmpty ||
          prev.status != current.status,
      builder: (context, state) {
        if (state.items.isNotEmpty) {
          return Padding(
            padding: EdgeInsets.only(bottom: bottomSpacing),
            child: const UrgentHomeStrip(),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
