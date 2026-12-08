import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/patient_profile.dart';
import '../models/triage_result.dart';

class AssessmentRepository {
  AssessmentRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  Future<String> save(TriageResult result) async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw StateError('É necessário entrar para salvar a avaliação.');
    }

    final document = await _firestore.collection('avaliacoes_sintomas').add({
      ...result.toFirestore(userId: uid),
      'data_hora': FieldValue.serverTimestamp(),
    });
    return document.id;
  }

  Future<List<TriageResult>> fetchRecent(
    PatientProfile profile, {
    int limit = 5,
  }) async {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw StateError('É necessário entrar para consultar o histórico.');
    }

    final snapshot = await _firestore
        .collection('avaliacoes_sintomas')
        .where('usuario_id', isEqualTo: uid)
        .get();
    final evaluations = snapshot.docs
        .map(
          (document) => TriageResult.fromFirestore(
            profile: profile,
            id: document.id,
            data: document.data(),
          ),
        )
        .toList();
    evaluations.sort(
      (left, right) => (right.recordedAt?.millisecondsSinceEpoch ?? 0)
          .compareTo(left.recordedAt?.millisecondsSinceEpoch ?? 0),
    );
    return evaluations.take(limit).toList(growable: false);
  }
}
