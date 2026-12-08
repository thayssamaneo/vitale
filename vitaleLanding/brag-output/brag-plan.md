# Brag Plan: Vitale

## O que é o app?
O Vitale apresenta uma experiência de apoio para registrar sintomas e consultar orientações iniciais, sem substituir a avaliação de profissionais de saúde.

## O ângulo
Um mini tour de produto com acabamento de app-store: o cuidado parece mais simples quando a experiência começa por uma escolha clara e termina com orientação responsável. Mostrar telas demonstrativas criadas do zero, sempre identificadas como fictícias; não usar captura de tela nem qualquer dado real de saúde.

## Hook (primeiros 2–3 segundos)
No primeiro frame, a frase da landing aparece completa: “Cuidar de você pode ser mais simples.” Um mockup de celular surge como apoio visual, com o selo “DEMO · TELA E DADOS FICTÍCIOS”.

## Momentos-chave
- O caminho real apresentado pelo projeto cabe em dois passos: escolher uma região e registrar sintomas para consultar orientações iniciais.
- Uma tela nova e explicitamente fictícia simula a escolha de uma região (“Braço · exemplo”); nenhuma pessoa ou registro real é representado.
- Uma segunda tela demonstrativa mostra “Incômodo leve · exemplo” e uma orientação inicial, com a ressalva de que o Vitale não substitui profissionais.

## Outro / fechamento
“Seu cuidado começa com uma conversa.” A marca Vitale fecha o vídeo junto da ressalva “Apoio e informação inicial. Não substitui avaliação profissional.”

## Fluxo que vale mostrar
Entrada na triagem → escolha de região → registro demonstrativo de sintoma e consulta a uma orientação inicial. O workspace contém uma landing institucional estática, não um app navegável; as telas do vídeo serão mockups originais, ficcionais e não capturas.

## Tom
- Preset: app-store
- Direção criativa: demonstração mobile acolhedora, refinada e objetiva
- Interpretação: ritmo limpo, telas de produto legíveis, transições suaves e poucos acentos sonoros; sem promessas clínicas ou tom alarmista.

## Formato: vertical — 1080x1920
## Duração: 20 segundos

## Identidade visual (do projeto)
- Fundo: `#fff8f5`
- Acento principal: `#00685f`; acento secundário: `#ea580c`
- Texto: `#1e1b19`
- Fonte de display: Plus Jakarta Sans (aproximação empacotada no vídeo: Nunito)
- Fonte de corpo: Plus Jakarta Sans (aproximação empacotada no vídeo: Nunito)
- Elemento visual mais forte: mockup de triagem em celular, formas orbitais e cartões em tons de teal, creme e pêssego.

## Rubrica de planejamento (9 respostas)
1. **O que é?** Apoio para registrar sintomas e consultar orientações iniciais; não é diagnóstico.
2. **Afirmação mais forte:** “Cuidar de você pode ser mais simples.”
3. **Gancho visual:** um mockup mobile acolhedor, com órbitas suaves, fundo creme e teal.
4. **O que mostrar:** telas demonstrativas novas que traduzem os dois passos descritos no conteúdo da landing; sem capturas.
5. **Menor duração satisfatória:** 20 segundos para apresentar a promessa, percorrer os passos e fechar com a ressalva.
6. **Tom:** app-store; tour mobile amigável, claro e polido.
7. **Áudio:** música upbeat leve com 2–3 cliques/revelações discretos; sem voz.
8. **Legenda para compartilhar:** “Vitale: cuidado que respeita o seu tempo — uma triagem acolhedora, com informação inicial e sem substituir profissionais.”
9. **Fluxo:** entrar na triagem → selecionar uma região → registrar sintomas e consultar orientação inicial; somente mockup fictício.

## Legenda para compartilhar (rascunho)
Vitale: cuidado que respeita o seu tempo — uma triagem acolhedora, com informação inicial e sem substituir profissionais.

