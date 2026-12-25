import 'package:flutter_test/flutter_test.dart';

import 'package:doctor_in_hou/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns error when empty', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('   '), isNotNull);
    });

    test('returns error when format is invalid', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@domain'), isNotNull);
    });

    test('returns null when valid', () {
      expect(Validators.email('doctor@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('returns error when empty or too short', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
    });

    test('returns null when length meets minimum', () {
      expect(Validators.password('123456'), isNull);
    });
  });
}
