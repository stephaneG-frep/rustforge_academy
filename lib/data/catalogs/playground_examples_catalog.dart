/// Exemples prêts à charger dans le Playground.
class PlaygroundExample {
  const PlaygroundExample({required this.title, required this.code});
  final String title;
  final String code;
}

final playgroundExamplesCatalog = <PlaygroundExample>[
  const PlaygroundExample(
    title: 'Hello, RustForge !',
    code: 'fn main() {\n'
        '    println!("Hello, RustForge !");\n'
        '}',
  ),
  const PlaygroundExample(
    title: 'Variables et mutabilité',
    code: 'fn main() {\n'
        '    let mut compteur = 0;\n'
        '    compteur = compteur + 1;\n'
        '    compteur = compteur + 1;\n'
        '    println!("Compteur : {}", compteur);\n'
        '}',
  ),
  const PlaygroundExample(
    title: 'Boucle for sur un intervalle',
    code: 'fn main() {\n'
        '    for i in 1..=5 {\n'
        '        println!("Itération numéro {}", i);\n'
        '    }\n'
        '}',
  ),
  const PlaygroundExample(
    title: 'Petit calcul arithmétique',
    code: 'fn main() {\n'
        '    let a = 12;\n'
        '    let b = 5;\n'
        '    let somme = a + b;\n'
        '    let produit = a * b;\n'
        '    println!("Somme : {}", somme);\n'
        '    println!("Produit : {}", produit);\n'
        '}',
  ),
  const PlaygroundExample(
    title: 'Table de multiplication',
    code: 'fn main() {\n'
        '    let table = 7;\n'
        '    for i in 1..=10 {\n'
        '        println!("{} x {} = {}", table, i, table * i);\n'
        '    }\n'
        '}',
  ),
];
