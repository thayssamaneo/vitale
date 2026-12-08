import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/models/patient_profile.dart';

void main() {
  const profile = PatientProfile(
    name: 'Rian',
    email: 'rian@example.com',
    age: 35,
    cep: '12345678',
    emergencyContacts: [
      EmergencyContact(
        id: 'contato_1',
        name: 'Ana',
        phone: '(11) 98765-4321',
        relationship: 'Filho(a)',
        isPrimary: true,
      ),
    ],
  );

  test(
    'serializes profile and emergency contacts in the shared Web format',
    () {
      expect(profile.toFirestore(), {
        'nome': 'Rian',
        'email': 'rian@example.com',
        'idade': 35,
        'cep': '12345678',
        'contatos_emergencia': [
          {
            'id': 'contato_1',
            'nome': 'Ana',
            'telefone': '(11) 98765-4321',
            'parentesco': 'Filho(a)',
            'principal': true,
          },
        ],
      });
    },
  );

  test(
    'reads and preserves multiple Web contacts and optional profile fields',
    () {
      final parsed = PatientProfile.fromFirestore({
        'nome': 'Rian',
        'email': 'rian@example.com',
        'idade': 35,
        'cpf': '52998224725',
        'cep': '12345678',
        'contatos_emergencia': [
          {
            'id': 'contato_1',
            'nome': 'Ana',
            'telefone': '(11) 98765-4321',
            'parentesco': 'Filho(a)',
            'principal': false,
          },
          {
            'id': 'contato_2',
            'nome': 'Bia',
            'telefone': '(11) 3333-4444',
            'parentesco': 'Cuidador(a)',
            'principal': true,
          },
        ],
      });

      expect(parsed.emergencyContacts, hasLength(2));
      expect(parsed.primaryEmergencyContact?.name, 'Bia');
      expect(parsed.age, 35);
      expect(parsed.cpf, '52998224725');
      expect(parsed.cep, '12345678');
    },
  );

  test('continues reading profiles saved in the previous mobile format', () {
    final parsed = PatientProfile.fromFirestore({
      'name': 'Rian',
      'emergencyContact': {
        'name': 'Ana',
        'phone': '(11) 98765-4321',
        'relationship': 'Filho(a)',
      },
    }, fallbackEmail: 'rian@example.com');

    expect(parsed.name, 'Rian');
    expect(parsed.email, 'rian@example.com');
    expect(parsed.primaryEmergencyContact?.name, 'Ana');
  });

  test('allows a Web profile without contacts', () {
    final parsed = PatientProfile.fromFirestore({
      'nome': 'Rian',
      'email': 'rian@example.com',
      'contatos_emergencia': [],
    });

    expect(parsed.emergencyContacts, isEmpty);
    expect(parsed.primaryEmergencyContact, isNull);
  });

  test('rejects a malformed Firestore profile', () {
    expect(
      () => PatientProfile.fromFirestore({'nome': 42}),
      throwsFormatException,
    );
  });
}
