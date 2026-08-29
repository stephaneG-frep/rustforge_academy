# Mode d'emploi — RustForge Academy

Bienvenue dans RustForge Academy ! Ce guide explique comment utiliser l'application pour apprendre Rust efficacement, de zéro à un niveau expert.

## Démarrer l'application

Au premier lancement, vous arrivez directement sur l'**Accueil**. Aucune inscription, aucune connexion internet requise : tout fonctionne hors ligne dès l'installation.

L'Accueil affiche :
- votre grade actuel (Apprenti, Forgeron, Artisan, Ingénieur Rust, Maître Rust) ;
- votre progression globale ;
- la dernière leçon consultée, avec un bouton **Continuer mon apprentissage** ;
- vos statistiques (leçons terminées, exercices réussis, mini-projets réalisés, niveau actuel) ;
- des raccourcis vers Révisions et Playground.

## Naviguer dans l'application

En bas de l'écran, 5 onglets permettent d'accéder aux sections principales :

| Onglet | Contenu |
|---|---|
| **Accueil** | Tableau de bord et reprise rapide |
| **Cours** | Le parcours de formation (20 niveaux) et les mini-projets |
| **Exercices** | Tous les exercices, filtrables par type |
| **Playground** | L'éditeur de code Rust |
| **Plus** | Révisions, Référence, Explique-moi cette erreur, Progression, Paramètres |

## Commencer une formation

1. Ouvrez l'onglet **Cours**.
2. L'onglet **Parcours** liste les 20 niveaux, du plus simple (« Premiers pas ») au plus avancé (« Expert »). Une barre de progression indique l'avancement de chaque niveau.
3. Appuyez sur un niveau pour voir ses chapitres et leçons.
4. Appuyez sur une leçon pour l'ouvrir.

Chaque leçon suit toujours la même structure : objectif, introduction, explication détaillée, une analogie pour ancrer le concept, un exemple de code commenté ligne par ligne, des blocs **À retenir**, **Attention**, **Erreurs courantes** et un **conseil de développeur**, puis un exercice, et enfin un mini résumé.

À la fin d'une leçon, appuyez sur **Marquer comme terminée** pour l'enregistrer dans votre progression.

## Reprendre une leçon

Depuis l'Accueil, le bouton **Continuer mon apprentissage** vous amène directement à la prochaine leçon non terminée de votre parcours (ou à la dernière consultée si vous l'avez déjà terminée).

## Utiliser les exercices

Depuis une leçon, appuyez sur le bloc **Exercice** en bas de la page — ou parcourez tous les exercices disponibles depuis l'onglet **Exercices**, où vous pouvez filtrer par type (QCM, vrai/faux, prédire une sortie, compléter le code, trouver l'erreur, remettre en ordre, choisir le bon type, comprendre une erreur du compilateur, mini-problème).

Selon le type d'exercice :
- **QCM / vrai-faux / choisir le bon type** : sélectionnez une réponse puis appuyez sur **Valider**.
- **Remettre en ordre** : faites glisser les lignes pour les réorganiser, puis validez.
- **Autres types** (prédire une sortie, compléter le code, trouver l'erreur, comprendre une erreur, mini-problème) : réfléchissez à votre réponse (vous pouvez la noter dans le champ prévu), puis appuyez sur **Voir la correction**.

## Comprendre les corrections

Après validation, l'application affiche toujours :
- la **réponse attendue** ;
- une **explication** courte ;
- une **correction détaillée**, qui explique pourquoi la réponse est juste et pourquoi les autres options, le cas échéant, sont fausses.

RustForge Academy n'affiche jamais simplement « Faux » : comprendre l'erreur fait partie de l'apprentissage.

## Utiliser le Playground

L'onglet **Playground** ouvre un éditeur de code Rust avec numéros de ligne.

- **Exécuter** lance le code dans le **simulateur pédagogique local** (voir l'encadré d'information en haut de l'écran : ce n'est pas un vrai compilateur Rust, mais un moteur hors ligne qui reconnaît un sous-ensemble du langage — variables, arithmétique, `println!`, boucles `for` simples — suffisant pour s'entraîner sur les concepts de base).
- **Copier** copie le code dans le presse-papiers (pour le coller dans un vrai compilateur Rust si besoin).
- **Effacer** vide l'éditeur.
- **Réinitialiser** restaure l'exemple « Hello, RustForge ! ».
- L'icône de dossier en haut à droite permet de **charger un exemple** prédéfini.
- **Sauvegarder** enregistre le code actuel comme snippet local, réutilisable ensuite via les puces en bas de l'écran.

## Comprendre une erreur du compilateur

Depuis **Plus → Explique-moi cette erreur**, parcourez une bibliothèque des messages d'erreur Rust les plus fréquents (`borrow of moved value`, `cannot borrow as mutable`, `mismatched types`...). Chaque fiche donne le message original, sa traduction en français simple, la cause, un exemple incorrect, la correction et un exemple corrigé.

## Gérer les favoris

Dans **Révisions** et **Référence**, appuyez sur l'icône ⭐ d'une fiche pour l'ajouter à vos favoris. Retrouvez-les ensuite dans l'onglet **Favoris** de la section Révisions.

## Utiliser les Révisions

**Plus → Révisions** propose des fiches condensées, lisibles en 30 secondes, sur les concepts clés (Ownership, Borrowing, Lifetimes, Result, Option, match, Traits, Generics, Vec, HashMap, Closures, Iterators, Threads, Async, Cargo). Trois onglets : **Toutes**, **Favoris**, **Historique** (les fiches consultées récemment).

## Consulter la progression

**Plus → Progression** affiche votre grade, votre pourcentage global, vos statistiques détaillées (leçons, exercices, favoris, projets) et un graphique de progression par niveau.

Les grades évoluent avec votre progression globale : Apprenti → Forgeron → Artisan → Ingénieur Rust → Maître Rust.

## Modifier les paramètres

**Plus → Paramètres** permet de régler :
- le **thème** (système, clair, sombre) ;
- la **taille du texte** (accessibilité) ;
- l'activation des **animations** ;
- la **réinitialisation de la progression** (efface uniquement leçons/exercices/favoris/projets, une confirmation est demandée) ;
- la **réinitialisation complète** (efface aussi les réglages, une confirmation est demandée).

## Sauvegarder des snippets

Depuis le Playground, appuyez sur **Sauvegarder**, donnez un titre à votre code, puis validez. Le snippet apparaît en bas de l'écran ; appuyez dessus pour le recharger dans l'éditeur, ou sur le ✕ pour le supprimer.

## Remettre la progression à zéro

Rendez-vous dans **Plus → Paramètres → Réinitialiser la progression**. Une confirmation vous sera toujours demandée avant toute suppression de données — cette action est irréversible.
