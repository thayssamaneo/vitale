import 'package:cloud_firestore/cloud_firestore.dart';

import 'clinical_catalog.dart';
import 'patient_profile.dart';

enum SymptomSeverity {
  mild('leve', 'Leve'),
  moderate('moderada', 'Moderada'),
  severe('grave', 'Grave');

  const SymptomSeverity(this.value, this.label);

  final String value;
  final String label;

  static SymptomSeverity? fromValue(String? value) {
    for (final severity in values) {
      if (severity.value == value) {
        return severity;
      }
    }
    return null;
  }
}

class TriageResult {
  const TriageResult({
    required this.profile,
    required this.selectedSymptoms,
    required this.severity,
    this.observations = '',
    this.id,
    this.recordedAt,
    this.emergencyTriggered = false,
  });

  final PatientProfile profile;
  final List<ClinicalSymptom> selectedSymptoms;
  final SymptomSeverity severity;
  final String observations;
  final String? id;
  final DateTime? recordedAt;
  final bool emergencyTriggered;

  bool get isEmergency =>
      emergencyTriggered ||
      severity == SymptomSeverity.severe ||
      selectedSymptoms.any((symptom) => symptom.isVital);

  Map<String, dynamic> toFirestore({required String userId}) => {
    'usuario_id': userId,
    'sintomas_selecionados': selectedSymptoms
        .map(
          (symptom) => {
            'sintoma_id': symptom.id,
            'nome': symptom.name,
            'area_vital': symptom.isVital,
            if (symptom.regionId != null) 'regiao_corporal': symptom.regionId,
            if (symptom.specialtyId != null)
              'especialidade_id': symptom.specialtyId,
          },
        )
        .toList(growable: false),
    'gravidade_geral': severity.value,
    'emergencia_acionada': isEmergency,
    'observacoes': observations.trim(),
  };

  TriageResult copyWith({
    PatientProfile? profile,
    List<ClinicalSymptom>? selectedSymptoms,
    SymptomSeverity? severity,
    String? observations,
    String? id,
    DateTime? recordedAt,
    bool? emergencyTriggered,
  }) => TriageResult(
    profile: profile ?? this.profile,
    selectedSymptoms: selectedSymptoms ?? this.selectedSymptoms,
    severity: severity ?? this.severity,
    observations: observations ?? this.observations,
    id: id ?? this.id,
    recordedAt: recordedAt ?? this.recordedAt,
    emergencyTriggered: emergencyTriggered ?? this.emergencyTriggered,
  );

  factory TriageResult.fromFirestore({
    required PatientProfile profile,
    required String id,
    required Map<String, dynamic> data,
  }) {
    final severityValue = data['gravidade_geral'];
    final severity = SymptomSeverity.fromValue(
      severityValue is String ? severityValue : null,
    );
    if (severity == null) {
      throw const FormatException('Gravidade inválida na avaliação.');
    }

    final symptomsValue = data['sintomas_selecionados'];
    if (symptomsValue is! List) {
      throw const FormatException('Lista de sintomas inválida na avaliação.');
    }
    final symptoms = <ClinicalSymptom>[];
    for (final item in symptomsValue) {
      if (item is! Map) {
        throw const FormatException('Sintoma inválido na avaliação.');
      }
      final symptomData = Map<String, dynamic>.from(item);
      final symptomId = symptomData['sintoma_id'];
      final name = symptomData['nome'];
      if (symptomId is! String || name is! String) {
        throw const FormatException('Sintoma inválido na avaliação.');
      }
      final specialtyId = symptomData['especialidade_id'];
      final regionId = symptomData['regiao_corporal'];
      symptoms.add(
        ClinicalSymptom(
          id: symptomId,
          specialtyId: specialtyId is String ? specialtyId : null,
          name: name,
          description: '',
          regionId: regionId is String ? regionId : null,
          isVital: symptomData['area_vital'] == true,
        ),
      );
    }

    final observations = data['observacoes'];
    final emergency = data['emergencia_acionada'];
    return TriageResult(
      profile: profile,
      selectedSymptoms: List.unmodifiable(symptoms),
      severity: severity,
      observations: observations is String ? observations : '',
      id: id,
      recordedAt: _readDate(data['data_hora']),
      emergencyTriggered: emergency == true,
    );
  }

  static DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is Map) {
      final seconds = value['seconds'];
      if (seconds is int) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    }
    return null;
  }
}
