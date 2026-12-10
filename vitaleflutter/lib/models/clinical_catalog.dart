class ClinicalSymptom {
  const ClinicalSymptom({
    required this.id,
    required this.specialtyId,
    required this.name,
    required this.description,
    required this.regionId,
    required this.isVital,
  });

  final String id;
  final String? specialtyId;
  final String name;
  final String description;
  final String? regionId;
  final bool isVital;

  factory ClinicalSymptom.fromFirestore(String id, Map<String, dynamic> data) {
    final name = data['nome'];
    final description = data['descricao'];
    final specialtyId = data['especialidade_id'];
    final regionId = data['regiao_corporal'];
    if (name is! String || description is! String) {
      throw const FormatException('Sintoma inválido no catálogo.');
    }

    return ClinicalSymptom(
      id: id,
      specialtyId: specialtyId is String ? specialtyId : null,
      name: name,
      description: description,
      regionId: regionId is String ? regionId : null,
      isVital: data['area_vital'] == true,
    );
  }
}

class MedicalSpecialty {
  const MedicalSpecialty({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;

  factory MedicalSpecialty.fromFirestore(String id, Map<String, dynamic> data) {
    final name = data['nome'];
    final description = data['descricao'];
    if (name is! String || description is! String) {
      throw const FormatException('Especialidade inválida no catálogo.');
    }
    return MedicalSpecialty(id: id, name: name, description: description);
  }
}

class ClinicalRecommendation {
  const ClinicalRecommendation({
    required this.id,
    required this.symptomId,
    required this.severity,
    required this.title,
    required this.description,
    required this.type,
  });

  final String id;
  final String symptomId;
  final String severity;
  final String title;
  final String description;
  final String type;

  factory ClinicalRecommendation.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final symptomId = data['sintoma_id'];
    final severity = data['gravidade_alvo'];
    final title = data['titulo'];
    final description = data['descricao'];
    final type = data['tipo'];
    if (symptomId is! String ||
        severity is! String ||
        title is! String ||
        description is! String ||
        type is! String) {
      throw const FormatException('Recomendação inválida no catálogo.');
    }
    return ClinicalRecommendation(
      id: id,
      symptomId: symptomId,
      severity: severity,
      title: title,
      description: description,
      type: type,
    );
  }
}

class ClinicalCatalog {
  const ClinicalCatalog({
    required this.specialties,
    required this.symptoms,
    required this.recommendations,
  });

  final List<MedicalSpecialty> specialties;
  final List<ClinicalSymptom> symptoms;
  final List<ClinicalRecommendation> recommendations;

