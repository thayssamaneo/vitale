import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/models/clinical_catalog.dart';
import 'package:vitaleflutter/models/patient_profile.dart';
import 'package:vitaleflutter/models/triage_result.dart';
import 'package:vitaleflutter/services/clinical_guidance_service.dart';

void main() {
  const service = ClinicalGuidanceService();
  const profile = PatientProfile(name: 'Rian');

  test('selects recommendations matching the reported severity', () {
    final headache = ClinicalCatalog.seed.symptoms.firstWhere(
      (symptom) => symptom.id == 'sin_dor_cabeca',
    );
    final result = TriageResult(
      profile: profile,
      selectedSymptoms: [headache],
      severity: SymptomSeverity.moderate,
    );

    final recommendations = service.recommendationsFor(
      result,
      ClinicalCatalog.seed,
    );

    expect(recommendations.map((item) => item.id), ['rec_cabeca_mod']);
  });

  test('resolves unique specialties from selected symptoms', () {
    final selected = [
      ClinicalCatalog.seed.symptoms.firstWhere(
        (symptom) => symptom.id == 'sin_tosse_peito',
      ),
      ClinicalCatalog.seed.symptoms.firstWhere(
        (symptom) => symptom.id == 'sin_falta_ar',
      ),
    ];
    final result = TriageResult(
      profile: profile,
      selectedSymptoms: selected,
      severity: SymptomSeverity.moderate,
    );

    final specialties = service.specialtiesFor(result, ClinicalCatalog.seed);

    expect(specialties.map((item) => item.id), ['esp_pneumologia']);
  });
}
