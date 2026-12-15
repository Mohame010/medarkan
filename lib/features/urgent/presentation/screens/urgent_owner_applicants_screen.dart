import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_loading_skeleton.dart';
import 'package:medarkan/core/widgets/app_snack_bar.dart';
import 'package:medarkan/core/widgets/app_state_view.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';
import 'package:medarkan/features/urgent/presentation/cubit/urgent_owner_cubit.dart';
import 'package:medarkan/features/urgent/presentation/urgent_l10n.dart';
import 'package:medarkan/features/urgent/presentation/widgets/urgent_owner_dialogs.dart';

class UrgentOwnerApplicantsScreen extends StatefulWidget {
  const UrgentOwnerApplicantsScreen({required this.requestId, super.key});

  final String requestId;

  @override
  State<UrgentOwnerApplicantsScreen> createState() =>
      _UrgentOwnerApplicantsScreenState();
}

class _UrgentOwnerApplicantsScreenState
    extends State<UrgentOwnerApplicantsScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cubit = context.read<UrgentOwnerCubit>();
    await cubit.load();
    if (!mounted) return;
    if (cubit.state.requests.any((request) => request.id == widget.requestId)) {
      await cubit.loadResponses(widget.requestId);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<UrgentOwnerCubit, UrgentOwnerState>(
    listenWhen: (previous, current) =>
        previous.errorCode != current.errorCode &&
        current.errorCode != null &&
        current.requests.isNotEmpty,
    listener: (context, state) => AppSnackBar.error(
      context,
      urgentErrorMessage(context.l10n, state.errorCode),
    ),
    builder: (context, state) {
      final l10n = context.l10n;
      final request = state.requests
          .where((item) => item.id == widget.requestId)
          .firstOrNull;
      final loading =
          state.status == UrgentOwnerStatus.initial ||
          state.status == UrgentOwnerStatus.loading ||
          (request != null &&
              state.responsesRequestId != widget.requestId &&
              state.errorCode == null);

      return ScreenWrapper(
        scrollable: false,
        appBar: AppBar(title: Text(l10n.urgentOwnerApplicantsTitle)),
        child: loading
            ? const AppLoadingSkeleton(rows: 4)
            : request == null ||
                  (state.errorCode != null &&
                      state.responsesRequestId != widget.requestId)
            ? AppStateView(
                icon: Icons.error_outline,
                title: urgentErrorMessage(l10n, state.errorCode),
                body: l10n.urgentLoadError,
                actionLabel: l10n.retryButton,
                onAction: _load,
              )
            : RefreshIndicator(
                onRefresh: _load,
                child: state.responses.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          AppStateView(
                            icon: Icons.people_outline,
                            title: l10n.urgentResponsesEmptyTitle,
                            body: l10n.urgentOwnerApplicantsEmpty,
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: state.responses.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final response = state.responses[index];
                          return Card(
                            child: ListTile(
                              title: Text(response.fullName),
                              subtitle: Text(
                                l10n.urgentApplicantDetails(
                                  response.graduationYear,
                                  response.etaMinutes,
                                ),
                              ),
                              trailing: response.status == 'submitted'
                                  ? IconButton(
                                      tooltip: l10n.urgentChooseApplicant,
                                      onPressed:
                                          state.choosingResponseId == null
                                          ? () =>
                                                UrgentOwnerDialogs.confirmChooseAndShowContact(
                                                  context,
                                                  response.id,
                                                  response.fullName,
                                                )
                                          : null,
                                      icon: const Icon(Icons.person_add_alt_1),
                                    )
                                  : response.status == 'chosen'
                                  ? IconButton(
                                      tooltip: l10n.urgentContact,
                                      onPressed: () =>
                                          UrgentOwnerDialogs.showResponderContact(
                                            context,
                                            response.id,
                                          ),
                                      icon: const Icon(Icons.call_outlined),
                                    )
                                  : Text(
                                      urgentResponseStatusMessage(
                                        l10n,
                                        response.status,
                                      ),
                                    ),
                              onTap: response.status == 'submitted'
                                  ? () =>
                                        UrgentOwnerDialogs.confirmChooseAndShowContact(
                                          context,
                                          response.id,
                                          response.fullName,
                                        )
                                  : response.status == 'chosen'
                                  ? () =>
                                        UrgentOwnerDialogs.showResponderContact(
                                          context,
                                          response.id,
                                        )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
      );
    },
  );
}
