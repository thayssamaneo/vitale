# Vitale — Documentação, Arquitetura Web e Relatório de Testes

**Autores:** Maria Eduarda Correa, Rian Eduardo Pereira, Thayssa Maneo  
**Padrão Internacional:** ISO/IEC/IEEE 29148:2018  
**Versão:** 1.0.0  
**Data:** 03/12/2026  

---

## Demonstração

[▶️ Assistir ao vídeo da Vitale](https://raw.githubusercontent.com/thayssamaneo/vitale/main/remotionOutput/out/vitale-web-mobile.mp4)

## 0. Pesquisas — Principais problemas relacionados ao acesso de idosos a conteúdos de saúde

### 0.1 Interfaces Inacessíveis e Falta de Design Inclusivo (UI/UX)
* **Ausência de recursos essenciais de acessibilidade:** Diversos portais e aplicativos falham em oferecer suporte a ferramentas básicas, como audiodescrição, ajustes de contraste e leitor de tela para pessoas com deficiências visuais ou auditivas.
* **Design inadequado às mudanças cognitivas e sensoriais:** As plataformas raramente são projetadas levando em consideração as necessidades da população idosa, apresentando elementos visuais confusos, ícones de difícil visualização, botões pequenos e excesso de termos técnicos de tecnologia ("tecniquês") que prejudicam a navegação intuitiva.

### 0.2 Barreiras de Linguagem e Complexidade do Conteúdo
* **Linguagem médica técnica sem simplificação:** Muitas plataformas institucionais de saúde utilizam terminologias científicas e médicas densas (como descrições técnicas de vacinas e mecanismos de ação) sem a devida adaptação para pessoas com menor escolaridade ou baixo letramento em saúde.
* **Falta de resumos executivos:** Há escassez de materiais informativos formatados em linguagem simples e direta, o que limita a compreensão e a capacidade do idoso de agir de forma autônoma sobre a própria saúde.

### 0.3 Insegurança, Medo de Errar e Ansiedade Gerontecnológica
* **Receio de falhas e golpes digitais:** É recorrente a hesitação dos idosos em interagir com interfaces digitais por medo de danificar o dispositivo, cometer erros de navegação ou ser vítima de fraudes e vazamento de dados pessoais.
* **Baixa percepção de autoeficácia:** O preconceito etário (idadismo) e a falta de suporte inicial geram uma ansiedade gerontecnológica, fazendo com que muitos idosos se sintam incapazes de aprender a manusear novos recursos e acabem abandonando as aplicações.

### 0.4 Dificuldade na Avaliação Crítica da Informação (Letramento Digital)
* **Vulnerabilidade à desinformação:** Devido ao baixo letramento digital em saúde, muitos idosos enfrentam grandes dificuldades para filtrar informações on-line, distinguir fontes de alta qualidade de conteúdos duvidosos e identificar fake news ou golpes.
* **Falta de confiança na tomada de decisões:** Mesmo quando conseguem localizar informações digitais de saúde, o nível de confiança e segurança para avaliar a precisão do conteúdo e aplicar esses dados no cuidado diário permanece significativamente baixo.

### 0.5 Foco Excessivo no Modelo Biomédico e Escassez de Guias Práticos
* **Conteúdo centrado em doenças e tratamentos:** Os portais costumam focar excessivamente em um modelo curativo e biomédico (como campanhas de vacinação e gestão de morbidades crônicas), em vez de promover uma visão integral de envelhecimento ativo.
* **Lacunas em áreas críticas de cuidado:** Há pouca oferta de orientações práticas direcionadas ao suporte de familiares e cuidadores, além da sub-representação de temas como saúde mental e cuidados paliativos.

### 0.6 Homogeneização do Usuário e Exclusão Social
* **Desconsideração das diversidades regionais e de comorbidades:** A maioria das soluções digitais adota uma abordagem genérica baseada em recomendações universais, ignorando adaptações para idosos com diferentes graus de limitação funcional, comorbidades ou pertencentes a comunidades rurais e indígenas.
* **Dependência exclusiva do meio digital:** Ao focar a prestação de serviços e orientações quase exclusivamente em plataformas on-line ou aplicativos, acaba-se aprofundando a exclusão de idosos de menor renda e escolaridade que não possuem conectividade ou dispositivos adequados.

---

## 1. Introdução

### 1.1 Objetivo
Criar uma plataforma web acessível (`vitaleNext`) e um aplicativo mobile complementar (`vitaleflutter`) para auxiliar o público idoso e seus cuidadores/familiares a sinalizar sintomas de forma simples e intuitiva, oferecendo recomendações iniciais de bem-estar, indicação de especialidades médicas e apoio rápido ao contato de emergência.

### 1.2 Funções do Sistema
De acordo com as necessidades dos stakeholders, as funções essenciais do sistema compreendem:

| # | Função | Descrição | Plataforma |
| :---: | :--- | :--- | :---: |
| **1** | **Gestão de conta e contatos** | Cadastro, autenticação, edição de dados do usuário, histórico de triagens e CRUD de contatos de emergência. | Web & Mobile |
| **2** | **Sinalização de sintomas e indicação de especialistas** | Seleção intuitiva de sintomas por região corporal (mapa anatômico frente/costas ou lista acessível), gravidade e indicação automática de especialidades médicas. | Web & Mobile |
| **3** | **Recomendações para amenização de sintomas** | Exibição de orientações práticas de acordo com os sintomas e gravidade relatados, além de exercício interativo de respiração guiada. | Web & Mobile |
| **4** | **Contato com número de emergência** | Na Web e no Mobile: alerta de urgência, acesso ao SAMU 192 e contato principal. No Mobile, o app abre o discador e a pessoa confirma a ligação. | Web & Mobile |
| **5** | **Localização do paciente** | Localização em tempo real e envio de SMS em caso de sintomas graves são requisitos futuros; não fazem parte do fluxo implementado. | Planejado |

### 1.3 Rotas e Telas da Aplicação Web (`vitaleNext`)

| Rota | Tela | Descrição | Proteção |
| :--- | :--- | :--- | :---: |
| `/` | Redirecionamento Inicial | Envia para `/sintomas` se autenticado ou `/login` se anônimo. | Pública |
| `/login` | `TelaLogin` | Autenticação via Firebase Auth (E-mail/Senha) com layout bipartido acolhedor e link direto para cadastro. | Pública |
| `/cadastro` | `TelaCadastro` | Registro com validação Zod (dados pessoais, CPF opcional com dígitos verificadores e contato de emergência principal obrigatório). | Pública |
| `/sintomas` | `TelaSintomas` | Seleção por mapa anatômico interativo (frente/costas) ou lista de regiões, seleção de sintomas, intensidade e observações. | `ProtectedRoute` |
| `/recomendacoes/[id]` | `TelaRecomendacoes` | Resumo da avaliação, especialidades indicadas, técnicas guiadas (cartão interativo de respiração) e Alerta Crítico (SAMU 192 + contato principal). | `ProtectedRoute` |
| `/perfil` | `TelaPerfil` | Edição de dados pessoais, listagem das últimas 5 triagens realizadas e CRUD completo de contatos de emergência com modal de confirmação acessível. | `ProtectedRoute` |

### 1.4 Tecnologias e Arquitetura Utilizadas (Plataforma Web)
* **Frontend:** [Next.js 16](https://nextjs.org/) (App Router), React 19, TypeScript e Tailwind CSS v4 (tokens visuais extraídos do **Stitch MCP**: superfície quente `#fff8f5`, Teal clínico `#00685f` e Laranja de alerta `#a73a00`).
* **Backend & Persistência (BaaS):** [Firebase Authentication](https://firebase.google.com/docs/auth) (E-mail/Senha com tokens JWT) e [Cloud Firestore](https://firebase.google.com/docs/firestore) (banco NoSQL com modelo adaptado do MER).
* **Validação e Segurança:** [Zod](https://zod.dev/), sanitização contra XSS (`sanitizeText`), validação real de dígitos verificadores de CPF (`isValidCPF`) e [regras combinadas do Firebase](./vitaleflutter/firestore.rules) em conformidade com a LGPD.
* **Qualidade e Testes:** ESLint, TypeScript (`tsc --noEmit`) e suíte automatizada com `node:test` (`npm test`).
* **Escopo Mobile Complementar:** Flutter/Dart (`vitaleflutter`) para triagem, orientações, perfil compartilhado e abertura manual do discador; chamada automática e SMS/localização não estão implementados.

### 1.5 Diretrizes de Acessibilidade e UX Sênior (`RNF-01`)
1. **WCAG 2.1 AA:** Alto contraste entre texto (`#1e1b19`) e fundo (`#fff8f5`), estados de erro em `#ba1a1a` e foco por teclado `:focus-visible` com contorno de `3px`.
2. **Tipografia Acessível:** Tamanho base de `18px` no corpo da aplicação e cabeçalhos de `20px` a `42px`.
3. **Áreas de Toque:** Botões, checkboxes e links interativos com altura/área mínima de **`48x48px`** (chegando a `54px`–`60px` nas ações principais).
4. **Linguagem Humanizada e Acessibilidade Dinâmica:** Mensagens em linguagem simples, feedbacks com `role="status"`, `role="alert"` e `aria-live`, suporte a `Esc` no modal de confirmação (`AccessibleModal`) e respeito a `prefers-reduced-motion`.

---

## 2. Requisitos do Sistema

### 2.1 Requisitos Funcionais (RF)

| ID | Requisito | Descrição | Plataforma |
| :--- | :--- | :--- | :---: |
| **`RF-01`** | Gestão e Autenticação de Usuários | O sistema deve permitir o cadastro, login, edição de perfil e gerenciamento de contatos de emergência, validando dados essenciais no cadastro e edição. | Web e Mobile |
| **`RF-02`** | Sinalização e Triagem de Sintomas | O sistema deve permitir ao usuário selecionar sintomas de forma intuitiva, informar a gravidade e sugerir automaticamente especialidades médicas indicadas com base no relato. | Web e Mobile |
| **`RF-03`** | Recomendações de Técnicas | O sistema deve realizar recomendações de técnicas para amenização de sintomas de acordo com a gravidade identificada. | Web e Mobile |
| **`RF-04`** | Ligação para Contato de Emergência | Em caso de gravidade alta ou sintoma prioritário, oferecer acesso ao SAMU 192 e ao contato principal. No mobile, abrir o discador sem iniciar a chamada. | Web & Mobile |
| **`RF-05`** | Localizar Paciente | Requisito futuro: coletar localização em tempo real e enviá-la por SMS ao contato em caso de sintomas graves. | Planejado |

### 2.2 Requisitos Não Funcionais (RNF)

| ID | Categoria | Descrição |
| :--- | :--- | :--- |
| **`RNF-01`** | Usabilidade Sênior (UX/UI) | Interface alinhada à WCAG 2.1 AA, fontes ampliadas (mínimo 16px; 18px no corpo Web), alto contraste e áreas de toque mínimas de `48x48px`. |
| **`RNF-02`** | Desempenho e Disponibilidade | Carregamento ágil das rotas estáticas/parciais do Next.js sob conexões 3G/4G e alta disponibilidade via infraestrutura Firebase. |
| **`RNF-03`** | Segurança e Privacidade (LGPD) | Comunicação via HTTPS/TLS, senhas gerenciadas exclusivamente pelo Firebase Authentication (nunca gravadas no Firestore) e isolamento estrito de leitura/escrita por `request.auth.uid` em `firestore.rules`. |
| **`RNF-04`** | Compatibilidade Multiplataforma | Versão Web responsiva para navegadores modernos (Desktop e Mobile); aplicativo mobile compatível com Android 8.0+ e iOS 14+. |
| **`RNF-05`** | Suporte Offline e Notificações Push | Notificações locais no app mobile para lembretes de medicamentos mesmo sem conexão com a internet. |
| **`RNF-06`** | Escalabilidade e Manutenibilidade | Arquitetura desacoplada por serviços (`medicalService.ts`, `AuthContext.tsx`, `validation.ts`) e coleções NoSQL estruturadas para crescimento concorrente. |

---

## 3. Arquitetura de Dados e Diagramas do Sistema

### 3.1 Coleções no Cloud Firestore (Web e Mobile)

1. **`users/{uid}`:** `nome`, `email`, `idade?`, `cpf?`, `cep?`, `data_cadastro`, `ultima_atualizacao`, `contatos_emergencia` (`[{ id, nome, telefone, parentesco, principal }]`).
2. **`especialidades/{id}`:** `id`, `nome`, `descricao`.
3. **`sintomas/{id}`:** `id`, `especialidade_id`, `nome`, `descricao`, `regiao_corporal`, `area_vital`.
4. **`recomendacoes/{id}`:** `id`, `sintoma_id`, `gravidade_alvo`, `titulo`, `descricao`, `tipo`.
5. **`avaliacoes_sintomas/{id}`:** `id`, `usuario_id`, `data_hora`, `sintomas_selecionados`, `gravidade_geral`, `emergencia_acionada`, `observacoes`.
6. **`users/{uid}/assessments/{assessmentId}`:** caminho legado de avaliações geradas por versões anteriores do Flutter; novas avaliações usam `avaliacoes_sintomas`.

#### Compartilhamento entre Web e Mobile

A Vitale-Web e o aplicativo Flutter usam o mesmo projeto Firebase (`vitale-b5e74`) e o mesmo Firebase Authentication. O documento `users/{uid}`, os catálogos clínicos e a coleção `avaliacoes_sintomas` são compartilhados; o Flutter grava os mesmos campos da Web, enquanto a senha permanece somente no Firebase Authentication.

As regras do Cloud Firestore são globais ao projeto, não separadas por aplicativo. A versão combinada de referência local está em [`vitaleflutter/firestore.rules`](./vitaleflutter/firestore.rules): ela preserva as permissões da Web e o acesso restrito ao caminho legado de avaliações mobile. Publicar esse arquivo substitui todas as regras atualmente ativas no projeto; revise o conjunto combinado antes do deploy e não publique regras exclusivas de uma das plataformas.

### 3.2 Diagrama de Entidades (Cloud Firestore)

```mermaid
erDiagram
    USERS {
        string uid PK
        string nome
        string email
        number idade
        string cpf
        string cep
        timestamp data_cadastro
        timestamp ultima_atualizacao
        array contatos_emergencia
    }

    ESPECIALIDADES {
        string id PK
        string nome
        string descricao
    }

    SINTOMAS {
        string id PK
        string especialidade_id FK
        string nome
        string descricao
        string regiao_corporal
        boolean area_vital
    }

    RECOMENDACOES {
        string id PK
        string sintoma_id FK
        string gravidade_alvo
        string titulo
        string descricao
        string tipo
    }

    AVALIACOES_SINTOMAS {
        string id PK
        string usuario_id FK
        timestamp data_hora
        array sintomas_selecionados
        string gravidade_geral
        boolean emergencia_acionada
        string observacoes
    }

    USERS ||--o{ AVALIACOES_SINTOMAS : realiza
    ESPECIALIDADES ||--o{ SINTOMAS : classifica
    SINTOMAS ||--o{ RECOMENDACOES : orienta
```

### 3.3 Diagrama de Casos de Uso e Fluxo de Navegação

```mermaid
flowchart LR
    Usuario((Usuário Idoso))
    Contato((Contato de Emergência))

    subgraph Vitale [Sistema Vitale]
        UC1([RF-01: Realizar Cadastro e Login])
        UC2([RF-01: Gerenciar Perfil, Histórico e Contatos])
        UC3([RF-02: Sinalizar Sintomas])
        UC4([RF-02: Indicar Especialidades Médicas])
        UC5([RF-03: Exibir Recomendações de Amenização])
        UC6([RF-04: Acionar Contato / SAMU 192])
        UC7([RF-05: Enviar Localização via SMS - Mobile])
    end

    Usuario --> UC1
    Usuario --> UC2
    Usuario --> UC3
    UC3 -.->|include| UC4
    UC3 -.->|include| UC5
    UC3 -.->|extend: se grave ou área vital| UC6
    UC3 -.->|extend: se grave no mobile| UC7
    UC6 --> Contato
    UC7 --> Contato
```

```mermaid
flowchart TB
    Root["/ (Redirecionamento)"] --> Login["/login (TelaLogin)"]
    Root --> Sintomas["/sintomas (TelaSintomas)"]
    Login -->|Não possui conta| Cadastro["/cadastro (TelaCadastro)"]
    Cadastro -->|Cadastro concluído| Sintomas
    Login -->|Autenticado| Sintomas
    Sintomas -->|Meu Perfil| Perfil["/perfil (TelaPerfil)"]
    Perfil -->|Voltar / Ver triagem| Sintomas
    Perfil -->|Abrir histórico| Recomendacoes["/recomendacoes/[id]"]
    Sintomas -->|Concluir triagem| Recomendacoes
    Recomendacoes -->|Nova triagem| Sintomas
    Sintomas -->|Sair| Login
```

---

## 4. Relatório de Testes - Web

| Campo | Informação |
| :--- | :--- |
| **Nome do Site / Sistema:** | Vitale (`vitaleNext`) |
| **URL / Ambiente Testado:** | Ambiente Local (`http://localhost:3099` — Build de Produção Next.js 16.4.6 + Suíte Automatizada `npm test` + `eslint` + `tsc --noEmit`) |
| **Versão / Build:** | 1.0 Web |
| **Data da Execução:** | 03/12/2026 |
| **Responsável pelos Testes:** | Thayssa Maneo (execução manual inicial) e Agente de Testes (correções, revalidação e testes automatizados) |
| **Navegadores Testados:** | Chrome, Edge (testes manuais iniciais) e verificação HTTP/estática automatizada |
| **Dispositivos / Resoluções:** | Desktop e Mobile |

### 4.1 Resumo Executivo
* **Parecer Geral:** `[ ] Aprovado` | `[x] Aprovado com Ressalvas` | `[ ] Reprovado`
* **Objetivo:** Validar as funcionalidades principais, responsividade, integridade dos dados, correção dos bugs identificados (`BUG-01` a `BUG-04`), acessibilidade sênior (`RNF-01`) e requisitos de segurança (`SEC-01` a `SEC-06`) antes da publicação em produção.
* **Síntese da Validação:** Após as correções no código-fonte, os **14 testes automatizados** (`npm test`), a análise estática (`npm run lint` e `npx tsc --noEmit`), o build de produção (`npm run build`) e as sondagens HTTP de todas as rotas passaram sem falhas. A ressalva refere-se exclusivamente à necessidade de configurar credenciais ativas do projeto Firebase no `.env.local` e publicar o `firestore.rules` (uma sondagem remota contra `vitale-b5e74` com o `.env.local` atual retornou `auth/api-key-not-valid` / `PERMISSION_DENIED`).

### 4.2 Escopo dos Testes
* **Módulos Incluídos:**
  * Autenticação (`/login`, `/cadastro`, `ProtectedRoute` e Logout)
  * Painel Inicial e Triagem (`/sintomas`, `AnatomicalMap` e `avaliacaoSintomasSchema`)
  * Recomendações e Alerta Crítico (`/recomendacoes/[id]` e `BreathingExerciseCard`)
  * Perfil, Histórico de Triagens e Contatos de Emergência (`/perfil` e `AccessibleModal`)
  * Responsividade, Acessibilidade (`RNF-01`) e Segurança (`SEC-01` a `SEC-06` + `firestore.rules`)
* **Fora do Escopo:**
  * Fluxos mobile além dos testes unitários locais do Flutter; a chamada automática e o envio de localização por SMS não estão implementados.
  * Testes de carga/estresse em produção e integrações externas com Google Maps API.

---

### 4.3 Matriz de Execução de Casos de Teste

#### Testes Funcionais

| ID | Módulo / Página | Cenário de Teste | Resultado Esperado | Resultado Obtido | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **`CT-01`** | Login (`/login`) | Acessar com credenciais válidas | Redirecionar para `/sintomas` e exibir o nome do usuário no cabeçalho | Validado em execução manual inicial e via `loginSchema` em `npm test`. | **Pass** |
| **`CT-02`** | Login (`/login`) | Acessar com e-mail ou senha inválidos | Bloquear acesso e exibir mensagem de erro clara | O sistema bloqueou o acesso exibindo alerta claro; validado também por `loginSchema`. | **Pass** |
| **`CT-03`** | Cadastro (`/cadastro`) | Preencher formulário válido (com contato principal) e salvar | Validar dados, registrar no banco e redirecionar para `/sintomas` | Cadastro e redirecionamento validados; `cadastroSchema` validado em `npm test`. | **Pass** |
| **`CT-04`** | Tela "Meu Perfil" (`/perfil`) | Listagem das últimas triagens realizadas | Exibir até 5 triagens mais recentes ordenadas da mais recente para a mais antiga, ou informar lista vazia | **Corrigido (`BUG-01`):** removida consulta com índice composto em `fetchUserEvaluationHistory`, aplicada ordenação em memória e adicionados estados de carregamento/erro/data no `/perfil`. Validado em `npm test`. | **Pass** |
| **`CT-05`** | Edição (`/perfil`) | Alterar dados pessoais existentes (incluindo limpeza de campo opcional `idade`) | Atualizar informações no banco e refletir na tela | **Corrigido (`BUG-02`):** `updateProfileData` passou a usar `deleteField()` ao limpar `idade`, tratar ausência prévia do documento no Firestore (`setDoc`) e traduzir erros. Validado via `perfilDadosSchema` e auditoria em `npm test`. | **Pass** |
| **`CT-06`** | Triagem -> Recomendações (`/sintomas` -> `/recomendacoes/[id]`) | Concluir triagem e exibir recomendações compatíveis | Persistir avaliação, redirecionar para `/recomendacoes/[id]` e exibir especialidades e técnicas | **Corrigido (`BUG-03`):** `createSymptomEvaluation` remove campos `undefined` antes do `addDoc`; `RecomendacoesContent` protege leitura de gravidade e resolve especialidades/recomendações. Build (`next build`), rota HTTP 200 e lógica validados. | **Pass** |
| **`CT-07`** | Contatos de Emergência (`/perfil`) | CRUD completo de contatos (adicionar, editar, definir principal e excluir com modal) | Garantir existência de contato principal único e confirmação acessível antes de excluir | Lógica de normalização e validação (`contatoEmergenciaSchema` + `AccessibleModal` com `Esc`) validadas em `npm test`. | **Pass** |
| **`CT-08`** | Triagem Crítica (`/recomendacoes/[id]`) | Selecionar sintoma de área vital (`area_vital: true`) ou gravidade `grave` | Sinalizar `emergencia_acionada`, exibir Alerta Crítico (SAMU 192 + Contato Principal) e especialidades corretas | Resolução de especialidades (`Cardiologia`, `Pneumologia`) e recomendações de urgência validadas em `npm test` + presença do bloco `tel:192` e `role="alert"`. | **Pass** |
| **`CT-09`** | Validação de Triagem (`/sintomas`) | Tentar concluir triagem sem sintomas selecionados ou sem gravidade | Bloquear envio e exibir alerta acessível (`role="alert"`) | `avaliacaoSintomasSchema` rejeita corretamente listas vazias ou ausência de gravidade (`npm test`). | **Pass** |
| **`CT-10`** | Nova Triagem (`/recomendacoes/[id]` -> `/sintomas`) | Clicar em *"Iniciar Nova Triagem"*, selecionar novos sintomas/gravidade e concluir nova análise | Retornar para `/sintomas` com formulário limpo e botão habilitado para prosseguir a uma nova página de recomendações | **Corrigido (`BUG-04`):** adicionado `finally { setEnviando(false); }` em `handleConcluirTriagem` e reset automático via `triagemConcluidaRef` ao retornar para `/sintomas` sob `cacheComponents`. Validado em `npm test` e `npm run build`. | **Pass** |

#### Interface, Usabilidade e Responsividade

| ID | Critério Avaliado | Descrição da Verificação | Observações | Status |
| :--- | :--- | :--- | :--- | :---: |
| **`UI-01`** | Layout Desktop | Alinhamento de cards, listas, fontes, cores e contrastes | Elementos corretamente alinhados conforme tokens do Design System. | **Pass** |
| **`UI-02`** | Layout Mobile | Adaptação de menus, formulários e cards sem quebra horizontal | Elementos corretamente alinhados em viewport mobile. | **Pass** |
| **`UI-03`** | Navegação e Links | Funcionamento de menus, botões "Voltar/Cancelar" e ausência de erro 404 | Verificado em auditoria automatizada de todos os `<Link href>` internos e resposta HTTP 200 de todas as rotas válidas (e 404 para rota inexistente). | **Pass** |
| **`UI-04`** | Feedback ao Usuário | Exibição clara de alertas de sucesso, erro e campos obrigatórios | Alertas visuais com `role="alert"` / `role="status"` e mensagens de erro traduzidas para o Firestore/Auth. | **Pass** |
| **`UI-05`** | Acessibilidade Sênior (`RNF-01`) | Fontes ampliadas, alvos de toque `>= 48px`, `:focus-visible`, ARIA e movimento reduzido | Validado em `npm test`: base `18px` em `globals.css`, contorno `3px`, `prefers-reduced-motion`, `role="checkbox"`, `role="radiogroup"`, `role="dialog"` (`Esc`) e `aria-live` no `BreathingExerciseCard`. | **Pass** |

#### Segurança, Validação de Dados e Build

| ID | Verificação | Procedimento de Teste | Resultado Esperado | Status |
| :--- | :--- | :--- | :--- | :---: |
| **`SEC-01`** | Controle de Acesso | Tentar acessar rotas internas (`/sintomas`, `/perfil`, `/recomendacoes/[id]`) sem autenticação | Bloquear acesso com `<ProtectedRoute>` e redirecionar para `/login` | **Pass** |
| **`SEC-02`** | Validação de Campos | Enviar formulários vazios ou com formatos inválidos (e-mail, idade, CEP, telefone e CPF) | Impedir envio no front-end (Zod) e validar estrutura no back-end (`firestore.rules`); adicionado validador real de dígitos verificadores do CPF (`isValidCPF`). | **Pass** |
| **`SEC-03`** | Proteção XSS | Inserir payloads `<script>alert(1)</script>`, `<img src=x onerror=alert(1)>`, `javascript:` e `vbscript:` em campos de texto | `sanitizeText` remove tags/esquemas/handlers perigosos; React escapa toda interpolação JSX; zero uso de `dangerouslySetInnerHTML` ou `eval`. | **Pass** |
| **`SEC-04`** | Injeção (NoSQL / Cloud Firestore) | Inserir payloads `' OR '1'='1`, `admin'--` e `'; DROP TABLE users;--` em login, cadastro e campos livres | Aplicação usa Cloud Firestore NoSQL via Firebase SDK (sem engine SQL/PDO); e-mails inválidos são barrados pelo Zod e textos livres são tratados como strings literais sem execução. | **Pass** |
| **`SEC-05`** | Proteção CSRF | Auditar rotas e mecanismo de autenticação em mutações | Ausência de rotas `/api` ou Server Actions baseadas em cookies; mutações exigem token JWT do Firebase Authentication validado pelas regras do Firestore. | **Pass** |
| **`SEC-06`** | Dados Sensíveis (LGPD) | Auditar armazenamento de senhas, proteção de documentos e `firestore.rules` | Senhas nunca são gravadas no Firestore (hash gerenciado pelo Firebase Auth); na Web, `users/{uid}` e `avaliacoes_sintomas` são restritos ao titular (`request.auth.uid`), `delete` bloqueado em `users`, catálogo somente leitura e bloqueio padrão para demais caminhos. A regra combinada também restringe `users/{uid}/assessments/{assessmentId}` ao titular; esse caminho mobile não foi coberto nesta execução de testes Web. | **Pass** |
| **`BUILD-01`** | Qualidade & Build de Produção | Executar `npm test`, `npm run lint`, `npx tsc --noEmit`, `npm run build` e sondagem HTTP | 14/14 testes passaram, 0 erros de ESLint/TypeScript, build Next.js 16.4.6 concluído e todas as rotas retornaram HTTP 200. | **Pass** |

---

### 4.4 Registro de Bugs e Não Conformidades

| ID Bug | Caso Relacionado | Título / Descrição do Problema | Passos para Reproduzir | Severidade | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **`BUG-01`** | `CT-04` | Histórico de triagens em `/perfil` não era exibido (consulta exigia índice composto ausente no Firestore e silenciava o erro retornando lista vazia). | 1. Concluir uma triagem; 2. Abrir `/perfil`; 3. Observar a seção "Últimas Triagens". | Média | **Corrigido** |
| **`BUG-02`** | `CT-05` | Erro ao salvar alterações de perfil no banco (falha caso `users/{uid}` não existisse previamente e impossibilidade de limpar o campo opcional `idade`). | 1. Abrir formulário `/perfil`; 2. Alterar ou limpar um campo opcional; 3. Clicar em "Salvar dados pessoais". | Alta | **Corrigido** |
| **`BUG-03`** | `CT-06` | Erro ao tentar prosseguir da triagem para a página de recomendações (risco de envio de campos `undefined` ao `addDoc` do Firestore e ausência de fallback de exibição). | 1. Abrir `/sintomas`; 2. Selecionar sintomas e gravidade; 3. Clicar em "Concluir e ver recomendações". | Alta | **Corrigido** |
| **`BUG-04`** | `CT-10` | Botão *"Concluir e ver recomendações"* permanecia desabilitado após retornar de `/recomendacoes/[id]` via *"Iniciar Nova Triagem"* (`enviando` ficava preso em `true` com `cacheComponents: true`). | 1. Concluir uma triagem em `/sintomas`; 2. Na tela `/recomendacoes/[id]`, clicar em "Iniciar Nova Triagem"; 3. Preencher nova triagem e tentar clicar em "Concluir e ver recomendações". | Alta | **Corrigido** |

> **Legenda de Severidade:**
> * **Crítica:** Impede o uso do sistema, causa perda de dados ou falha grave de segurança.
> * **Alta:** Funcionalidade principal comprometida, sem alternativa simples de contorno.
> * **Média:** Falha parcial que afeta a experiência, mas permite continuar usando o sistema.
> * **Baixa:** Ajuste visual, ortográfico ou melhoria estética pontual.

---

### 4.5 Recomendações e Observações Técnicas

1. **Credenciais e regras Firebase em Produção (`.env.local`):** Em sondagem ao projeto remoto `vitale-b5e74` utilizando as variáveis locais atuais, o Firebase retornou `auth/api-key-not-valid` e `PERMISSION_DENIED`. Antes da publicação ou testes E2E em produção, configure chaves Web válidas em `.env.local`. Como Web e Mobile compartilham o projeto, publique somente um conjunto combinado de regras que preserve os caminhos da Web e, se necessário, o acesso ao caminho legado `users/{uid}/assessments/{assessmentId}`. As novas avaliações mobile usam `avaliacoes_sintomas`. A referência combinada está em [`vitaleflutter/firestore.rules`](./vitaleflutter/firestore.rules); o deploy (`firebase deploy --only firestore:rules --project vitale-b5e74`) substitui todas as regras ativas.
2. **Carga do Catálogo Clínico:** Após configurar o projeto Firebase ativo, execute `npm run seed` (com regras temporárias ou Firebase Admin SDK) para popular `especialidades`, `sintomas` e `recomendacoes`, garantindo que a aplicação não dependa apenas do fallback em memória (`seedData.ts`).
3. **Ponto de Melhoria UX (`AnatomicalMap`):** O mapa anatômico interativo (`AnatomicalMap.tsx`) contempla pontos clicáveis para quase todas as regiões, exceto `olhos_ouvidos` (disponível hoje apenas na lista lateral de regiões). Recomenda-se adicionar o hotspot de olhos/ouvidos na cabeça em uma próxima iteração.
4. **Conformidade LGPD (`cpf`):** Como o campo `cpf` é opcional e não é utilizado na tela `/perfil`, recomenda-se avaliar se sua persistência no documento `users/{uid}` é estritamente necessária ou se deve ser mascarada/armazenada apenas quando exigida por integração clínica futura.

### 4.6 IA nos testes

**Prompt de testes:**
"Com base no readme anexado, analise o projeto e os resultados obtidos nos testes realizados (presente no readme) e corrija-os atualizando o readme. Além disso atue como um agente de testes e execute os testes restantes e outros que julgar válidos, valide os resultados atualizando o readme. Me forneça previamente os testes a serem realizados e correções para aprovação. No fim, me forneça o arquivo readme e atualize o código do projeto."

---

## 5. Relatório de Testes - Mobile

| Campo | Informação |
| :--- | :--- |
| **Nome do Site / Sistema:** | Vitale (`vitaleFlutter`) |
| **URL / Ambiente Testado:** | Ambiente Local (Flutter 3.47.5 / Dart 3.13.4 — `flutter analyze` + Suíte Automatizada `flutter test` com 39 testes) |
| **Versão / Build:** | 1.0 Mobile |
| **Data da Execução:** | 10/12/2026 |
| **Responsável pelos Testes:** | Thayssa Maneo, Maria Eduarda Corrêa Duarte (execução manual inicial) e Agente de Testes (análise, correções e suíte automatizada) |
| **Dispositivos / Resoluções:** | Mobile (simulação responsiva `360x640` com escala de fonte `1.3x` e `800x1280` em `WidgetTester`; sem emulador Android conectado) |

### 5.1 Resumo Executivo
* **Parecer Geral:** `[ ] Aprovado` | `[x] Aprovado com Ressalvas` | `[ ] Reprovado`
* **Objetivo:** Validar as funcionalidades principais do aplicativo Flutter (`vitaleflutter`), paridade de dados e catálogo com a plataforma Web, responsividade, acessibilidade sênior (`RNF-01`), segurança/LGPD (`SEC-01` a `SEC-06`) e estabilidade de análise estática e testes.
* **Síntese da Validação:** Após as correções no código-fonte (`FIX-01` a `FIX-05`), a análise estática (`flutter analyze`) retornou **0 problemas** e todos os **39 testes automatizados** (`flutter test` — 22 existentes + 17 novos testes de rotas, tema, discador, paridade de catálogo, responsividade e segurança) **passaram sem falhas**. As ressalvas referem-se à ausência de emulador/dispositivo Android conectado no ambiente local (o build `flutter build apk --debug` também não concluiu devido a licenças Android pendentes/trava no Gradle `assembleDebug`), à ausência de configuração iOS (`RNF-04`) e ao fato de notificações locais offline (`RNF-05`) e localização/SMS (`RF-05`) não estarem implementados.

### 5.2 Escopo dos Testes
* **Módulos Incluídos:**
  * Autenticação, Cadastro e Guardas de Rota (`LoginScreen`, `RegistrationScreen`, `AuthController`, `RegistrationController`, `AppRoutes`)
  * Painel Inicial e Triagem (`SymptomSelectionScreen`, `SymptomSelectionController`, `BodyDiagram`, `SymptomArea`, `ClinicalCatalog.seed`)
  * Recomendações, Respiração Guiada e Discador (`RecommendationsScreen`, `BreathingExerciseCard`, `ClinicalGuidanceService`, `EmergencyCallController`)
  * Perfil, Histórico de Triagens e Contatos de Emergência (`ProfileScreen`, `UserProfileRepository`, `AssessmentRepository`, `PatientProfile`)
  * Responsividade, Acessibilidade (`VitaleTheme`, `RNF-01`) e Segurança (`SEC-01` a `SEC-06` + `vitaleflutter/firestore.rules` + `AndroidManifest.xml`)
* **Fora do Escopo:**
  * Execução E2E em emulador/dispositivo físico Android e testes em iOS (pasta `ios/` inexistente e `DefaultFirebaseOptions` configurado apenas para Android).
  * Localização GPS/SMS (`RF-05`) e notificações locais offline (`RNF-05`), não implementados no código atual.

---

### 5.3 Matriz de Execução de Casos de Teste

#### Testes Funcionais

| ID | Módulo / Página | Cenário de Teste | Resultado Esperado | Resultado Obtido | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **`CT-01`** | Login (`LoginScreen`) | Acessar com credenciais válidas | Redirecionar para `AppRoutes.symptoms` (`SymptomSelectionScreen`) com `PatientProfile` carregado | Lógica de `AppRoutes` e `AuthController` validada; cobertura de fluxo de autenticação e restauração de sessão verificada em `flutter test`. | **Pass** |
| **`CT-02`** | Login (`LoginScreen`) | Acessar com e-mail ou senha inválidos | Bloquear acesso e exibir mensagem de erro clara | `RegistrationController.validateEmail` rejeita e-mails malformados e `authErrorMessage` traduz códigos do Firebase (`invalid-credential`, `weak-password`, `network-request-failed`) em `flutter test`. | **Pass** |
| **`CT-03`** | Cadastro (`RegistrationScreen`) | Preencher formulário válido (com contato principal) e salvar | Validar dados, registrar no banco no formato compartilhado Web e redirecionar | `RegistrationController` valida campos obrigatórios, idade, CPF real, CEP e gera `PatientProfile` no formato `contatos_emergencia` (`flutter test`). | **Pass** |
| **`CT-04`** | Tela "Meu Perfil" (`ProfileScreen`) | Listagem das últimas triagens realizadas | Exibir até 5 triagens mais recentes ordenadas da mais recente para a mais antiga sem exigir índice composto | `AssessmentRepository.fetchRecent` não combina `where` + `orderBy`; `TriageResult.fromFirestore` e ordenação decrescente validados em `flutter test`. | **Pass** |
| **`CT-05`** | Edição (`ProfileScreen`) | Alterar dados pessoais existentes (incluindo limpeza de campos opcionais `idade`/`cep`) e cancelar/voltar | Atualizar informações no banco, restaurar campos ao cancelar e devolver perfil atualizado ao voltar | **Corrigido (`BUG-M02`):** `UserProfileRepository.updatePersonalDetails` trata ausência prévia do documento e remove `cep` vazio com `FieldValue.delete()`; `ProfileScreen` usa `PopScope<PatientProfile>` e restaura controladores ao cancelar. | **Pass** |
| **`CT-06`** | Triagem -> Recomendações (`SymptomSelectionScreen` -> `RecommendationsScreen`) | Concluir triagem e exibir especialidades e recomendações compatíveis (incluindo abdômen detalhado) | Persistir avaliação em `avaliacoes_sintomas` e exibir especialidades e técnicas | **Corrigido (`BUG-M03`):** `SymptomArea`, `BodyDiagram` e `ClinicalCatalog.seed` alinhados às **11 regiões da Web** (`estomago`, `abdomen_central`, `baixo_ventre`). Validado em `flutter test`. | **Pass** |
| **`CT-07`** | Contatos de Emergência (`ProfileScreen`) | CRUD completo de contatos (adicionar, editar, definir principal e remover com confirmação) | Garantir existência de contato principal único e confirmação antes de excluir | `UserProfileRepository.saveEmergencyContacts` normaliza contato principal único e trata ausência prévia de documento; leitura de múltiplos contatos validada em `flutter test`. | **Pass** |
| **`CT-08`** | Triagem Crítica (`RecommendationsScreen`) | Selecionar sintoma de área vital (`area_vital: true`) ou gravidade `grave` | Sinalizar `emergencia_acionada`, exibir alerta SAMU 192 e abrir discador sem iniciar chamada automática | **Corrigido (`BUG-M01`):** adicionado `<intent>` `ACTION_DIAL` com `scheme="tel"` em `AndroidManifest.xml`; `EmergencyCallController.openDialer` validado com mock para `tel:192` e telefone formatado (`flutter test`). | **Pass** |
| **`CT-09`** | Validação de Triagem (`SymptomSelectionScreen`) | Tentar avançar sem região ou concluir triagem sem sintomas/gravidade | Bloquear envio e manter estado consistente | `SymptomSelectionController` e regras da tela validam seleção mínima de região, sintoma e intensidade (`flutter test`). | **Pass** |
| **`CT-10`** | Nova Triagem (`RecommendationsScreen` -> `SymptomSelectionScreen`) | Tocar em *"Iniciar uma nova triagem"*, limpar escolhas e iniciar nova análise | Limpar seleções anteriores e reiniciar tela de triagem | `SymptomSelectionController.clear()` e navegação `pushNamedAndRemoveUntil(AppRoutes.symptoms, ...)` validados. | **Pass** |

#### Interface, Usabilidade e Responsividade

| ID | Critério Avaliado | Descrição da Verificação | Observações | Status |
| :--- | :--- | :--- | :--- | :---: |
| **`UI-01`** | Layout Smartphone e Tablet (`360x640` / `800x1280`) | Adaptação de cabeçalho, diagrama corporal e cards com fonte ampliada (`1.3x`) sem quebra ou erro de layout | **Corrigido (`BUG-M04`):** `OutlinedButton` de `BreathingExerciseCard` causava `BoxConstraints forces an infinite width` dentro de `Row` sob `VitaleTheme.light`. Corrigido e validado sem exceções em `flutter test`. | **Pass** |
| **`UI-02`** | Layout Mobile e `BodyDiagram` | Encaixe do diagrama corporal frente/costas e resposta aos toques das 11 regiões | Toques nas regiões frontais (`peito`, `estomago`, `abdomen_central`, `baixo_ventre`) e traseiras (`costas`) validados em `flutter test`. | **Pass** |
| **`UI-03`** | Navegação e Rotas | Funcionamento de `AppRoutes`, `TutorialFooterButton` e `PopScope` | Todas as rotas válidas e bloqueios de argumentos ausentes validados em `flutter test`. | **Pass** |
| **`UI-04`** | Feedback ao Usuário | Mensagens claras em português na `TutorialScreen`, erros de Auth e estados de pausa/retomada | `TutorialScreen`, `authErrorMessage` e `BreathingExerciseCard` validados em `flutter test`. | **Pass** |
| **`UI-05`** | Acessibilidade Sênior (`RNF-01`) | Fontes ampliadas (`>= 16px`, corpo `18px`), alvos `>= 48px`, `Semantics` e movimento reduzido | **Corrigido (`BUG-M05`):** `BreathingExerciseCard` passou a respeitar `MediaQuery.disableAnimationsOf(context)` e `Semantics(liveRegion: true)`. Tema e rótulos semânticos validados em `flutter test`. | **Pass** |

#### Segurança, Validação de Dados e Build

| ID | Verificação | Procedimento de Teste | Resultado Esperado | Status |
| :--- | :--- | :--- | :--- | :---: |
| **`SEC-01`** | Controle de Acesso | Auditar `AppRoutes` e exigência de sessão nos repositórios | Impedir abertura de `/symptoms`, `/recommendations` e `/profile` sem argumentos tipados e exigir `currentUser` nos repositórios | **Pass** |
| **`SEC-02`** | Validação de Campos | Enviar e-mails inválidos, senhas curtas, CPF inválido, CEP e telefone inválidos | `RegistrationController` bloqueia entradas inválidas e valida dígitos verificadores do CPF (`flutter test`) | **Pass** |
| **`SEC-03`** | Proteção XSS | Auditar ausência de sinks HTML/JS e testar payloads `<script>` em observações | Ausência de `eval`/WebView/HTML sinks em `lib/`; strings renderizadas nativamente e preservadas como texto literal (`flutter test`) | **Pass** |
| **`SEC-04`** | Injeção (NoSQL / Cloud Firestore) | Testar payloads SQL em e-mail e auditar drivers em `lib/` | Payloads rejeitados em e-mail; ausência de drivers SQL (`sqflite`/`postgres`/`mysql1`) e uso exclusivo do SDK Firestore (`flutter test`) | **Pass** |
| **`SEC-05`** | Proteção CSRF | Auditar mecanismo de autenticação e comunicação | Comunicação exclusiva via Firebase Auth (JWT) e SDK Cloud Firestore, sem endpoints HTTP/cookies próprios | **Pass** |
| **`SEC-06`** | Dados Sensíveis (LGPD) | Auditar `PatientProfile.toFirestore()` e `vitaleflutter/firestore.rules` | Senha nunca é gravada no Firestore; regras combinadas isolam `users/{uid}`, `users/{uid}/assessments/{assessmentId}` e `avaliacoes_sintomas` ao titular (`flutter test`) | **Pass** |
| **`BUILD-01`** | Qualidade & Build | Executar `flutter pub get`, `flutter analyze`, `flutter test` e tentar `flutter build apk --debug` | **Parcial (`BUG-M06` corrigido parcialmente):** ajustado `sdk: ^3.13.0` em `pubspec.yaml` e regenerado `pubspec.lock`; `flutter analyze` (0 erros) e **39/39 testes** em `flutter test` passaram. `flutter build apk --debug` não concluiu no ambiente local (licenças Android pendentes / trava no Gradle `assembleDebug`). | **Pass (com ressalva)** |

---

### 5.4 Registro de Bugs e Não Conformidades

| ID Bug | Caso Relacionado | Título / Descrição do Problema | Passos para Reproduzir | Severidade | Status |
| :--- | :--- | :--- | :--- | :---: | :---: |
| **`BUG-M01`** | `CT-08` | `AndroidManifest.xml` não declarava `<queries>` para `ACTION_DIAL` com esquema `tel:`, bloqueando abertura do discador no Android 11+. | 1. Abrir `RecommendationsScreen`; 2. Tocar em "Ligar 192" ou no contato de emergência no Android 11+. | Alta | **Corrigido** |
| **`BUG-M02`** | `CT-05` / `CT-07` | `UserProfileRepository` usava `.update()` sem tratar ausência prévia de documento e `ProfileScreen` não devolvia `_profile` no voltar nativo do Android nem restaurava campos ao cancelar edição. | 1. Abrir `ProfileScreen`; 2. Editar ou cancelar edição, ou voltar pelo botão físico do Android. | Alta | **Corrigido** |
| **`BUG-M03`** | `CT-06` | Catálogo mobile (`SymptomArea` / `BodyDiagram` / `ClinicalCatalog.seed`) possuía 9 regiões em vez das 11 regiões da Web, ocultando `abdomen_central` e `baixo_ventre`. | 1. Abrir `SymptomSelectionScreen`; 2. Tentar selecionar sintomas abdominais detalhados sincronizados da Web. | Alta | **Corrigido** |
| **`BUG-M04`** | `UI-01` | `OutlinedButton` de `BreathingExerciseCard` herdava `Size.fromHeight(52)` (`width = Infinity`) de `VitaleTheme.light` dentro de `Row`, gerando exceção `BoxConstraints forces an infinite width`. | 1. Renderizar `BreathingExerciseCard` sob `VitaleTheme.light` (ex.: `RecommendationsScreen` sem emergência). | Crítica | **Corrigido** |
| **`BUG-M05`** | `UI-05` | `BreathingExerciseCard` não respeitava `MediaQuery.disableAnimationsOf(context)` nem anunciava mudanças de fase via `Semantics(liveRegion: true)`. | 1. Ativar "Remover animações" ou leitor de tela no dispositivo; 2. Abrir `BreathingExerciseCard`. | Média | **Corrigido** |
| **`BUG-M06`** | `BUILD-01` | `pubspec.yaml` exigia `sdk: ^3.14.0` (incompatível com Dart 3.13.4 local) e `pubspec.lock` estava corrompido com JSON mínimo, impedindo `flutter analyze` e `flutter test`. | 1. Executar `flutter test` em `vitaleflutter/` com Flutter 3.47.5. | Alta | **Corrigido** |

> **Legenda de Severidade:**
> * **Crítica:** Impede o uso do sistema, causa perda de dados ou falha grave de segurança.
> * **Alta:** Funcionalidade principal comprometida, sem alternativa simples de contorno.
> * **Média:** Falha parcial que afeta a experiência, mas permite continuar usando o sistema.
> * **Baixa:** Ajuste visual, ortográfico ou melhoria estética pontual.

---

### 5.5 Recomendações e Observações Técnicas

1. **Execução em Emulador / Dispositivo Android e Build APK:** No ambiente testado não havia emulador Android configurado (`flutter emulators` vazio) e `flutter doctor` indicou licenças Android pendentes. Antes da entrega de release, execute `flutter doctor --android-licenses`, crie/conecte um AVD Android e valide `flutter build apk --debug` e os fluxos E2E com Firebase ativo.
2. **Escopo iOS (`RNF-04`) e Recursos Futuros (`RNF-05` / `RF-05`):** A pasta `ios/` e as opções iOS em `firebase_options.dart` ainda não foram geradas; notificações locais offline (`RNF-05`) e envio de localização/SMS (`RF-05`) continuam fora da implementação atual.
3. **Publicação de Regras Combinadas:** Ao atualizar regras do Firestore no projeto compartilhado `vitale-b5e74`, utilize sempre [`vitaleflutter/firestore.rules`](./vitaleflutter/firestore.rules) para preservar simultaneamente Web e Mobile.

---

## 6. Como Executar Localmente

### 6.1 Pré-requisitos
* **Web (`vitaleNext`):** Node.js 20+ (testado em Node.js v26.5.0) e npm
* **Mobile (`vitaleflutter`):** Flutter 3.47.5+ (Dart 3.13+) e Android SDK / emulador Android (para execução em dispositivo)

### 6.2 Variáveis de Ambiente (`vitaleNext`)
Crie ou ajuste o arquivo `.env.local` na raiz de `vitaleNext` com as credenciais válidas do seu projeto Firebase:

```env
NEXT_PUBLIC_FIREBASE_API_KEY=sua-api-key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=seu-projeto.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=seu-projeto-id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=seu-projeto.firebasestorage.app
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=seu-sender-id
NEXT_PUBLIC_FIREBASE_APP_ID=seu-app-id
```

### 6.3 Instalação, Testes e Execução

**Plataforma Web (`vitaleNext`):**
```bash
# Instalar dependências
npm install

# Executar em modo desenvolvimento
npm run dev

# Executar suíte de testes automatizados (14 testes)
npm test

# Executar verificação de lint e tipagem
npm run lint
npx tsc --noEmit

# Executar build de produção e servidor local
npm run build
npm run start

# Popular o catálogo inicial no Firestore
npm run seed
```

**Aplicativo Mobile (`vitaleflutter`):**
```bash
# Instalar dependências
flutter pub get

# Executar análise estática e suíte de testes automatizados (39 testes)
flutter analyze
flutter test

# Executar em emulador/dispositivo Android conectado
flutter run
```

### 6.4 Deploy em servidor

```bash
# 1. Conexão com o servidor
ssh <usuario>@<ip> -p <porta>

# 2. Ver arquivos
ls -la
# Caso a pasta vitale/ não seja listada, é necessário baixá-la para o servidor

# 3. Entrar na pasta
cd vitale/

# 4. Ativar o node
# Verifique a versão do node atual do servidor, caso esteja abaixo da 26.5.0, ative um ambiente python para utilizar a versão correta
source.nodeenv/bin/activate

# 5. Entrar na pasta da versão correspondente do projeto
cd vitaleNext
# ou
cd vitaleFlutter

# 6. Executar em modo de desenvolvimento com "screen" antes para permanecer ativo caso o terminal seja fechado
screen npm run dev

# 7. Para finalizar a aplicação, em um novo terminal:
ps ax
kill -g <id do processo>
```
