import '../models/clinical_catalog.dart';
import '../models/triage_result.dart';

class ClinicalGuidanceService {
  const ClinicalGuidanceService();

  List<MedicalSpecialty> specialtiesFor(
    TriageResult result,
    ClinicalCatalog catalog,
  ) {
    final specialtyIds = result.selectedSymptoms
        .map((symptom) => symptom.specialtyId)
        .whereType<String>()
        .toSet();
    final matches = catalog.specialties
        .where((specialty) => specialtyIds.contains(specialty.id))
        .toList(growable: false);
    return matches.isEmpty ? catalog.specialties.take(1).toList() : matches;
  }

  List<ClinicalRecommendation> recommendationsFor(
    TriageResult result,
    ClinicalCatalog catalog,
  ) {
    final symptomIds = result.selectedSymptoms
        .map((symptom) => symptom.id)
        .toSet();
    final matchingSymptoms = catalog.recommendations
        .where((item) => symptomIds.contains(item.symptomId))
        .toList(growable: false);
    final exact = matchingSymptoms
        .where((item) => item.severity == result.severity.value)
        .toList(growable: false);

    if (exact.isNotEmpty) {
      return exact;
    }
    if (matchingSymptoms.isNotEmpty) {
      return matchingSymptoms;
    }

    final fallback = catalog.recommendations.where(
      (item) => item.id == 'rec_geral_postura',
    );
    return fallback.toList(growable: false);
  }
}
