import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/controllers/registration_controller.dart';

void main() {
  final controller = RegistrationController();

  test('accepts a valid email and rejects malformed email', () {
    expect(controller.validateEmail('rian@example.com'), isNull);
    expect(controller.validateEmail('not-an-email'), isNotNull);
  });

  test('requires a password of at least eight characters', () {
    expect(controller.validatePassword('short'), isNotNull);
    expect(controller.validatePassword('long-enough'), isNull);
  });

  test('validates optional age, CPF and CEP using the Web profile rules', () {
    expect(controller.validateAge(''), isNull);
    expect(controller.validateAge('35'), isNull);
    expect(controller.validateAge('0'), isNotNull);
    expect(controller.validateCpf(''), isNull);
    expect(controller.validateCpf('52998224725'), isNull);
    expect(controller.validateCpf('11111111111'), isNotNull);
    expect(controller.validateCep('12345678'), isNull);
    expect(controller.validateCep('1234'), isNotNull);
  });

  test('creates a shared profile with a primary emergency contact', () {
    final profile = controller.createProfile(
      name: 'Rian Eduardo',
      email: 'rian@example.com',
      age: '35',
      cpf: '52998224725',
      cep: '12345678',
      emergencyContactName: 'Ana',
      emergencyPhone: '(11) 98765-4321',
      relationship: 'Filho(a)',
    );

    expect(profile.email, 'rian@example.com');
    expect(profile.age, 35);
    expect(profile.primaryEmergencyContact?.name, 'Ana');
    expect(profile.primaryEmergencyContact?.isPrimary, isTrue);
  });
}
