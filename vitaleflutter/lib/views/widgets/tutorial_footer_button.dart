import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';

class TutorialFooterButton extends StatelessWidget {
  const TutorialFooterButton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 4),
    child: OutlinedButton.icon(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.tutorial),
      icon: const Icon(Icons.help_outline),
      label: const Text('Como usar o app'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: const Color(0xFF075E57),
        side: const BorderSide(color: Color(0xFF075E57), width: 1.5),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