  static const seed = ClinicalCatalog(
    specialties: [
      MedicalSpecialty(
        id: 'esp_clinico_geral',
        name: 'Clínico Geral',
        description: 'Médico que faz a avaliação completa da sua saúde e orienta o melhor cuidado inicial.',
      ),
      MedicalSpecialty(
        id: 'esp_cardiologia',
        name: 'Cardiologia',
        description: 'Especialista que cuida do coração, da pressão arterial e da circulação.',
      ),
      MedicalSpecialty(
        id: 'esp_neurologia',
        name: 'Neurologia',
        description: 'Especialista que avalia dores de cabeça fortes, tonturas, equilíbrio e formigamentos.',
      ),
      MedicalSpecialty(
        id: 'esp_pneumologia',
        name: 'Pneumologia',
        description:
            'Especialista focado na respiração, pulmões e tosse persistente.',
      ),
      MedicalSpecialty(
        id: 'esp_gastro',
        name: 'Gastroenterologia',
        description:
            'Especialista que cuida do estômago, intestino, azia e digestão.',
      ),
      MedicalSpecialty(
        id: 'esp_ortopedia',
        name: 'Ortopedia',
        description: 'Especialista que trata dores na coluna, articulações, joelhos, ombros e pés.',
      ),
      MedicalSpecialty(
        id: 'esp_otorrino_oftalmo',
        name: 'Oftalmologia e Otorrino',
        description: 'Especialistas que cuidam da visão, audição, garganta e equilíbrio do ouvido.',
      ),
      MedicalSpecialty(
        id: 'esp_angiologia',
        name: 'Angiologia',
        description: 'Especialista que avalia inchaço nas pernas, varizes e circulação nos pés.',
      ),
    ],
    symptoms: [
      ClinicalSymptom(
        id: 'sin_dor_cabeca',
        specialtyId: 'esp_clinico_geral',
        name: 'Dor de cabeça ou peso na testa',
        description: 'Sensação de aperto, latejamento ou cansaço na cabeça.',
        regionId: 'cabeca',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_tontura_forte',
        specialtyId: 'esp_neurologia',
        name: 'Tontura forte ou perda de equilíbrio',
        description:
            'Sensação de que tudo está girando ou risco de queda ao levantar.',
        regionId: 'cabeca',
        isVital: true,
      ),
      ClinicalSymptom(
        id: 'sin_vista_embacada',
        specialtyId: 'esp_otorrino_oftalmo',
        name: 'Vista embaçada repentina ou ardência',
        description:
            'Dificuldade para enxergar com clareza ou desconforto nos olhos.',
        regionId: 'olhos_ouvidos',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_zumbido_ouvido',
        specialtyId: 'esp_otorrino_oftalmo',
        name: 'Zumbido ou dor no ouvido',
        description: 'Barulho constante no ouvido ou diminuição da audição.',
        regionId: 'olhos_ouvidos',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dor_engolir',
        specialtyId: 'esp_otorrino_oftalmo',
        name: 'Dor ao engolir ou rouquidão',
        description:
            'Garganta arranhando, seca ou dolorida ao beber água ou comer.',
        regionId: 'garganta',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_torcicolo',
        specialtyId: 'esp_ortopedia',
        name: 'Rigidez ou dor no pescoço (torcicolo)',
        description: 'Dificuldade para virar a cabeça para os lados.',
        regionId: 'garganta',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_aperto_peito',
        specialtyId: 'esp_cardiologia',
        name: 'Dor ou aperto no peito',
        description: 'Sensação de peso, pressão ou queimação no centro ou lado esquerdo do peito.',
        regionId: 'peito',
        isVital: true,
      ),
      ClinicalSymptom(
        id: 'sin_falta_ar',
        specialtyId: 'esp_pneumologia',
        name: 'Falta de ar ou cansaço para respirar',
        description:
            'Respiração curta mesmo em repouso ou ao caminhar poucos passos.',
        regionId: 'peito',
        isVital: true,
      ),
      ClinicalSymptom(
        id: 'sin_tosse_peito',
        specialtyId: 'esp_pneumologia',
        name: 'Tosse seca ou com catarro',
        description: 'Tosse frequente que incomoda ao falar ou deitar.',
        regionId: 'peito',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_azia_queimacao',
        specialtyId: 'esp_gastro',
        name: 'Azia, queimação ou má digestão',
        description: 'Desconforto na boca do estômago após as refeições.',
        regionId: 'estomago',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_nausea_colica',
        specialtyId: 'esp_gastro',
        name: 'Enjoo ou peso na boca do estômago',
        description:
            'Vontade de vomitar ou sensação de estômago cheio e dolorido.',
        regionId: 'estomago',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_colica_intestinal',
        specialtyId: 'esp_gastro',
        name: 'Cólica ou dor em volta do umbigo',
        description:
            'Dor em ondas no centro da barriga ou desconforto intestinal.',
        regionId: 'abdomen_central',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_gases_estufamento',
        specialtyId: 'esp_gastro',
        name: 'Barriga estufada ou excesso de gases',
        description:
            'Sensação de barriga inchada, presa ou com pontadas por gases.',
        regionId: 'abdomen_central',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dor_abdominal_intensa',
        specialtyId: 'esp_gastro',
        name: 'Dor forte e repentina no abdômen',
        description:
            'Dor intensa e contínua na barriga que piora ao tocar ou ao se mexer.',
        regionId: 'abdomen_central',
        isVital: true,
      ),
      ClinicalSymptom(
        id: 'sin_dor_baixo_ventre',
        specialtyId: 'esp_clinico_geral',
        name: 'Dor ou pressão no pé da barriga',
        description: 'Sensação de peso ou incômodo abaixo do umbigo.',
        regionId: 'baixo_ventre',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_ardencia_urinar',
        specialtyId: 'esp_clinico_geral',
        name: 'Ardência ou dor ao urinar',
        description:
            'Desconforto no pé da barriga com ardência ou vontade frequente de urinar.',
        regionId: 'baixo_ventre',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dor_lombar',
        specialtyId: 'esp_ortopedia',
        name: 'Dor na coluna ou na região lombar',
        description:
            'Pontadas ou travamento nas costas ao levantar da cadeira ou cama.',
        regionId: 'costas',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dormencia_bracos',
        specialtyId: 'esp_neurologia',
        name: 'Dormência ou fraqueza repentina no braço',
        description: 'Perda de força súbita para segurar objetos ou formigamento em um dos braços.',
        regionId: 'bracos',
        isVital: true,
      ),
      ClinicalSymptom(
        id: 'sin_dor_punho_ombro',
        specialtyId: 'esp_ortopedia',
        name: 'Dor nos ombros, cotovelos ou mãos',
        description: 'Desconforto nas juntas dos braços ao fazer movimentos do dia a dia.',
        regionId: 'bracos',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dor_joelhos',
        specialtyId: 'esp_ortopedia',
        name: 'Dor ou estalos nos joelhos',
        description:
            'Dificuldade para dobrar o joelho, subir escadas ou caminhar.',
        regionId: 'pernas',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_inchaco_pernas',
        specialtyId: 'esp_angiologia',
        name: 'Inchaço ou peso nas pernas',
        description:
            'Pernas cansadas, inchadas no fim do dia ou sensíveis ao toque.',
        regionId: 'pernas',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_formigamento_pes',
        specialtyId: 'esp_angiologia',
        name: 'Formigamento ou queimação nos pés',
        description:
            'Sensação de agulhadas ou calor constante na planta dos pés.',
        regionId: 'pes',
        isVital: false,
      ),
      ClinicalSymptom(
        id: 'sin_dor_calcanhar',
        specialtyId: 'esp_ortopedia',
        name: 'Dor no calcanhar ou tornozelo',
        description: 'Incômodo ao pisar no chão pela manhã ou ao andar.',
        regionId: 'pes',
        isVital: false,
      ),
    ],
    recommendations: [
      ClinicalRecommendation(
        id: 'rec_cabeca_leve',
        symptomId: 'sin_dor_cabeca',
        severity: 'leve',
        title: 'Repouso em ambiente calmo e pouca luz',
        description: 'Sente-se ou deite-se em um local silencioso, longe de telas brilhantes, e beba um copo de água fresca.',
        type: 'repouso',
      ),
      ClinicalRecommendation(
        id: 'rec_cabeca_mod',
        symptomId: 'sin_dor_cabeca',
        severity: 'moderada',
        title: 'Compressa morna ou fria na testa e hidratação',
        description: 'Coloque um pano úmido e fresco na testa por 15 minutos e evite esforços até a dor diminuir.',
        type: 'hidratacao',
      ),
      ClinicalRecommendation(
        id: 'rec_tontura_grave',
        symptomId: 'sin_tontura_forte',
        severity: 'grave',
        title: 'Sente-se imediatamente e apoie as costas',
        description: 'Não tente caminhar sozinho para evitar quedas. Fixe o olhar em um ponto parado e chame seu contato de apoio.',
        type: 'urgencia',
      ),
      ClinicalRecommendation(
        id: 'rec_peito_grave',
        symptomId: 'sin_aperto_peito',
        severity: 'grave',
        title: 'Interrompa qualquer atividade e peça ajuda médica',
        description: 'Permaneça sentado com as costas apoiadas, afrouxe roupas apertadas e acione o SAMU (192) ou seu familiar.',
        type: 'urgencia',
      ),
      ClinicalRecommendation(
        id: 'rec_falta_ar_mod',
        symptomId: 'sin_falta_ar',
        severity: 'moderada',
        title: 'Postura inclinada para frente com apoio nos braços',
        description: 'Sente-se na beira de uma cadeira firme, apoie os cotovelos nos joelhos e puxe o ar suavemente pelo nariz.',
        type: 'respiracao',
      ),
      ClinicalRecommendation(
        id: 'rec_falta_ar_grave',
        symptomId: 'sin_falta_ar',
        severity: 'grave',
        title: 'Respiração pausada e atendimento imediato',
        description: 'Mantenha-se sentado em local ventilado e solicite auxílio urgente pelo telefone 192 ou contato principal.',
        type: 'urgencia',
      ),
      ClinicalRecommendation(
        id: 'rec_tosse_leve',
        symptomId: 'sin_tosse_peito',
        severity: 'leve',
        title: 'Pequenos goles de água morna ou chá suave',
        description: 'Manter a garganta hidratada ajuda a acalmar a irritação da tosse. Evite ambientes com poeira.',
        type: 'hidratacao',
      ),
      ClinicalRecommendation(
        id: 'rec_azia_leve',
        symptomId: 'sin_azia_queimacao',
        severity: 'leve',
        title: 'Evite deitar logo após se alimentar',
        description: 'Permaneça sentado com o tronco ereto por pelo menos 40 minutos e tome pequenos goles de água em temperatura ambiente.',
        type: 'postura',
      ),
      ClinicalRecommendation(
        id: 'rec_nausea_mod',
        symptomId: 'sin_nausea_colica',
        severity: 'moderada',
        title: 'Hidratação fracionada e repouso abdominal',
        description: 'Tome goles pequenos de água aos poucos, sem pressa, e evite alimentos gordurosos ou muito condimentados hoje.',
        type: 'hidratacao',
      ),
      ClinicalRecommendation(
        id: 'rec_colica_intestinal_leve',
        symptomId: 'sin_colica_intestinal',
        severity: 'leve',
        title: 'Compressa morna na barriga e líquidos leves',
        description: 'Aplique uma compressa morna sobre a região abdominal por 15 minutos e prefira alimentos leves e cozidos.',
        type: 'repouso',
      ),
      ClinicalRecommendation(
        id: 'rec_gases_leve',
        symptomId: 'sin_gases_estufamento',
        severity: 'leve',
        title: 'Caminhada leve dentro de casa ou chá morno',
        description: 'Movimentar-se devagar por alguns minutos ou tomar um chá suave ajuda a aliviar a pressão dos gases.',
        type: 'hidratacao',
      ),
      ClinicalRecommendation(
        id: 'rec_abdomen_intensa_grave',
        symptomId: 'sin_dor_abdominal_intensa',
        severity: 'grave',
        title: 'Não tome remédios por conta própria e procure atendimento',
        description: 'Dor abdominal intensa e súbita exige avaliação médica rápida. Evite comer até avaliação e avise seu contato de apoio.',
        type: 'urgencia',
      ),
      ClinicalRecommendation(
        id: 'rec_baixo_ventre_leve',
        symptomId: 'sin_dor_baixo_ventre',
        severity: 'leve',
        title: 'Repouso confortável e observação dos sinais',
        description: 'Sente-se ou deite-se com os joelhos levemente dobrados para relaxar o abdômen e observe se surge febre ou dor ao urinar.',
        type: 'observacao',
      ),
      ClinicalRecommendation(
        id: 'rec_ardencia_urinar_mod',
        symptomId: 'sin_ardencia_urinar',
        severity: 'moderada',
        title: 'Beba água com frequência e agende avaliação médica',
        description: 'Não segure a urina e aumente a ingestão de água ao longo do dia enquanto busca orientação com o Clínico Geral.',
        type: 'hidratacao',
      ),
      ClinicalRecommendation(
        id: 'rec_lombar_leve',
        symptomId: 'sin_dor_lombar',
        severity: 'leve',
        title: 'Apoio lombar ao sentar',
        description: 'Coloque uma almofada pequena atrás da curva das costas ao sentar e levante-se devagar apoiando as mãos.',
        type: 'postura',
      ),
      ClinicalRecommendation(
        id: 'rec_bracos_grave',
        symptomId: 'sin_dormencia_bracos',
        severity: 'grave',
        title: 'Atenção urgente aos sinais neurológicos',
        description: 'Fraqueza ou dormência repentina exige avaliação médica imediata. Avise seu contato de emergência ou ligue 192.',
        type: 'urgencia',
      ),
      ClinicalRecommendation(
        id: 'rec_pernas_leve',
        symptomId: 'sin_inchaco_pernas',
        severity: 'leve',
        title: 'Eleve suavemente as pernas ao descansar',
        description: 'Ao sentar no sofá ou deitar, apoie os pés sobre uma almofada macia para facilitar o retorno da circulação.',
        type: 'postura',
      ),
      ClinicalRecommendation(
        id: 'rec_pes_leve',
        symptomId: 'sin_formigamento_pes',
        severity: 'leve',
        title: 'Calçados confortáveis e observação da pele',
        description: 'Use meias sem costura apertada, evite sapatos duros e verifique se há vermelhidão ou machucados nos pés.',
        type: 'observacao',
      ),
      ClinicalRecommendation(
        id: 'rec_geral_respiracao',
        symptomId: 'geral',
        severity: 'leve',
        title: 'Exercício de Respiração Guiada',
        description: 'Regule sua respiração para diminuir a tensão corporal e restabelecer o equilíbrio emocional.',
        type: 'respiracao',
      ),
      ClinicalRecommendation(
        id: 'rec_geral_postura',
        symptomId: 'geral',
        severity: 'leve',
        title: 'Postura e Conforto',
        description: "Mantenha uma postura confortável, sente-se com as costas bem apoiadas e mantenha um copo d'água por perto para se hidratar com calma.",
        type: 'postura',
      ),
    ],
  );
}
