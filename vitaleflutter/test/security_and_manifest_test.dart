import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vitaleflutter/controllers/registration_controller.dart';
import 'package:vitaleflutter/models/patient_profile.dart';
import 'package:vitaleflutter/models/triage_result.dart';

void main() {
  final controller = RegistrationController();

  String readProjectFile(String relativePath) =>
      File(relativePath).readAsStringSync();

  List<File> collectDartFiles(String directoryPath) {
    final dir = Directory(directoryPath);
    return dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
  }

  test('SEC-02: rejects invalid registration fields and SQL-like email payloads', () {
    const invalidPayloads = [
      "' OR '1'='1",
      "admin'--",
      "'; DROP TABLE users;--",
      'email-sem-arroba',
    ];

    for (final payload in invalidPayloads) {
      expect(controller.validateEmail(payload), isNotNull);
    }

    expect(controller.validateCpf('00000000000'), isNotNull);
    expect(controller.validateCpf('52998224726'), isNotNull);
    expect(controller.validatePhone('119876'), isNotNull);
    expect(controller.validateName('AB'), isNotNull);
    expect(controller.validateContactName('A'), isNotNull);
    expect(controller.validateAge('126'), isNotNull);
    expect(controller.validateCep('12345'), isNotNull);
  });

  test('SEC-03 / SEC-04: no WebView/eval/SQL drivers and payloads stay literal', () {
    final libFiles = collectDartFiles('lib');
    expect(libFiles, isNotEmpty);

    for (final file in libFiles) {
      final content = file.readAsStringSync();
      expect(
        content.contains('dangerouslySetInnerHTML'),
        isFalse,
        reason: 'Sink HTML inseguro em ${file.path}',
      );
      expect(
        RegExp(r'\beval\s*\(').hasMatch(content),
        isFalse,
        reason: 'Uso de eval em ${file.path}',
      );
      expect(
        RegExp(r'\b(sqflite|mysql1|postgres|sqlite3)\b').hasMatch(content),
        isFalse,
        reason: 'Driver SQL inesperado em ${file.path}',
      );
    }

    const xssObservation = '<script>alert(1)</script>';
    const profile = PatientProfile(name: 'Maria', email: 'maria@vitale.org');
    const result = TriageResult(
      profile: profile,
      selectedSymptoms: [],
      severity: SymptomSeverity.mild,
      observations: xssObservation,
    );
    expect(result.toFirestore(userId: 'uid-1')['observacoes'], xssObservation);
  });

  test('SEC-05 / SEC-06: password is never serialized and firestore.rules enforces LGPD', () {
    const profile = PatientProfile(
      name: 'Maria',
      email: 'maria@vitale.org',
      emergencyContacts: [
        EmergencyContact(
          id: 'c1',
          name: 'Ana',
          phone: '(11) 99999-0000',
          relationship: 'Filho(a)',
          isPrimary: true,
        ),
      ],
    );
    final serialized = profile.toFirestore();
    expect(serialized.containsKey('password'), isFalse);
    expect(serialized.containsKey('senha'), isFalse);

    final rules = readProjectFile('firestore.rules');
    expect(rules, contains('match /users/{userId}'));
    expect(rules, contains('allow read: if ownsUser(userId);'));
    expect(rules, contains('allow delete: if false;'));
    expect(rules, contains('match /assessments/{assessmentId}'));
    expect(rules, contains('match /avaliacoes_sintomas/{avaliacaoId}'));
    expect(rules, contains('resource.data.usuario_id == request.auth.uid'));
    expect(rules, contains('match /especialidades/{especialidadeId}'));
    expect(rules, contains('match /sintomas/{sintomaId}'));
    expect(rules, contains('match /recomendacoes/{recomendacaoId}'));
    expect(rules, contains('match /{document=**}'));
  });

  test('FIX-02 / FIX-03 / CT-04: AndroidManifest DIAL query, no orderBy composite index, and PopScope', () {
    final manifest = readProjectFile('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android.intent.action.DIAL'));
    expect(manifest, contains('android:scheme="tel"'));

    final assessmentRepo = readProjectFile(
      'lib/repositories/assessment_repository.dart',
    );
    expect(assessmentRepo.contains('.orderBy('), isFalse);

    final userProfileRepo = readProjectFile(
      'lib/repositories/user_profile_repository.dart',
    );
    expect(userProfileRepo, contains('if (!existing.exists)'));
    expect(userProfileRepo, contains('FieldValue.delete()'));

    final profileScreen = readProjectFile('lib/views/profile_screen.dart');
    expect(profileScreen, contains('PopScope<PatientProfile>'));
  });
}
