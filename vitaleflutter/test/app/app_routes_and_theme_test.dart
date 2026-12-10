import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vitaleflutter/app/app_routes.dart';
import 'package:vitaleflutter/app/vitale_theme.dart';
import 'package:vitaleflutter/models/clinical_catalog.dart';
import 'package:vitaleflutter/models/patient_profile.dart';
import 'package:vitaleflutter/models/triage_result.dart';

void main() {
  const profile = PatientProfile(name: 'Maria Silva', email: 'maria@vitale.org');
  const triageResult = TriageResult(
    profile: profile,
    selectedSymptoms: [
      ClinicalSymptom(
        id: 'sin_dor_cabeca',
        specialtyId: 'esp_clinico_geral',
        name: 'Dor de cabeça ou peso na testa',
        description: 'Aperto leve.',
        regionId: 'cabeca',
        isVital: false,
      ),
    ],
    severity: SymptomSeverity.mild,
  );

  group('AppRoutes (UI-03 / SEC-01)', () {
    test('generates routes for all defined screens with valid arguments', () {
      expect(
        AppRoutes.onGenerateRoute(const RouteSettings(name: AppRoutes.login)),
        isA<MaterialPageRoute<void>>(),
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(
            name: AppRoutes.registration,
            arguments: 'maria@vitale.org',
          ),
        ),
        isA<MaterialPageRoute<void>>(),
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.symptoms, arguments: profile),
        ),
        isA<MaterialPageRoute<void>>(),
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(
            name: AppRoutes.recommendations,
            arguments: triageResult,
          ),
        ),
        isA<MaterialPageRoute<void>>(),
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.profile, arguments: profile),
        ),
        isA<MaterialPageRoute<PatientProfile>>(),
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.tutorial),
        ),
        isA<MaterialPageRoute<void>>(),
      );
    });

    test('blocks protected or typed routes when required arguments are missing', () {
      expect(
        () => AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.symptoms),
        ),
        throwsFlutterError,
      );
      expect(
        () => AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.recommendations),
        ),
        throwsFlutterError,
      );
      expect(
        () => AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.profile),
        ),
        throwsFlutterError,
      );
      expect(
        () => AppRoutes.onGenerateRoute(
          const RouteSettings(name: '/rota-inexistente'),
        ),
        throwsFlutterError,
      );
    });
  });

  group('VitaleTheme (UI-05 / RNF-01)', () {
    test('enforces senior accessibility typography and touch targets', () {
      final theme = VitaleTheme.light;

      expect(theme.textTheme.bodySmall?.fontSize, greaterThanOrEqualTo(16));
      expect(theme.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(18));
      expect(theme.textTheme.bodyLarge?.fontSize, greaterThanOrEqualTo(20));
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);

      final filledMinSize = theme.filledButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );
      final outlinedMinSize = theme.outlinedButtonTheme.style?.minimumSize
          ?.resolve(<WidgetState>{});
      final textMinSize = theme.textButtonTheme.style?.minimumSize?.resolve(
        <WidgetState>{},
      );

      expect(filledMinSize?.height, greaterThanOrEqualTo(56));
      expect(outlinedMinSize?.height, greaterThanOrEqualTo(52));
      expect(textMinSize?.width, greaterThanOrEqualTo(48));
      expect(textMinSize?.height, greaterThanOrEqualTo(48));
    });
  });
}
