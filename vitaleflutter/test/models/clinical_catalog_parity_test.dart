import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/models/clinical_catalog.dart';
import 'package:vitaleflutter/models/patient_profile.dart';
import 'package:vitaleflutter/models/symptom_area.dart';
import 'package:vitaleflutter/models/triage_result.dart';
import 'package:vitaleflutter/services/clinical_guidance_service.dart';

void main() {
  const profile = PatientProfile(name: 'Maria Silva', email: 'maria@vitale.org');
  const service = ClinicalGuidanceService();

  test('all 11 Web body regions exist in SymptomArea and have seed symptoms', () {
    const expectedRegions = [
      'cabeca',
      'olhos_ouvidos',
      'garganta',
      'peito',
      'estomago',
      'abdomen_central',
      'baixo_ventre',
      'costas',
      'bracos',
      'pernas',
      'pes',
    ];

    expect(SymptomArea.all.map((area) => area.id), expectedRegions);

    for (final regionId in expectedRegions) {
      final symptoms = ClinicalCatalog.seed.symptoms
          .where((symptom) => symptom.regionId == regionId)
          .toList();
      expect(
        symptoms,
        isNotEmpty,
        reason: 'Região $regionId deve possuir sintomas no catálogo offline.',
      );
    }
  });

  test('abdominal regions resolve vital flag, specialties and recommendations', () {
    final severeAbdomen = ClinicalCatalog.seed.symptoms.firstWhere(
      (symptom) => symptom.id == 'sin_dor_abdominal_intensa',
    );
    final urinaryPain = ClinicalCatalog.seed.symptoms.firstWhere(
      (symptom) => symptom.id == 'sin_ardencia_urinar',
    );

    final result = TriageResult(
      profile: profile,
      selectedSymptoms: [severeAbdomen, urinaryPain],
      severity: SymptomSeverity.severe,
    );

    expect(result.isEmergency, isTrue);

    final specialties = service.specialtiesFor(result, ClinicalCatalog.seed);
    expect(
      specialties.map((item) => item.id),
      containsAll(['esp_gastro', 'esp_clinico_geral']),
    );

    final recommendations = service.recommendationsFor(
      result,
      ClinicalCatalog.seed,
    );
    expect(
      recommendations.map((item) => item.id),
      contains('rec_abdomen_intensa_grave'),
    );
  });

  test('TriageResult.fromFirestore supports seconds map and ISO dates for sorting', () {
    final first = TriageResult.fromFirestore(
      profile: profile,
      id: 'eval-old',
      data: {
        'usuario_id': 'u1',
        'data_hora': {'seconds': 1700000000},
        'sintomas_selecionados': [
          {'sintoma_id': 'sin_dor_cabeca', 'nome': 'Dor de cabeça'},
        ],
        'gravidade_geral': 'leve',
        'emergencia_acionada': false,
      },
    );
    final second = TriageResult.fromFirestore(
      profile: profile,
      id: 'eval-new',
      data: {
        'usuario_id': 'u1',
        'data_hora': '2026-12-10T10:00:00.000Z',
        'sintomas_selecionados': [
          {'sintoma_id': 'sin_aperto_peito', 'nome': 'Dor no peito'},
        ],
        'gravidade_geral': 'grave',
        'emergencia_acionada': true,
      },
    );

    final list = [first, second]
      ..sort(
        (left, right) => (right.recordedAt?.millisecondsSinceEpoch ?? 0)
            .compareTo(left.recordedAt?.millisecondsSinceEpoch ?? 0),
      );

    expect(list.first.id, 'eval-new');
    expect(list.last.id, 'eval-old');
  });
}
