# HyperFrames Composition Brief: Vitale

## Objetivo
Criar um vídeo vertical curto de apresentação do Vitale, com acabamento app-store, mostrando uma sequência demonstrativa de apoio à saúde sem apresentar dados reais ou promessas clínicas.

## Saída
- Diretório da composição: `brag-output/composition/`
- Render final: `brag-output/brag.mp4`
- Formato: vertical — 1080×1920
- Duração: 20 segundos

## Material de origem
- Raiz do projeto: `C:\Users\35T2\Documents\Rian\vitale\vitaleLanding`
- Arquivos consultados: `README.md`, `package.json`, `src/app/page.tsx`, `src/app/globals.css`, `src/app/layout.tsx`, `src/components/site-header.tsx`, `src/components/site-footer.tsx`, `src/components/vitale-logo.tsx`
- Produto: Vitale
- Frase/claim de destaque: “Cuidar de você pode ser mais simples.”
- Momento de UI a recriar: triagem demonstrativa em dois passos — escolher região e registrar sintomas para consultar orientações iniciais.
- Texto do projeto a preservar:
  - “Dois passos. Mais tranquilidade.”
  - “Seu cuidado começa com uma conversa.”
  - “O Vitale oferece apoio e informação inicial. Para diagnóstico e tratamento, procure sempre um profissional de saúde.”
- Restrição crítica: nenhuma captura de tela; todas as telas serão mockups HTML criados para este vídeo, com selo “DEMO · TELA E DADOS FICTÍCIOS”. Não usar dados de pacientes, nomes reais, imagens de exames ou conteúdo de saúde pessoal. Os valores demonstrativos (“Braço · exemplo”, “Incômodo leve · exemplo”) são inventados e não representam uma pessoa.

## Direção criativa
- Tom: app-store
- Direção: demonstração mobile acolhedora, refinada e objetiva
- Interpretação: ritmo limpo, UI legível, cartões de recurso e transições suaves; sem promessas clínicas ou urgência.
- Ângulo: mostrar que o Vitale apresenta um caminho simples — escolher uma região, registrar sintomas e consultar orientações iniciais — mantendo o limite explícito entre apoio informativo e avaliação profissional.
- Hook: no primeiro frame, a frase “Cuidar de você pode ser mais simples.” já está legível junto de um mockup explicitamente fictício.
- Fechamento: “Seu cuidado começa com uma conversa.”, marca Vitale e ressalva de que não substitui avaliação profissional.
- Evitar:
  - Linguagem SaaS genérica
  - Visuais abstratos sem relação com o produto
  - Modificar ou capturar a landing
  - Dados de saúde reais, screenshots ou interpretações clínicas

## Identidade visual
- Fundo: `#fff8f5`
- Texto: `#1e1b19`
- Acento primário: `#00685f`; acento secundário: `#ea580c`
- Fonte display/corpo: identidade do projeto é Plus Jakarta Sans; usar Nunito empacotada como aproximação local, sem baixar fontes.
- Referências: logo SVG do Vitale e paleta da landing; mockups mobile e cartões devem ser reimaginados, não capturados.
- LOOK: canvas creme sólido `#fff8f5`; texto ink `#1e1b19`; teal `#00685f` e laranja `#ea580c` em acentos; Nunito 700/900; UI em cartões brancos arredondados; brilho localizado, sem gradiente de tela cheia; composição centralizada em 1080×1920 e toda informação essencial dentro da zona segura vertical.

## Storyboard
O storyboard completo e os tempos estão em `brag-output/brag-plan.md`; seguir como contrato criativo:
1. A promessa — 3s — hook legível no frame 0; mockup fictício entra.
2. Dois passos — 3s — etapas de produto em cartões.
3. Escolher uma região — 4s — seleção demonstrativa fictícia.
4. Registrar e orientar — 4s — dado demonstrativo e orientação inicial com ressalva.
5. Conversa, não diagnóstico — 6s — logo e frase final; segurar leitura.

## Áudio
- Papel: música upbeat suave e alguns acentos profissionais discretos.
- Arco: cama musical do primeiro frame ao logo final, com fade final; sons curtos apenas para ações de UI e logo.
- Música: `assets/music/happy-beats-business-moves-vol-1-by-ende-dot-app.mp3` (Sascha Ende / ende.app, CC BY 4.0).
- Tratamento: ~0,30 de volume, faixa completa de 20s; fade no final.
- Music cue guidance: preset `C:\Users\35T2\Documents\Rian\vitale\vitaleLanding\.agents\skills\brag\assets\music\cues\happy-beats-business-moves-vol-1-by-ende-dot-app.music-cues.json`; tempo estimado 120,19 BPM. Cue forte em 17,02s para o logo, se legível. Grade auxiliar em 3,02s, 6,03s e 10,02s, sem forçar sincronização.
- Áudio reativo: omitido porque `audio/scripts/extract-audio-data.py` não pôde iniciar o Python local (retornou “Acesso negado”); não simular energia de áudio. O cue preset continua sendo usado apenas como orientação de timing.
- Momentos acoplados:
  - Cena 1 — entrada do mockup — acento suave
  - Cena 3 — toque na região — clique discreto
  - Cena 4 — cartão de orientação — revelação leve
  - Cena 5 — logo perto de 17,02s — acento final discreto
- Direção de SFX: usar poucos arquivos de baixo risco de altas frequências; seguir `.agents/skills/brag/assets/sfx/sfx-analysis.md` ao escolher.
- Os arquivos de áudio selecionados devem ser copiados para `composition/assets/`; nenhuma mídia remota no render.
- Sem narração e sem voz.

## Instruções para HyperFrames
Usar o contrato atual de composição, animação determinística e caminhos de mídia relativos. O `/brag` define tom, cópia, storyboard e assets; HyperFrames decide a implementação. Não usar `SPEC.md`, fluxos de storyline genéricos, screenshots ou publicação remota. Executar `hyperframes check` como gate pré-render e renderizar localmente apenas após passar.
