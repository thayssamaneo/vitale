import 'package:material_ui/material_ui.dart';

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Como usar o Vitale')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          'A triagem leva só dois passos.',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Você pode voltar e mudar suas escolhas antes de ver as orientações.',
          style: TextStyle(color: Color(0xFF494541), height: 1.45),
        ),
        const SizedBox(height: 20),
        const _TutorialStep(
          number: '1',
          icon: Icons.accessibility_new,
          title: 'Marque onde sente o incômodo',
          description:
              'Toque numa parte do desenho ou escolha uma região pelo nome. Você pode marcar mais de uma.',
        ),
        const SizedBox(height: 14),
        const _TutorialStep(
          number: '2',
          icon: Icons.checklist,
          title: 'Escolha o que sente',
          description:
              'Marque um ou mais sintomas e escolha a intensidade. Se quiser, escreva uma observação. Depois toque em “Ver orientações”.',
        ),
        const SizedBox(height: 18),
        Card(
          color: const Color(0xFFE5F6F3),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF075E57)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'O que acontece depois?',
                        style: TextStyle(
                          color: Color(0xFF075E57),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Você verá orientações iniciais e poderá consultar seu perfil e suas triagens anteriores.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF263B38),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: const Color(0xFFFFF1D6),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.call, color: Color(0xFF673C00), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Se precisar de ajuda imediata, ligue para o SAMU pelo 192. O Vitale não faz diagnóstico nem inicia ligações sozinho.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF492F0D),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.check),
          label: const Text('Entendi'),
        ),
      ],
    ),
  );
}

class _TutorialStep extends StatelessWidget {
  const _TutorialStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF075E57),
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: const Color(0xFF075E57), size: 30),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF494541),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
