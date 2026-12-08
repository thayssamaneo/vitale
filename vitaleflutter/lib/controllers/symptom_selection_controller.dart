import 'package:flutter/foundation.dart';

import '../models/clinical_catalog.dart';
import '../models/symptom_area.dart';
import '../models/triage_result.dart';

class SymptomSelectionController extends ChangeNotifier {
  final Set<SymptomArea> _selectedAreas = {};
  final Map<String, ClinicalSymptom> _selectedSymptoms = {};
  SymptomSeverity? _severity;
  String _observations = '';

  List<SymptomArea> get selectedAreas => List.unmodifiable(_selectedAreas);
  List<ClinicalSymptom> get selectedSymptoms =>
      List.unmodifiable(_selectedSymptoms.values);
  SymptomSeverity? get severity => _severity;
  String get observations => _observations;

  bool isAreaSelected(SymptomArea area) => _selectedAreas.contains(area);
  bool isSymptomSelected(ClinicalSymptom symptom) =>
      _selectedSymptoms.containsKey(symptom.id);

  bool get hasVitalSymptom =>
      _selectedSymptoms.values.any((symptom) => symptom.isVital);

  void toggleArea(SymptomArea area) {
    if (!_selectedAreas.add(area)) {
      _selectedAreas.remove(area);
      _selectedSymptoms.removeWhere(
        (_, symptom) => symptom.regionId == area.id,
      );
    }
    notifyListeners();
  }

  void toggleSymptom(ClinicalSymptom symptom) {
    if (_selectedSymptoms.containsKey(symptom.id)) {
      _selectedSymptoms.remove(symptom.id);
    } else {
      final area = SymptomArea.byId(symptom.regionId ?? '');
      if (area != null) {
        _selectedAreas.add(area);
      }
      _selectedSymptoms[symptom.id] = symptom;
    }
    notifyListeners();
  }

  void setSeverity(SymptomSeverity severity) {
    _severity = severity;
    notifyListeners();
  }

  void setObservations(String observations) {
    _observations = observations;
  }

  void clear() {
    _selectedAreas.clear();
    _selectedSymptoms.clear();
    _severity = null;
    _observations = '';
    notifyListeners();
  }
}
