import 'package:equatable/equatable.dart';

class JobQuestion extends Equatable {
  const JobQuestion({required this.id, required this.text});

  final String id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}

class JobQuestionAnswer extends Equatable {
  const JobQuestionAnswer({
    required this.questionId,
    required this.question,
    required this.answer,
  });

  final String questionId;
  final String question;
  final String answer;

  @override
  List<Object?> get props => [questionId, question, answer];
}
