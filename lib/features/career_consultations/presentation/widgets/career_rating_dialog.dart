import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medarkan/core/l10n/l10n.dart';
import 'package:medarkan/core/widgets/app_text_field.dart';
import 'package:medarkan/features/career_consultations/domain/entities/career_text.dart';
import 'package:medarkan/features/career_consultations/presentation/cubit/career_consultations_cubit.dart';

class CareerRatingDialog extends StatefulWidget {
  const CareerRatingDialog({required this.id, super.key});
  final String id;
  @override
  State<CareerRatingDialog> createState() => _CareerRatingDialogState();
}

class _CareerRatingDialogState extends State<CareerRatingDialog> {
  final _review = TextEditingController();
  int _stars = 0;
  bool _invalid = false;
  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_stars == 0 ||
        (_review.text.trim().isNotEmpty &&
            !CareerText.valid(_review.text, min: 1, max: 500))) {
      setState(() => _invalid = true);
      return;
    }
    final saved = await context.read<CareerConsultationsCubit>().rate(
      widget.id,
      _stars,
      _review.text,
    );
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.careerRate),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            children: [
              for (var value = 1; value <= 5; value++)
                IconButton(
                  onPressed: () => setState(() => _stars = value),
                  icon: Icon(value <= _stars ? Icons.star : Icons.star_border),
                  tooltip: context.l10n.careerRated(value),
                ),
            ],
          ),
          AppTextField(
            controller: _review,
            label: context.l10n.careerReviewOptional,
            maxLength: 500,
            minLines: 3,
            maxLines: 5,
            errorText: _invalid ? context.l10n.careerInvalidReview : null,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.jobCancelAction),
      ),
      FilledButton(onPressed: _save, child: Text(context.l10n.careerSend)),
    ],
  );
}
