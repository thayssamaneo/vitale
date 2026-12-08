import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitaleflutter/app/app_routes.dart';
import 'package:vitaleflutter/views/tutorial_screen.dart';
import 'package:vitaleflutter/views/widgets/tutorial_footer_button.dart';

void main() {
  testWidgets('tutorial footer opens the tutorial screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const Scaffold(body: TutorialFooterButton()),
        onGenerateRoute: (settings) {
          expect(settings.name, AppRoutes.tutorial);
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const TutorialScreen(),
          );
        },
      ),
    );

    await tester.tap(find.text('Como usar o app'));
    await tester.pumpAndSettle();

    expect(find.text('Como usar o Vitale'), findsOneWidget);
    expect(find.text('A triagem leva só dois passos.'), findsOneWidget);
  });
}
