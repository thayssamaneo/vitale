import 'package:material_ui/material_ui.dart';

import '../../app/vitale_theme.dart';

class StepHeader extends StatelessWidget {
  const StepHeader({
    required this.step,
    required this.title,
    this.totalSteps = 2,
    super.key,
  });

  final int step;
  final String title;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PASSO $step DE $totalSteps',
          style: const TextStyle(
            color: VitaleTheme.primary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 10,
            backgroundColor: const Color(0xFFE7E2DE),
          ),
        ),
      ],
    );
  }
}
