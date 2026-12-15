import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/features/applications/domain/entities/google_drive_cv_link.dart';

void main() {
  test('accepts an optional Google Drive file link', () {
    expect(GoogleDriveCvLink.isValid(null), isTrue);
    expect(GoogleDriveCvLink.isValid(''), isTrue);
    expect(GoogleDriveCvLink.isValid(
      'https://drive.google.com/file/d/Abc123456789/view?usp=sharing',
    ), isTrue);
  });

  test('rejects non Drive hosts and injected URLs', () {
    expect(GoogleDriveCvLink.isValid(
      'https://drive.google.com.evil.test/file/d/Abc123456789/view',
    ), isFalse);
    expect(GoogleDriveCvLink.isValid(
      'javascript:alert(1)',
    ), isFalse);
    expect(GoogleDriveCvLink.isValid(
      'https://drive.google.com/file/d/Abc123456789/view#https://evil.test',
    ), isFalse);
  });
}
