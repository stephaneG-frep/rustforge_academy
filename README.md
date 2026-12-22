# RustForge Academy

Apprendre le langage **Rust**, de zéro à expert, dans une application Flutter moderne, hors ligne et gratuite.

RustForge Academy est un véritable parcours pédagogique interactif : 20 niveaux de cours structurés, des exercices variés (QCM, prédiction de sortie, correction d'erreurs...), un Playground pour s'entraîner, une bibliothèque d'erreurs de compilation expliquées, des fiches de révision, un aide-mémoire consultable, et un suivi de progression complet — le tout stocké localement sur l'appareil, sans backend ni compte requis.

## Fonctionnalités

- **Parcours de formation complet** — 20 niveaux, des premiers pas (`fn main`, Cargo) jusqu'au Rust expert (performance, design patterns, code production-ready), en passant par les deux chapitres les plus importants : Ownership et Lifetimes, traités avec des schémas dédiés.
- **Leçons structurées** — objectif, introduction, explication détaillée, analogie, exemple de code commenté ligne par ligne, blocs « À retenir » / « Attention » / « Erreurs courantes », conseil de développeur, exercice et résumé.
- **Exercices variés** — QCM, vrai/faux, prédire une sortie, compléter du code, trouver l'erreur, remettre des lignes dans l'ordre, choisir le bon type, comprendre une erreur du compilateur, mini-problèmes. Chaque réponse est accompagnée d'une correction détaillée.
- **Playground intégré** — éditeur avec numéros de ligne et coloration syntaxique, simulateur pédagogique local (aucune fausse promesse de compilation réelle), sauvegarde de snippets.
- **Explique-moi cette erreur** — bibliothèque des messages d'erreur Rust les plus fréquents, traduits pédagogiquement avec exemple incorrect/correct.
- **Mini-projets progressifs** — 15 projets, de « Hello Rust » au projet final professionnel, avec étapes, indices et solution commentée.
- **Révisions** — fiches rapides « en 30 secondes », favoris et historique de consultation.
- **Référence** — aide-mémoire Rust consultable et recherchable, organisé en 14 catégories.
- **Progression** — pourcentage global et par niveau, grades (Apprenti → Maître Rust), statistiques, graphique par niveau.
- **100% hors ligne** — tout le contenu est embarqué dans l'application, les polices aussi, toute la progression est stockée localement (Hive CE). L'application ne fait aucune requête réseau.
- **Thème clair / sombre** — identité visuelle originale (charbon, acier, cuivre, orange brûlé), Material 3.
- **Accessibilité** — taille de texte ajustable, animations désactivables, contrastes soignés.

## Stack technique

- Flutter (Material 3) / Dart
- [Riverpod](https://riverpod.dev) pour la gestion d'état
- [go_router](https://pub.dev/packages/go_router) pour la navigation (barre de navigation + sous-écrans)
- [Hive CE](https://pub.dev/packages/hive_ce) (fork maintenu de Hive, format de données compatible) pour le stockage local (progression, favoris, réglages, snippets) — choisi pour sa légèreté et sa compatibilité multiplateforme (y compris Web), sans dépendance native ni serveur
- [fl_chart](https://pub.dev/packages/fl_chart) pour les graphiques
- Polices Manrope et JetBrains Mono embarquées dans `assets/fonts/` (licence SIL OFL 1.1)

Voir [ARCHITECTURE.md](ARCHITECTURE.md) pour le détail de l'organisation du code.

## Installation

Prérequis : [Flutter SDK](https://docs.flutter.dev/get-started/install) (canal stable, Dart ≥ 3.13).

```bash
flutter pub get
```

## Lancer l'application

```bash
flutter run
```

Sélectionnez un appareil/émulateur Android, iOS, ou lancez directement sur le Web (`flutter run -d chrome`) ou sur desktop (`flutter run -d linux` / `macos` / `windows`).

## Qualité et tests

```bash
flutter analyze
flutter test
```

## Compiler un APK Android

```bash
flutter build apk --release
```

L'APK se trouve dans `build/app/outputs/flutter-apk/`.

### Signer l'APK pour la publication

Sans configuration, l'APK release est signé avec la **clé debug** : il s'installe pour des tests mais ne peut pas être publié sur le Play Store (un avertissement s'affiche pendant la compilation). Pour signer avec votre propre clé :

1. Créez une clé (une seule fois, et conservez-la précieusement) :
   ```bash
   keytool -genkey -v -keystore ~/rustforge-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias rustforge
   ```
2. Créez `android/key.properties` (déjà ignoré par Git, ne le versionnez jamais) :
   ```properties
   storePassword=<mot de passe du keystore>
   keyPassword=<mot de passe de la clé>
   keyAlias=rustforge
   storeFile=/chemin/absolu/vers/rustforge-release.jks
   ```
3. Relancez `flutter build apk --release` ou `flutter build appbundle --release`.

Pour un bundle Android optimisé pour le Play Store :

```bash
flutter build appbundle --release
```

## Paquet Linux (.deb)

Pour Debian, Ubuntu et leurs dérivées (amd64). Prérequis de compilation : `clang`, `cmake`, `ninja-build`, `pkg-config` et `libgtk-3-dev`.

```bash
./scripts/build_deb.sh
sudo apt install ./build/deb/rustforge-academy_1.0.0_amd64.deb
```

L'application apparaît ensuite dans le menu des applications (catégorie Éducation) et se lance aussi avec la commande `rustforge-academy`. Elle est installée dans `/opt/rustforge-academy` ; la progression est enregistrée dans `~/.local/share/rustforge_academy`. Pour la désinstaller : `sudo apt remove rustforge-academy`.

## Structure du projet

```
lib/
  app.dart                 # Widget racine (thème, router)
  main.dart                # Point d'entrée, initialisation Hive
  core/                     # Thème, router, stockage, constantes, utilitaires
  domain/models/            # Modèles de données purs (Lesson, Exercise, UserProgress...)
  data/
    catalogs/                # Contenu pédagogique (20 niveaux, exercices, erreurs, révisions, référence, projets)
    repositories/             # Accès aux catalogues + persistance Hive
    services/                 # PlaygroundService (abstraction + moteur local)
    providers/                 # Providers Riverpod des repositories/services
  features/                 # Un dossier par section de l'app (home, courses, exercises, playground, revision, reference, errors, progress, settings, more)
  shared/                   # Widgets réutilisables (CodeBlock, SectionCard, ForgeLogo...) et le shell de navigation
test/
  domain/, data/, widgets/  # Tests unitaires et de widgets
```

## Licence et contenu

Projet pédagogique. « RustForge Academy » et son identité visuelle sont originaux et indépendants du projet Rust officiel et de sa fondation.
