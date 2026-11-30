import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/applications/data/models/application_models.dart';

void main() {
  test('owner application parses the private question answer snapshot', () {
    final application = ApplicationModels.owner({
      'application_id': '00000000-0000-4000-8000-000000000001',
      'status': 'submitted',
      'created_at': '2026-11-11T10:00:00.000000Z',
      'status_changed_at': '2026-11-11T10:00:00.000000Z',
      'applicant_full_name': 'Test Applicant',
      'applicant_kind': 'pharmacist',
      'governorate_name_ar': 'القاهرة',
      'governorate_name_en': 'Cairo',
      'contact_phone': '+201000000000',
      'answers': [
        {
          'question_id': 'work_under_pressure',
          'question': 'Can you work under pressure?',
          'answer': 'Yes',
        },
      ],
    });

    expect(application.answers, hasLength(1));
    expect(application.answers.single.questionId, 'work_under_pressure');
    expect(application.answers.single.answer, 'Yes');
  });
}
