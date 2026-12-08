import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/models/patient_profile.dart';

void main() {
  const profile = PatientProfile(
    name: 'Rian',
    emergencyContactName: 'Ana',
    emergencyPhone: '(11) 98765-4321',
    relationship: 'Filha(o)',
  );

  test('serializes the emergency contact inside the user profile', () {
    expect(profile.toFirestore(email: 'rian@example.com'), {
      'nome': 'Rian',
      'email': 'rian@example.com',
      'contatos_emergencia': [
        {
          'id': 'contato_principal_flutter',
          'nome': 'Ana',
          'telefone': '(11) 98765-4321',
          'parentesco': 'Filha(o)',
          'principal': true,
        },
      ],
    });
  });

  test('reads the shared Web profile format', () {
    expect(
      PatientProfile.fromFirestore({
        'nome': 'Rian',
        'email': 'rian@example.com',
        'contatos_emergencia': [
          {
            'id': 'contato_1',
            'nome': 'Ana',
            'telefone': '(11) 98765-4321',
            'parentesco': 'Filha(o)',
            'principal': true,
          },
        ],
      }).toFirestore(email: 'rian@example.com'),
      profile.toFirestore(email: 'rian@example.com'),
    );
  });

  test('continues reading profiles saved in the previous mobile format', () {
    expect(
      PatientProfile.fromFirestore({
        'name': 'Rian',
        'emergencyContact': {
          'name': 'Ana',
          'phone': '(11) 98765-4321',
          'relationship': 'Filha(o)',
        },
      }).toFirestore(email: 'rian@example.com'),
      profile.toFirestore(email: 'rian@example.com'),
    );
  });

  test('rejects a malformed Firestore profile', () {
    expect(
      () => PatientProfile.fromFirestore({'name': 'Rian'}),
      throwsFormatException,
    );
  });
}
