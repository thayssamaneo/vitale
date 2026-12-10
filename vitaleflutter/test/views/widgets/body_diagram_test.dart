import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitaleflutter/models/symptom_area.dart';
import 'package:vitaleflutter/views/widgets/body_diagram.dart';

void main() {
  testWidgets('tapping a front marker selects its body region', (tester) async {
    SymptomArea? tappedArea;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: BodyDiagram(
                showBack: false,
                selectedAreas: const {},
                onAreaTap: (area) => tappedArea = area,
              ),
            ),
          ),
        ),
      ),
    );

    final diagramRect = tester.getRect(find.byType(BodyDiagram));
    await tester.tapAt(
      diagramRect.topLeft +
          Offset(diagramRect.width * 0.5, diagramRect.height * 0.37),
    );

    expect(tappedArea?.id, 'peito');
  });

  testWidgets('the back view exposes the back region marker', (tester) async {
    SymptomArea? tappedArea;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: BodyDiagram(
                showBack: true,
                selectedAreas: const {},
                onAreaTap: (area) => tappedArea = area,
              ),
            ),
          ),
        ),
      ),
    );

    final diagramRect = tester.getRect(find.byType(BodyDiagram));
    await tester.tapAt(
      diagramRect.topLeft +
          Offset(diagramRect.width * 0.5, diagramRect.height * 0.4),
    );

    expect(tappedArea?.id, 'costas');
  });

  testWidgets('tapping abdominal regions selects estomago, abdomen_central and baixo_ventre', (
    tester,
  ) async {
    final tappedIds = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: BodyDiagram(
                showBack: false,
                selectedAreas: const {},
                onAreaTap: (area) => tappedIds.add(area.id),
              ),
            ),
          ),
        ),
      ),
    );

    final diagramRect = tester.getRect(find.byType(BodyDiagram));
    await tester.tapAt(
      diagramRect.topLeft +
          Offset(diagramRect.width * 0.5, diagramRect.height * 0.43),
    );
    await tester.tapAt(
      diagramRect.topLeft +
          Offset(diagramRect.width * 0.5, diagramRect.height * 0.50),
    );
    await tester.tapAt(
      diagramRect.topLeft +
          Offset(diagramRect.width * 0.5, diagramRect.height * 0.57),
    );

    expect(tappedIds, ['estomago', 'abdomen_central', 'baixo_ventre']);
    expect(find.bySemanticsLabel('Sinalizar Barriga e Umbigo'), findsOneWidget);
  });
}
