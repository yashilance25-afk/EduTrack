import 'package:edutrack/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('required rejects empty/whitespace', () {
      expect(Validators.required('  ', 'Title'), 'Title is required');
      expect(Validators.required('ok'), isNull);
    });
    test('email format', () {
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });
    test('password length and confirmation', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
      expect(Validators.confirmPassword('a', 'b'), isNotNull);
    });
    test('end time must be after start', () {
      expect(Validators.endAfterStart('10:00', '09:00'), isNotNull);
      expect(Validators.endAfterStart('09:00', '10:00'), isNull);
    });
  });
}
