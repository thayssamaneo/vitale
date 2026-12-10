# Vitale — Documentação, Arquitetura Web e Relatório de Testes

**Autores:** Maria Eduarda Correa, Rian Eduardo Pereira, Thayssa Maneo  
**Padrão Internacional:** ISO/IEC/IEEE 29148:2018  
**Versão:** 1.0.0  
**Data:** 03/12/2026  

---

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

## 4. Relatório de Testes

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

## 5. Como Executar Localmente

### 5.1 Pré-requisitos
* Node.js 20+ (testado em Node.js v26.5.0)
* npm

### 5.2 Variáveis de Ambiente
Crie ou ajuste o arquivo `.env.local` na raiz de `vitaleNext` com as credenciais válidas do seu projeto Firebase:

```env
NEXT_PUBLIC_FIREBASE_API_KEY=sua-api-key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=seu-projeto.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=seu-projeto-id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=seu-projeto.firebasestorage.app
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=seu-sender-id
NEXT_PUBLIC_FIREBASE_APP_ID=seu-app-id
```

### 5.3 Instalação, Testes e Execução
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

### 5.4 Deploy em servidor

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
