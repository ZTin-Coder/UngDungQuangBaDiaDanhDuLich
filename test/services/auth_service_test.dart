import 'package:flutter_test/flutter_test.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/user_model.dart';
import 'package:viet_du_ky/services/auth_service.dart';

void main() {
  group('authentication input validation', () {
    test('accepts a basic email and rejects malformed addresses', () {
      expect(AuthService.isValidEmail('name@example.com'), isTrue);
      expect(AuthService.isValidEmail('name@@example.com'), isFalse);
      expect(AuthService.isValidEmail('name@example'), isFalse);
    });

    test('normalizes Vietnamese phone formats before validating', () {
      const formattedPhone = '+84 (98) 812-3410';
      final normalizedPhone = DatabaseHelper.normalizePhone(formattedPhone);

      expect(normalizedPhone, '0988123410');
      expect(AuthService.isValidPhone(formattedPhone), isTrue);
      expect(AuthService.isValidPhone('12345'), isFalse);
    });

    test('verifies registered and sample account passwords', () {
      final registeredUser = UserModel(
        email: 'user@example.com',
        passwordHash: DatabaseHelper.hashPassword('securePass123'),
        fullName: 'Test User',
        createdAt: '',
        updatedAt: '',
      );
      const sampleUser = UserModel(
        email: 'tin@gmail.com',
        passwordHash: 'hash_123',
        fullName: 'Sample User',
        createdAt: '',
        updatedAt: '',
      );

      expect(
        AuthService.instance.verifyPassword(registeredUser, 'securePass123'),
        isTrue,
      );
      expect(
        AuthService.instance.verifyPassword(sampleUser, '12345678'),
        isTrue,
      );
      expect(
        AuthService.instance.verifyPassword(sampleUser, 'incorrect'),
        isFalse,
      );
    });
  });
}
