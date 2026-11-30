import 'package:flutter_test/flutter_test.dart';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';

void main() {
  group('ApiResult and Failure', () {
    test('ApiResult.success exposes data correctly', () {
      const result = ApiResult<String>.success('test_data');

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, equals('test_data'));
      expect(result.failureOrNull, isNull);

      final mapped = result.when(
        success: (data) => 'success_$data',
        failure: (f) => 'failure',
      );
      expect(mapped, equals('success_test_data'));
    });

    test('ApiResult.failure exposes failure correctly', () {
      const failure = ServerFailure(message: 'Server error', statusCode: 500);
      const result = ApiResult<String>.failure(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, equals(failure));

      final mapped = result.when(
        success: (data) => 'success',
        failure: (f) => 'failure_${f.message}',
      );
      expect(mapped, equals('failure_Server error'));
    });

    test('Failures value equality works via props', () {
      const f1 = NetworkFailure(message: 'offline', code: 'NET_01');
      const f2 = NetworkFailure(message: 'offline', code: 'NET_01');
      const f3 = ValidationFailure(message: 'invalid input');

      expect(f1, equals(f2));
      expect(f1, isNot(equals(f3)));
    });
  });
}
