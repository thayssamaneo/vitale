# Vitale Mobile

Aplicativo Flutter do projeto Vitale, com foco em uma triagem de sintomas
acessível para pessoas idosas. O escopo geral, os requisitos do sistema e os
diagramas estão no [README principal](../README.md).

## Situação atual

O fluxo mobile acompanha as principais telas da Vitale-Web:

1. **Cadastro e login:** Firebase Authentication com e-mail e senha; perfil,
   dados opcionais (idade, CPF e CEP) e contato principal são salvos no
   Firestore compartilhado.
2. **Triagem:** mapa corporal frente/costas e lista de nove regiões; seleção dos
   sintomas específicos, intensidade geral e observações. O catálogo é lido das
   coleções compartilhadas e tem uma cópia local de contingência.
3. **Orientações:** resumo da triagem, indicação de especialidades,
   recomendações filtradas pelo sintoma e intensidade, alerta para gravidade
   alta/sintomas prioritários, acesso ao SAMU 192 e exercício de respiração
   guiada.
4. **Perfil:** edição de nome, idade e CEP; CRUD de múltiplos contatos (um
   principal); histórico das cinco triagens mais recentes, compartilhado com a
   Web.

O botão de ligação abre o discador para a pessoa revisar e iniciar a chamada.
O app não inicia chamadas automaticamente nem envia SMS ou localização. Esse
comportamento não foi confirmado como implementação da Web e não deve ser
ativado sem validação dos requisitos de emergência.

O Firebase foi configurado para Android e o provedor Email/Password está
habilitado. Flutter e Vitale-Web compartilham o mesmo projeto Firebase e, por
isso, as regras do Firestore são globais. O arquivo
[firestore.rules](firestore.rules) preserva as regras da Web e mantém acesso
restrito às avaliações do próprio usuário.

## O que ainda não está implementado

- Recuperação de senha e verificação de e-mail.
- Sincronização com a API e o banco de dados externo do sistema.
- Localização por GPS e envio de SMS.
- Configuração e validação em iOS. O projeto atual está configurado para
  desenvolvimento Android.
- Revisão final do conteúdo de triagem e recomendações por profissionais de
  saúde antes de qualquer uso clínico.

## Estrutura do código

```text
lib/
  app/          configuração do app, rotas e tema
  controllers/  autenticação, cadastro e seleção de sintomas
  models/       perfil, catálogo clínico e resultado da triagem
  repositories/ perfil, catálogo e avaliações no Firestore
  services/     autenticação e resolução de orientações clínicas
  views/        telas de login, triagem, orientações e perfil
main.dart       ponto de entrada
test/           testes dos controladores e do diagrama corporal
```

O diagrama corporal é desenhado com `CustomPainter` no Flutter; não depende de
um asset externo. Os arquivos de telas de referência são ideias visuais, não
representam o comportamento clínico nem uma especificação anatômica.

## Executar

Pré-requisitos: Flutter instalado e um dispositivo ou emulador Android
disponível.

Na pasta `vitaleflutter/`, execute:

```bash
flutter pub get
flutter run
```

Para validar as alterações:

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

O Firebase está configurado no projeto `vitale-b5e74` para o identificador
Android atual `com.example.vitaleflutter`. As opções geradas pelo FlutterFire
ficam em `lib/firebase_options.dart`. Para reconfigurar plataformas ou projeto:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=vitale-b5e74 --platforms=android --android-package-name=com.example.vitaleflutter
```

O Firebase CLI também precisa estar instalado e autenticado na máquina. O
Firestore padrão já existe na região `southamerica-east1`. Email/Password está
habilitado no Firebase Authentication. Para republicar regras após alterações:

```bash
firebase deploy --only firestore:rules --project vitale-b5e74
```

Esse comando substitui todas as regras publicadas no projeto. O arquivo do
Flutter mantém as permissões da Vitale-Web e adiciona somente o caminho de
avaliações do app; revise-o antes de publicar qualquer mudança, pois não há
regras separadas por aplicativo no mesmo projeto Firebase.

## Modelo Firestore compartilhado

Os dados de perfil e triagem usam os mesmos documentos da Vitale-Web:

```text
users/{uid}
  nome
  email
  idade? / cpf? / cep?
  data_cadastro
  ultima_atualizacao
  contatos_emergencia: [{ id, nome, telefone, parentesco, principal }]

avaliacoes_sintomas/{assessmentId}
  usuario_id
  data_hora
  sintomas_selecionados
  gravidade_geral
  emergencia_acionada
  observacoes
```

`{uid}` é o identificador fornecido pelo Firebase Authentication. O e-mail
também é mantido no perfil para compatibilidade com a Vitale-Web; a senha fica
somente no Firebase Authentication. O caminho antigo
`users/{uid}/assessments/{assessmentId}` permanece nas regras combinadas para
compatibilidade com dados gerados por versões anteriores; novas avaliações
usam `avaliacoes_sintomas`. Os registros antigos ainda não são migrados para o
histórico compartilhado.

O botão de emergência usa `url_launcher` para abrir um endereço `tel:` no
aplicativo de telefone do dispositivo. A chamada não é iniciada diretamente
pelo Vitale.

## Acessibilidade e cuidados

- Usar linguagem simples, texto legível e controles de toque amplos.
- Manter alternativas acessíveis aos alvos interativos do diagrama.
- Não apresentar o protótipo como diagnóstico ou substituto de atendimento
  profissional.
- Revisar com profissionais de saúde o conteúdo de triagem e emergência antes
  de disponibilizar recomendações clínicas.