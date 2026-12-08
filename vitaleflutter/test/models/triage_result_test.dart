import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/models/clinical_catalog.dart';
import 'package:vitaleflutter/models/patient_profile.dart';
import 'package:vitaleflutter/models/triage_result.dart';

void main() {
  const profile = PatientProfile(name: 'Rian', email: 'rian@example.com');

  test('serializes selected symptoms in the shared Web format', () {
    const result = TriageResult(
      profile: profile,
      selectedSymptoms: [
        ClinicalSymptom(
          id: 'sin_dor_cabeca',
          specialtyId: 'esp_clinico_geral',
          name: 'Dor de cabeça ou peso na testa',
          description: 'Sensação de aperto.',
          regionId: 'cabeca',
          isVital: false,
        ),
      ],
      severity: SymptomSeverity.moderate,
      observations: 'Há duas horas.',
    );

    expect(result.toFirestore(userId: 'uid-1'), {
      'usuario_id': 'uid-1',
      'sintomas_selecionados': [
        {
          'sintoma_id': 'sin_dor_cabeca',
          'nome': 'Dor de cabeça ou peso na testa',
          'area_vital': false,
          'regiao_corporal': 'cabeca',
          'especialidade_id': 'esp_clinico_geral',
        },
      ],
      'gravidade_geral': 'moderada',
      'emergencia_acionada': false,
      'observacoes': 'Há duas horas.',
    });
  });

  test('marks severe or vital symptoms as requiring emergency guidance', () {
    const vitalSymptom = ClinicalSymptom(
      id: 'sin_aperto_peito',
      specialtyId: 'esp_cardiologia',
      name: 'Dor ou aperto no peito',
      description: '',
      regionId: 'peito',
      isVital: true,
    );
    const vitalResult = TriageResult(
      profile: profile,
      selectedSymptoms: [vitalSymptom],
      severity: SymptomSeverity.mild,
    );
    const severeResult = TriageResult(
      profile: profile,
      selectedSymptoms: [],
      severity: SymptomSeverity.severe,
    );

    expect(
      vitalResult.toFirestore(userId: 'uid-1')['emergencia_acionada'],
      true,
    );
    expect(severeResult.isEmergency, isTrue);
  });

  test('reads a shared Web assessment for profile history', () {
    final result = TriageResult.fromFirestore(
      profile: profile,
      id: 'eval-1',
      data: {
        'usuario_id': 'uid-1',
        'data_hora': DateTime.utc(2025, 5, 1),
        'sintomas_selecionados': [
          {
            'sintoma_id': 'sin_tontura_forte',
            'nome': 'Tontura forte ou perda de equilíbrio',
            'area_vital': true,
            'regiao_corporal': 'cabeca',
            'especialidade_id': 'esp_neurologia',
          },
        ],
        'gravidade_geral': 'grave',
        'emergencia_acionada': true,
        'observacoes': 'Começou agora.',
      },
    );

    expect(result.id, 'eval-1');
    expect(result.severity, SymptomSeverity.severe);
    expect(result.isEmergency, isTrue);
    expect(result.selectedSymptoms.single.regionId, 'cabeca');
    expect(result.observations, 'Começou agora.');
  });
}