## Direção de áudio
- Papel: base upbeat suave com acentos profissionais e leves.
- Música: `happy-beats-business-moves-vol-1-by-ende-dot-app.mp3`, de Sascha Ende / ende.app (CC BY 4.0).
- Tratamento: iniciar no primeiro frame a ~0,30; manter sob a interface e reduzir suavemente no último segundo.
- Music cue guidance: preset `assets/music/cues/happy-beats-business-moves-vol-1-by-ende-dot-app.music-cues.json`; ~120,19 BPM. Usar 17,02s como possível acento forte para a marca final. Grade aproximada: entradas em 3,02s, 6,03s e 10,02s; priorizar leitura sobre sincronização.
- Tratamento reativo: omitido após falha do helper local de extração de áudio (o launcher Python retornou “Acesso negado”); não simular reatividade. A marca ainda pode pousar no cue forte de 17,02s.
- SFX: esparsos, suaves e sincronizados com seleção/revelação.
- Momentos acoplados: seleção da região; entrada da orientação; pouso do logo.
- Regra de contenção: música e efeitos não devem sugerir diagnóstico, urgência ou eficácia clínica.

## Storyboard

### Cena 1 — A promessa — 3s
Primeiro frame já mostra “Cuidar de você pode ser mais simples.” em destaque; um celular elegante aparece com o selo “DEMO · TELA E DADOS FICTÍCIOS”. Usa a paleta e o mockup mobile do projeto como referência, mas não replica uma captura.
Sequência/interação: a frase já está legível no frame 0; o mockup entra em seguida e assenta.
Intenção de áudio: música começa com leveza; um acento discreto acompanha a chegada do celular.
Ideia de áudio acoplado: entrada do mockup.
Transição: deslize suave → Cena 2.

### Cena 2 — Dois passos — 3s
Cartão de produto com a frase “Dois passos. Mais tranquilidade.” e duas etapas: “01 Escolha uma região” e “02 Registre sintomas”. Selo de demonstração visível.
Sequência/interação: os dois cartões entram em sequência e permanecem juntos o bastante para leitura.
Intenção de áudio: base contínua; um clique leve marca a troca de tela.
Ideia de áudio acoplado: revelar primeiro a etapa 01, depois a 02; sem disparos rápidos por palavra.
Transição: wipe limpo → Cena 3.

### Cena 3 — Escolher uma região — 4s
Mockup HTML original, nunca captura: mapa corporal estilizado e seleção “Braço · exemplo”. Selo “DEMO · TELA E DADOS FICTÍCIOS” dentro da interface.
Sequência/interação: cursor/toque seleciona “Braço · exemplo”; o marcador e a opção destacam-se.
Intenção de áudio: um clique macio no toque.
Ideia de áudio acoplado: selecionar a região com clique visual e sonoro coincidentes.
Transição: slide vertical suave → Cena 4.

### Cena 4 — Registrar e orientar — 4s
Outra tela original marcada como fictícia: “Incômodo leve · exemplo” e um cartão “Orientação inicial”. Selo “DEMO · TELA E DADOS FICTÍCIOS”. Texto fiel ao compromisso do projeto: “O Vitale oferece apoio e informação inicial. Não substitui avaliação profissional.”
Sequência/interação: a seleção fictícia aparece primeiro; depois o cartão de orientação entra e segura para leitura.
Intenção de áudio: um som curto de confirmação, sem tom de alerta ou diagnóstico.
Ideia de áudio acoplado: entrada do cartão de orientação.
Transição: wipe suave com mudança de cor → Cena 5.

### Cena 5 — Conversa, não diagnóstico — 6s
Marca Vitale e “Seu cuidado começa com uma conversa.”; mantém a ressalva “Apoio e informação inicial. Não substitui avaliação profissional.” por tempo legível.
Sequência/interação: nome da marca e frase final assentam; segurar a frase final por pelo menos 2s.
Intenção de áudio: acento acolhedor no logo perto de 17,02s e música encerra em fade.
Ideia de áudio acoplado: acento da marca no cue forte de 17,02s, se não comprometer a leitura.
Transição: fechamento limpo; sem corte em loop.

**Duração total:** 3 + 3 + 4 + 4 + 6 = 20s.
**Clima musical:** upbeat, leve e limpo.
**Resumo de áudio:** música discreta sustenta um tour mobile, com poucos acentos suaves em ações demonstrativas e fade no logo final.
