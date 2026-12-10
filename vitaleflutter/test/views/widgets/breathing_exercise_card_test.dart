import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitaleflutter/views/recommendations_screen.dart';

void main() {
  testWidgets('breathing guide can be paused and resumed', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BreathingExerciseCard())),
    );

    expect(find.text('Inspire suavemente pelo nariz (4s)...'), findsOneWidget);

    await tester.tap(find.text('Pausar guia'));
    await tester.pump();
    expect(
      find.text('Exercício pausado. Toque abaixo para retomar.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continuar guia'));
    await tester.pump();
    expect(find.text('Inspire suavemente pelo nariz (4s)...'), findsOneWidget);
  });

  testWidgets('breathing guide respects disableAnimations accessibility setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(home: Scaffold(body: BreathingExerciseCard())),
      ),
    );

    expect(find.text('Exercício de Respiração Guiada'), findsOneWidget);
    expect(find.text('Inspire suavemente pelo nariz (4s)...'), findsOneWidget);
  });
}
