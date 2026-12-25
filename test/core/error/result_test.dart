import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/core/error/app_exception.dart';
import 'package:doctor_in_hou/core/error/result.dart';

void main() {
  group('Result', () {
    test('Success exposes data and maps cleanly', () {
      const Result<int> result = Success<int>(21);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, 21);
      expect(result.errorOrNull, isNull);

      final doubled = result.map((value) => value * 2);
      expect(doubled.dataOrNull, 42);
    });

    test('Failure exposes AppException and preserves error on map', () {
      const exception = NetworkException(message: 'Offline');
      const Result<int> result = Failure<int>(exception);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.errorOrNull, exception);

      final mapped = result.map((value) => value.toString());
      expect(mapped.isFailure, isTrue);
      expect(mapped.errorOrNull, exception);
    });
  });
}
