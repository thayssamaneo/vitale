import 'package:url_launcher/url_launcher.dart';

typedef DialLauncher = Future<bool> Function(Uri uri, {LaunchMode mode});

class EmergencyCallController {
  EmergencyCallController({DialLauncher? launcher})
    : _launcher = launcher ?? launchUrl;

  final DialLauncher _launcher;

  Future<bool> openDialer(String phoneNumber) {
    final dialableNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (dialableNumber.isEmpty) {
      return Future.value(false);
    }

    return _launcher(
      Uri(scheme: 'tel', path: dialableNumber),
      mode: LaunchMode.externalApplication,
    );
  }
}
