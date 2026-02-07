import 'package:commute_iq/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    group('email', () {
      test('should return null for valid email', () {
        expect(Validators.email('test@example.com'), isNull);
        expect(Validators.email('user.name@domain.co.in'), isNull);
        expect(Validators.email('user+tag@example.org'), isNull);
      });

      test('should return error for invalid email', () {
        expect(Validators.email(''), isNotNull);
        expect(Validators.email('invalid'), isNotNull);
        expect(Validators.email('missing@domain'), isNotNull);
        expect(Validators.email('@domain.com'), isNotNull);
      });
    });

    group('phone', () {
      test('should return null for valid phone', () {
        expect(Validators.phone('+919876543210'), isNull);
        expect(Validators.phone('9876543210'), isNull);
        expect(Validators.phone('+1-555-555-5555'), isNull);
      });

      test('should return error for invalid phone', () {
        expect(Validators.phone(''), isNotNull);
        expect(Validators.phone('123'), isNotNull);
        expect(Validators.phone('abcdefghij'), isNotNull);
      });
    });

    group('name', () {
      test('should return null for valid name', () {
        expect(Validators.name('John'), isNull);
        expect(Validators.name('John Doe'), isNull);
      });

      test('should return error for name too short', () {
        expect(Validators.name('J'), isNotNull);
      });

      test('should return error for name too long', () {
        final longName = 'A' * 51;
        expect(Validators.name(longName), isNotNull);
      });

      test('should return error for empty name', () {
        expect(Validators.name(''), isNotNull);
        expect(Validators.name(null), isNotNull);
      });
    });

    group('distance', () {
      test('should return null for valid distance', () {
        expect(Validators.distance('10'), isNull);
        expect(Validators.distance('10.5'), isNull);
        expect(Validators.distance('0.1'), isNull);
      });

      test('should return error for invalid distance', () {
        expect(Validators.distance(''), isNotNull);
        expect(Validators.distance('0'), isNotNull);
        expect(Validators.distance('-5'), isNotNull);
        expect(Validators.distance('abc'), isNotNull);
      });
    });

    group('positiveNumber', () {
      test('should return null for positive numbers', () {
        expect(Validators.positiveNumber('1'), isNull);
        expect(Validators.positiveNumber('100.5'), isNull);
        expect(Validators.positiveNumber('0.01'), isNull);
      });

      test('should return error for non-positive numbers', () {
        expect(Validators.positiveNumber('0'), isNotNull);
        expect(Validators.positiveNumber('-1'), isNotNull);
        expect(Validators.positiveNumber(''), isNotNull);
        expect(Validators.positiveNumber('text'), isNotNull);
      });
    });

    group('required', () {
      test('should return null for non-empty value', () {
        expect(Validators.required('value'), isNull);
        expect(Validators.required(' text '), isNull);
      });

      test('should return error for empty or null value', () {
        expect(Validators.required(''), isNotNull);
        expect(Validators.required('   '), isNotNull);
        expect(Validators.required(null), isNotNull);
      });
    });
  });
}
