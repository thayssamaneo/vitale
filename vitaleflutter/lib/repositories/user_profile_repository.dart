import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/patient_profile.dart';

class UserProfileRepository {
  UserProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> save(
    String uid,
    PatientProfile profile, {
    required String email,
  }) async {
    final document = _firestore.collection('users').doc(uid);
    final existing = await document.get();
    final profileData = profile.toFirestore(email: email);

    if (existing.exists) {
      await document.set({
        ...profileData,
        'ultima_atualizacao': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    }

    await document.set({
      ...profileData,
      'data_cadastro': FieldValue.serverTimestamp(),
      'ultima_atualizacao': FieldValue.serverTimestamp(),
    });
  }

  Future<PatientProfile?> getByUid(
    String uid, {
    String fallbackEmail = '',
  }) async {
    final snapshot = await _firestore.collection('users').doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }
    return PatientProfile.fromFirestore(data, fallbackEmail: fallbackEmail);
  }

  Future<void> updatePersonalDetails(
    String uid, {
    required String name,
    required int? age,
    required String cep,
  }) async {
    await _firestore.collection('users').doc(uid).update({
      'nome': name.trim(),
      'idade': age ?? FieldValue.delete(),
      'cep': cep.trim(),
      'ultima_atualizacao': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveEmergencyContacts(
    String uid,
    List<EmergencyContact> contacts,
  ) async {
    var primaryAssigned = false;
    final normalizedContacts = contacts.map((contact) {
      final isPrimary = !primaryAssigned && contact.isPrimary;
      if (isPrimary) {
        primaryAssigned = true;
      }
      return contact.copyWith(isPrimary: isPrimary);
    }).toList();

    if (normalizedContacts.isNotEmpty && !primaryAssigned) {
      normalizedContacts[0] = normalizedContacts[0].copyWith(isPrimary: true);
    }

    await _firestore.collection('users').doc(uid).update({
      'contatos_emergencia': normalizedContacts
          .map((contact) => contact.toFirestore())
          .toList(growable: false),
      'ultima_atualizacao': FieldValue.serverTimestamp(),
    });
  }
}
