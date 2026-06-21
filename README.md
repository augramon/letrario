# Letrario

Aplicativo mobile de **resenhas de livros** (Android e iOS), construído em
Flutter. Este repositório está na **Etapa 1 — base do projeto**: estrutura,
tema, navegação e autenticação. Busca de livros, biblioteca e resenhas serão
adicionadas nas próximas etapas.

> O nome do app fica centralizado em `lib/core/constants/app_constants.dart`
> (`AppConstants.appName`), para troca fácil no futuro.

---

## Visão geral

O objetivo é um MVP simples, bonito e organizado, em que o usuário pode criar
conta, buscar livros (Google Books API), montar uma biblioteca pessoal, marcar
status de leitura, favoritar, avaliar e escrever resenhas.

## Funcionalidades (Etapa 1 entregue)

- Splash com inicialização e redirecionamento automático.
- Onboarding em 3 páginas (com persistência local).
- Cadastro, login e recuperação de senha (Firebase Authentication).
- Observação do estado de autenticação e logout.
- Tema claro/escuro/sistema (persistido localmente).
- Navegação com GoRouter + barra inferior de 4 abas com estado preservado.
- Regras de segurança e índices do Firestore.

> As abas Início/Buscar/Biblioteca são *placeholders* nesta etapa.

## Stack

- **Dart / Flutter** + **Material Design 3**
- **flutter_riverpod** — gerenciamento de estado
- **go_router** — navegação (com `StatefulShellRoute`)
- **dio** — requisições HTTP (Google Books API)
- **firebase_core / firebase_auth / cloud_firestore**
- **shared_preferences** — onboarding e tema
- **cached_network_image** — capas com cache
- **intl** — datas/localização

## Estrutura de pastas

```text
lib/
  app/            app, router, rotas, tema, controller de tema
  core/           constantes, erros, rede, serviços, utils, widgets, providers
  features/
    onboarding/   splash + onboarding
    authentication/  modelo, serviço, repositório, controllers, telas
    books/        home/search (placeholders desta etapa)
    library/      biblioteca (placeholder)
    profile/      perfil + configurações
    shell/        casca da navegação inferior
  firebase_options.dart  (placeholder — gerado pelo FlutterFire CLI)
  main.dart
firestore.rules
firestore.indexes.json
firebase.json
```

## Requisitos

- Flutter **3.44+** (testado em 3.44.2 / Dart 3.12.2)
- Conta e projeto no **Firebase**
- (Opcional) Chave da **Google Books API**

## Instalação

```bash
flutter pub get
```

## Configuração do Flutter

```bash
flutter doctor
```

Aceite as licenças do Android, se necessário:

```bash
flutter doctor --android-licenses
```

## Configuração do Firebase

1. Crie um projeto no [console do Firebase](https://console.firebase.google.com).
2. Ative **Authentication → método E-mail/senha**.
3. Crie um banco **Cloud Firestore** (modo produção).
4. Instale e use o **FlutterFire CLI**:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

O comando acima **gera/sobrescreve** `lib/firebase_options.dart` e adiciona
`google-services.json` (Android) e `GoogleService-Info.plist` (iOS).

> Enquanto o Firebase não estiver configurado, o app **não quebra**: a Splash
> mostra um aviso orientando rodar `flutterfire configure`.

### Publicar regras do Firestore

```bash
firebase deploy --only firestore:rules
```

### Publicar índices do Firestore

```bash
firebase deploy --only firestore:indexes
```

## Configuração da Google Books API

A chave é opcional: sem ela, as buscas usam o acesso público (cota menor).
Para configurar, passe via `--dart-define` (nunca comite a chave no repo):

```bash
flutter run --dart-define=GOOGLE_BOOKS_API_KEY=SUA_CHAVE
```

A leitura é centralizada em `lib/core/constants/api_constants.dart`.

## Como executar

```bash
flutter run --dart-define=GOOGLE_BOOKS_API_KEY=SUA_CHAVE
```

ou, sem chave:

```bash
flutter run
```

## Como rodar os testes

```bash
flutter test
```

## Como executar o analisador

```bash
flutter analyze
```

## Decisões de projeto (MVP)

- Arquitetura **modular por feature** (data/domain/presentation), sem Clean
  Architecture excessiva. Repositórios concretos (sem interfaces abstratas)
  para manter simplicidade.
- Erros técnicos são convertidos em mensagens amigáveis por `ErrorHandler`.
- Tema e onboarding persistidos com `shared_preferences`; dados do usuário no
  Firestore.

## Projeto Firebase

Configurado e ativo: **`bookreview-app-30972`** (Firestore em `nam5`,
Authentication com **Email/Senha** habilitado, rules e índices publicados).
Para recriar em outro projeto, rode `flutterfire configure` novamente.

## Limitações atuais do MVP

- **Exclusão de conta**: o cliente remove o documento `users/{uid}` e a conta do
  Authentication, mas **não** apaga as subcoleções `library`/`reviews`. O ideal
  é uma **Cloud Function** para limpeza em cascata (planejado).
- Funcionalidades de busca/biblioteca/resenhas ainda não implementadas.
- Sem login social, upload de fotos ou Firebase Storage nesta versão.

## Funcionalidades futuras

- Busca na Google Books API com debounce e paginação.
- Biblioteca com filtros (Quero ler / Lendo / Lido / Favoritos).
- Criação/edição/exclusão de resenhas e histórico.
- Estatísticas de perfil.
- (Posteriormente) recursos sociais, metas e notificações.
```
