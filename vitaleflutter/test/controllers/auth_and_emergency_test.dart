import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vitaleflutter/controllers/auth_controller.dart';
import 'package:vitaleflutter/controllers/emergency_call_controller.dart';

void main() {
  group('authErrorMessage (CT-01 / CT-02)', () {
    test('translates common FirebaseAuthException codes to clear Portuguese', () {
      expect(
        authErrorMessage(FirebaseAuthException(code: 'invalid-credential')),
        'E-mail ou senha incorretos.',
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'email-already-in-use')),
        contains('já tem uma conta'),
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'weak-password')),
        contains('8 caracteres'),
      );
      expect(
        authErrorMessage(FirebaseAuthException(code: 'network-request-failed')),
        contains('Sem conexão'),
      );
    });
  });

  group('EmergencyCallController (CT-08 / RF-04)', () {
    test('opens tel: dialer for SAMU 192 and formatted contact numbers', () async {
      Uri? launchedUri;
      LaunchMode? launchedMode;
      final controller = EmergencyCallController(
        launcher: (uri, {mode = LaunchMode.platformDefault}) async {
          launchedUri = uri;
          launchedMode = mode;
          return true;
        },
      );

      final samuOpened = await controller.openDialer('192');
      expect(samuOpened, isTrue);
      expect(launchedUri.toString(), 'tel:192');
      expect(launchedMode, LaunchMode.externalApplication);

      final contactOpened = await controller.openDialer('(11) 98765-4321');
      expect(contactOpened, isTrue);
      expect(launchedUri.toString(), 'tel:11987654321');
    });

    test('rejects empty or non-dialable phone strings without launching', () async {
      var called = false;
      final controller = EmergencyCallController(
        launcher: (uri, {mode = LaunchMode.platformDefault}) async {
          called = true;
          return true;
        },
      );

      final opened = await controller.openDialer('sem-numero');
      expect(opened, isFalse);
      expect(called, isFalse);
    });
  });
}
