import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/legal_consultations/domain/entities/legal_consultant_entities.dart';
import 'package:medarkan/features/legal_consultations/presentation/utils/legal_consultation_memory_holder.dart';

void main() {
  test(
    'keeps attachments in memory, copies bytes, and zeroes them on clear',
    () {
      final holder = LegalConsultationMemoryHolder();
      final source = Uint8List.fromList([1, 2, 3]);

      holder.putAttachment(1, source);
      source[0] = 9;
      final retained = holder.attachment(1)!;

      expect(retained, [1, 2, 3]);
      holder.clear();
      expect(retained, [0, 0, 0]);
      expect(holder.attachmentPages, isEmpty);
    },
  );

  test('clears case description, match phone, and locked bar profile', () {
    final holder = LegalConsultationMemoryHolder();
    holder.putDescription('request', 'private case');
    holder.putMatch(
      const LegalMatch(
        requestId: 'request',
        category: 'other',
        urgency: 'normal',
        title: 'title',
        description: 'private case',
        governorateId: 1,
        attachmentCount: 0,
        status: 'matched',
        pharmacyName: 'Pharmacy',
        counterpartPhone: '+201000000000',
      ),
    );
    holder.putProfile(
      const ConsultantOwnProfile(
        fullName: 'Consultant',
        barNumber: '1234',
        barBranchId: 1,
        barGrade: 'appeal_courts',
        firstRegistrationYear: 2010,
        bio: '',
        hourlyRatePiasters: 10000,
        ratingAverage: 0,
        ratingCount: 0,
        specialties: ['other'],
      ),
    );

    holder.clear();

    expect(holder.description('request'), isNull);
    expect(holder.match, isNull);
    expect(holder.profile, isNull);
  });
}
