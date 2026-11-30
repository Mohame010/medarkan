import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/jobs/data/models/saved_job_model.dart';

import '../job_fixtures.dart';

void main() {
  test('saved job map round trip keeps the offline snapshot fields', () {
    final job = seekerJobFixture();

    final restored = SavedJobModel.fromMap(SavedJobModel.toMap(job));

    expect(restored, job.withDistance(null));
    expect(SavedJobModel.toMap(job), contains('saved_at'));
  });
}
