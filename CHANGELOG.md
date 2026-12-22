# Changelog

## Non publié

### Ajouté
- 262 exercices d'entraînement pour les 20 niveaux : chaque leçon propose désormais 3 exercices, de formats tous différents, listés dans l'écran de la leçon.
- 5 nouveaux mini-projets pour les notions avancées (itérateurs, Rc/Weak, threads, bibliothèque testée, optimisation mesurée avec criterion) : 20 projets au total, classés selon le niveau à partir duquel ils sont faisables.
- Chaque projet indique son niveau conseillé et propose 3 défis « Pour aller plus loin ».
- 50 nouvelles leçons, deux par niveau, chacune avec ses 3 exercices : formatage avec `println!`, lire un message d'erreur du compilateur, saisie au clavier avec `parse`, commentaires et conventions de nommage, `while let`, algorithmes de base avec des boucles, récursivité, premiers tests avec `#[test]`, ownership et fonctions, choisir entre `&str`, `&mut String` et `String`, `&self`/`&mut self`/`self`, modéliser un domaine avec des enums, `HashSet`/`BTreeMap`, `VecDeque` et le choix d'une collection, combinateurs de `Result`, `FromStr`/`TryFrom`, comparer et trier ses types, supertraits et implémentations génériques, `impl<'a>` et `'_`, `Cow`, `flat_map`/`take_while`/`peekable`, renvoyer une closure, `OnceLock`/`LazyLock`, choisir son smart pointer, éviter les interblocages, paralléliser avec rayon, canaux asynchrones de Tokio, ne pas bloquer l'exécuteur, lire ligne par ligne avec `BufReader`, codes de sortie et `Command`, tests de propriétés avec proptest, doublures de test, scripts `build.rs`, configuration des lints, const generics et `const fn`, `PhantomData`, architecture ports et adaptateurs, observabilité avec tracing, Miri et fuzzing, `no_std` et WebAssembly.
- Bibliothèque « Explique-moi cette erreur » : 28 fiches au lieu de 8 (les erreurs d'emprunt, de lifetimes, de types, de noms et de modules les plus fréquentes, l'asynchrone et trois paniques courantes à l'exécution). Chaque fiche affiche son code et un titre en français, et la liste se filtre par recherche ou par catégorie.
- Fiches de révision : 40 au lieu de 15, au moins deux par niveau (rustup et Cargo, variables, boucles, modules, structs et enums, elision, Box/Rc/RefCell, channels, Tokio, fichiers, tests, features, unsafe, macros, Serde, thiserror/anyhow, performance, patterns...). Chaque fiche indique son niveau, et la liste se filtre par recherche ou par niveau.
- Playground : 20 exemples au lieu de 5 (conditions, `if` comme expression, opérateurs logiques, `while`, `loop` avec `break` valeur, FizzBuzz, factorielle, Fibonacci, nombres premiers, PGCD, conversions avec `as`, formatage, shadowing, et une erreur volontaire à lire). Le simulateur gère désormais `if`/`else if`/`else`, `while`, `loop`, `break`, `continue`, les comparaisons, `&&`/`||`/`!`, `as`, `const`, `print!`, les blocs et leurs portées, ainsi que `{nom}`, `{:.2}`, `{:>5}` et `{:05}` dans `println!`.
- Paquet Linux `.deb` (Debian, Ubuntu) construit par `scripts/build_deb.sh` : entrée dans le menu des applications avec son icône, commande `rustforge-academy`, fenêtre au format portrait. Sous Linux, la progression est enregistrée dans `~/.local/share/rustforge_academy`.
- Aide-mémoire : 88 entrées au lieu de 50, avec de nouvelles catégories (contrôle du flux, fonctions et closures, modules, structs et enums, smart pointers, concurrence, fichiers et système, écosystème Serde/thiserror/anyhow, unsafe) et des compléments pour Cargo, les tests et l'async.

### Corrigé
- Playground : une ligne de code précédée d'un commentaire `//` était ignorée sans avertissement ; `{}` affichait `2.0` au lieu de `2` pour un flottant entier, `{:?}` n'entourait pas les chaînes de guillemets, le reste d'une division négative (`-7 % 2`) était faux, et l'addition d'un entier et d'un flottant était acceptée alors que Rust la refuse.
- Révisions : après un filtrage, une fiche pouvait s'afficher dépliée à la place d'une autre.
- Fiches d'erreurs : les trois fiches sur la même erreur E0382 et les deux sur E0308 sont fusionnées ; la fiche « lifetime may not live long enough » montrait en réalité l'erreur E0106, et le message de E0507 datait d'une ancienne version du compilateur.
- 36 exercices à choix (QCM, vrai/faux, choisir le type) étaient impossibles à réussir : la bonne réponse était stockée sous forme d'index au lieu du texte du choix.
- « Remettre en ordre » plantait sur les exercices contenant deux lignes identiques (ex. deux `}`) ; le mélange initial ne peut plus tomber sur la solution.
- Playground : les `println!` avec arguments (`println!("{}", x)`) et les expressions comme `x + 1` n'étaient pas reconnus (4 exemples fournis sur 5 échouaient) ; une boucle géante ou une sortie énorme pouvait figer l'application (exécution désormais plafonnée).
- Un échec à un exercice déjà réussi effaçait la réussite.
- La série de jours affichait une valeur périmée après une interruption.
- Le pourcentage global pouvait être faussé (voire dépasser 100 %) par des leçons renommées ou supprimées.
- Les écrans niveau, erreur et projet plantaient sur un identifiant inconnu ; ils affichent maintenant « introuvable ».
- Des réglages corrompus pouvaient faire planter le démarrage.
- Les badges et les titres d'encadrés trop longs débordaient sur les petits écrans ou avec un grand texte d'accessibilité ; ils passent désormais à la ligne.
- Le réglage « Animations » n'avait aucun effet : il désactive désormais les transitions de page et l'animation du graphique.

### Modifié
- Les 15 projets existants ont été réécrits : étapes plus détaillées, plus d'indices, solutions complètes. Le projet « API HTTP » enregistre désormais vraiment la route POST qu'il annonce, et le jeu de devinette précise la version de rand utilisée. Les projets terminés restent marqués comme tels.
- Polices Manrope et JetBrains Mono embarquées (licence OFL, visible dans la page Licences) : plus aucun téléchargement au lancement, l'application est réellement 100 % hors ligne. Suppression de `google_fonts`.
- Stockage : `hive` (non maintenu) remplacé par `hive_ce`, au format de données compatible.
- Android : signature de release via `android/key.properties` (voir README) ; à défaut, avertissement et signature debug.
- Suppression de la dépendance inutilisée `flutter_animate` et de code mort.
- Montée de version : `flutter_riverpod` 2.6 → 3.5 et `go_router` 17 → 18 (aucun changement de code nécessaire).

## 1.0.0 — Version initiale

Première version complète et livrable de RustForge Academy.

### Ajouté
- Parcours de formation complet : 20 niveaux, du niveau 1 (Premiers pas) au niveau 20 (Expert), avec une attention pédagogique particulière portée aux niveaux 5 (Ownership) et 10 (Lifetimes), incluant des schémas dédiés.
- Plus de 100 leçons structurées (objectif, introduction, explication, analogie, exemple commenté, points clés, avertissements, erreurs courantes, conseil, exercice, résumé).
- Bibliothèque d'exercices couvrant les 9 formats demandés (QCM, vrai/faux, prédire une sortie, compléter le code, trouver l'erreur, remettre en ordre, choisir le bon type, comprendre une erreur du compilateur, mini-problème), chacun avec correction détaillée.
- Playground avec éditeur numéroté, moteur de simulation pédagogique local (`LocalPlaygroundService`) et sauvegarde de snippets.
- Bibliothèque « Explique-moi cette erreur » (8 erreurs de compilation fréquentes).
- 15 mini-projets progressifs, de « Hello Rust » au projet final professionnel.
- 15 fiches de révision rapide, avec favoris et historique.
- Aide-mémoire Référence recherchable, 14 catégories.
- Suivi de progression complet : pourcentage global/par niveau, grades (Apprenti → Maître Rust), statistiques, graphique.
- Thème clair et sombre, identité visuelle originale (logo `CustomPainter`), accessibilité (taille de texte, animations désactivables).
- Persistance locale complète via Hive (progression, favoris, réglages, snippets) — application 100% fonctionnelle hors ligne.
- Suite de tests : intégrité du contenu pédagogique, persistance, calculs de progression, navigation et thème.
- Documentation : README, ARCHITECTURE, MODE_EMPLOI.
