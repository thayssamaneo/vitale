import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clinical_catalog.dart';

class MedicalCatalogFetchResult {
  const MedicalCatalogFetchResult({
    required this.catalog,
    this.fallbackMessage,
  });

  final ClinicalCatalog catalog;
  final String? fallbackMessage;
}

class MedicalCatalogRepository {
  MedicalCatalogRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<MedicalCatalogFetchResult> fetch() async {
    try {
      final snapshots = await Future.wait([
        _firestore.collection('especialidades').get(),
        _firestore.collection('sintomas').get(),
        _firestore.collection('recomendacoes').get(),
      ]);
      final specialtySnapshot = snapshots[0];
      final symptomSnapshot = snapshots[1];
      final recommendationSnapshot = snapshots[2];

      if (specialtySnapshot.docs.isEmpty || symptomSnapshot.docs.isEmpty) {
        return const MedicalCatalogFetchResult(
          catalog: ClinicalCatalog.seed,
          fallbackMessage: 'O catálogo online está indisponível; usando as orientações salvas no app.',
        );
      }

      final specialties = specialtySnapshot.docs
          .map(
            (document) =>
                MedicalSpecialty.fromFirestore(document.id, document.data()),
          )
          .toList(growable: false);
      final symptoms = symptomSnapshot.docs
          .map(
            (document) =>
                ClinicalSymptom.fromFirestore(document.id, document.data()),
          )
          .toList(growable: false);
      final recommendations = recommendationSnapshot.docs.isEmpty
          ? ClinicalCatalog.seed.recommendations
          : recommendationSnapshot.docs
                .map(
                  (document) => ClinicalRecommendation.fromFirestore(
                    document.id,
                    document.data(),
                  ),
                )
                .toList(growable: false);

      return MedicalCatalogFetchResult(
        catalog: ClinicalCatalog(
          specialties: specialties,
          symptoms: symptoms,
          recommendations: recommendations,
        ),
      );
    } on FirebaseException catch (error) {
      return MedicalCatalogFetchResult(
        catalog: ClinicalCatalog.seed,
        fallbackMessage:
            'Não foi possível carregar o catálogo online (${error.code}); usando o catálogo salvo no app.',
      );
    } on FormatException catch (error) {
      return MedicalCatalogFetchResult(
        catalog: ClinicalCatalog.seed,
        fallbackMessage:
            'O catálogo online contém dados inválidos (${error.message}); usando o catálogo salvo no app.',
      );
    }
  }
}
