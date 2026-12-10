import 'package:material_ui/material_ui.dart';

class SymptomArea {
  const SymptomArea({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.side,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String side;

  static const all = <SymptomArea>[
    SymptomArea(
      id: 'cabeca',
      name: 'Cabeça',
      description: 'Enxaqueca, tontura, peso na testa, pressão',
      icon: Icons.face_outlined,
      side: 'ambos',
    ),
    SymptomArea(
      id: 'olhos_ouvidos',
      name: 'Olhos e Ouvidos',
      description: 'Zumbido, vista embaçada, ardência, irritação',
      icon: Icons.visibility_outlined,
      side: 'frente',
    ),
    SymptomArea(
      id: 'garganta',
      name: 'Garganta e Pescoço',
      description: 'Dor ao engolir, rouquidão, torcicolo, queimação',
      icon: Icons.record_voice_over_outlined,
      side: 'ambos',
    ),
    SymptomArea(
      id: 'peito',
      name: 'Peito e Pulmão',
      description: 'Falta de ar, aperto no peito, tosse, palpitação',
      icon: Icons.favorite_border,
      side: 'frente',
    ),
    SymptomArea(
      id: 'estomago',
      name: 'Estômago (Parte Alta)',
      description: 'Azia, queimação na boca do estômago, refluxo e enjoo',
      icon: Icons.restaurant_outlined,
      side: 'frente',
    ),
    SymptomArea(
      id: 'abdomen_central',
      name: 'Barriga e Umbigo',
      description: 'Cólicas intestinais, gases, dor em volta do umbigo e estufamento',
      icon: Icons.grain_outlined,
      side: 'frente',
    ),
    SymptomArea(
      id: 'baixo_ventre',
      name: 'Baixo Ventre (Pé da Barriga)',
      description: 'Dor ou pressão abaixo do umbigo e desconforto ao urinar',
      icon: Icons.south_outlined,
      side: 'frente',
    ),
    SymptomArea(
      id: 'costas',
      name: 'Costas e Lombar',
      description: 'Pontadas, dor na coluna ao levantar, rigidez',
      icon: Icons.accessibility_new,
      side: 'costas',
    ),
    SymptomArea(
      id: 'bracos',
      name: 'Braços e Mãos',
      description: 'Dormência, fraqueza ao segurar objetos, punhos',
      icon: Icons.pan_tool_outlined,
      side: 'ambos',
    ),
    SymptomArea(
      id: 'pernas',
      name: 'Pernas e Joelhos',
      description: 'Dificuldade para caminhar, estalos, inchaço',
      icon: Icons.directions_walk_outlined,
      side: 'ambos',
    ),
    SymptomArea(
      id: 'pes',
      name: 'Pés e Tornozelos',
      description: 'Sensação de queimação, formigamento, calcanhar',
      icon: Icons.directions_run_outlined,
      side: 'ambos',
    ),
  ];

  static SymptomArea? byId(String id) {
    for (final area in all) {
      if (area.id == id) {
        return area;
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is SymptomArea && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
