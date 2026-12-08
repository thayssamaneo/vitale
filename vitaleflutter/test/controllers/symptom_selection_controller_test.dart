import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/controllers/symptom_selection_controller.dart';
import 'package:vitaleflutter/models/clinical_catalog.dart';
import 'package:vitaleflutter/models/symptom_area.dart';
import 'package:vitaleflutter/models/triage_result.dart';

void main() {
  group('SymptomSelectionController', () {
    final chest = SymptomArea.all.firstWhere((area) => area.id == 'peito');
    const chestPain = ClinicalSymptom(
      id: 'sin_aperto_peito',
      specialtyId: 'esp_cardiologia',
      name: 'Dor ou aperto no peito',
      description: '',
      regionId: 'peito',
      isVital: true,
    );

    test('selecting a symptom selects its region and marks vital symptoms', () {
      final controller = SymptomSelectionController();

      controller.toggleSymptom(chestPain);

      expect(controller.selectedAreas, contains(chest));
      expect(controller.selectedSymptoms, contains(chestPain));
      expect(controller.hasVitalSymptom, isTrue);

      controller.dispose();
    });

    test('removing a region clears symptoms from that region', () {
      final controller = SymptomSelectionController();

      controller.toggleArea(chest);
      controller.toggleSymptom(chestPain);
      controller.toggleArea(chest);

      expect(controller.selectedAreas, isEmpty);
      expect(controller.selectedSymptoms, isEmpty);
      expect(controller.hasVitalSymptom, isFalse);

      controller.dispose();
    });

    test('severity and observations are kept with the selected symptoms', () {
      final controller = SymptomSelectionController();

      controller.toggleSymptom(chestPain);
      controller.setSeverity(SymptomSeverity.severe);
      controller.setObservations('Começou há pouco.');

      expect(controller.severity, SymptomSeverity.severe);
      expect(controller.observations, 'Começou há pouco.');

      controller.dispose();
    });

    test('clear removes all triage selections and values', () {
      final controller = SymptomSelectionController();

      controller.toggleSymptom(chestPain);
      controller.setSeverity(SymptomSeverity.severe);
      controller.setObservations('Texto temporário.');
      controller.clear();

      expect(controller.selectedAreas, isEmpty);
      expect(controller.selectedSymptoms, isEmpty);
      expect(controller.severity, isNull);
      expect(controller.observations, isEmpty);

      controller.dispose();
    });
  });
}
