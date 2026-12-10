import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitaleflutter/app/vitale_theme.dart';
import 'package:vitaleflutter/models/symptom_area.dart';
import 'package:vitaleflutter/views/recommendations_screen.dart';
import 'package:vitaleflutter/views/tutorial_screen.dart';
import 'package:vitaleflutter/views/widgets/body_diagram.dart';
import 'package:vitaleflutter/views/widgets/step_header.dart';
import 'package:vitaleflutter/views/widgets/vitale_brand.dart';

void main() {
  testWidgets('UI-01 / UI-02: core widgets render without overflow on 360x640 (1.3x font) and 800x1280', (
    tester,
  ) async {
    Future<void> pumpAtSize(Size size, double textScale) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: MaterialApp(
            theme: VitaleTheme.light,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const VitaleBrand(),
                  const SizedBox(height: 12),
                  const StepHeader(step: 1, title: 'Onde você sente incômodo?'),
                  const SizedBox(height: 12),
                  BodyDiagram(
                    showBack: false,
                    selectedAreas: {SymptomArea.all.first},
                    onAreaTap: (_) {},
                  ),
                  const SizedBox(height: 12),
                  const BreathingExerciseCard(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    await pumpAtSize(const Size(360, 640), 1.3);
    await pumpAtSize(const Size(800, 1280), 1.0);
  });

  testWidgets('UI-03 / UI-04: TutorialScreen displays clear two-step guidance and SAMU 192 notice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VitaleTheme.light,
        home: const TutorialScreen(),
      ),
    );

    expect(find.text('Como usar o Vitale'), findsOneWidget);
    expect(find.text('Marque onde sente o incômodo'), findsOneWidget);
    expect(find.text('Escolha o que sente'), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('192'), 200);
    expect(find.textContaining('192'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Entendi'), 200);
    expect(find.text('Entendi'), findsOneWidget);
  });
}
