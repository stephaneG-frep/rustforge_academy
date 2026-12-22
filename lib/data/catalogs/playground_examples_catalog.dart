/// Exemples prêts à charger dans le Playground.
///
/// Chaque exemple reste dans le sous-ensemble de Rust que le simulateur
/// local sait exécuter ; [expectedOutput] est la sortie qu'afficherait un
/// vrai programme Rust, vérifiée par les tests.
class PlaygroundExample {
  const PlaygroundExample({
    required this.title,
    required this.code,
    required this.expectedOutput,
    this.showsError = false,
  });

  final String title;
  final String code;
  final String expectedOutput;

  /// Vrai pour un exemple qui montre volontairement une erreur.
  final bool showsError;
}

const playgroundExamplesCatalog = <PlaygroundExample>[
  PlaygroundExample(
    title: 'Hello, RustForge !',
    code: r'''fn main() {
    println!("Hello, RustForge !");
}''',
    expectedOutput: 'Hello, RustForge !',
  ),
  PlaygroundExample(
    title: 'Variables et mutabilité',
    code: r'''fn main() {
    let mut compteur = 0;
    compteur = compteur + 1;
    compteur += 1;
    println!("Compteur : {}", compteur);
}''',
    expectedOutput: 'Compteur : 2',
  ),
  PlaygroundExample(
    title: 'Erreur : modifier une variable immuable',
    code: r'''fn main() {
    let score = 10;
    // Sans `mut`, cette ligne ne compile pas :
    score = 20;
    println!("Score : {}", score);
}''',
    expectedOutput: 'error[E0384]: cannot assign twice to immutable variable `score`\n'
        '  = help: consider making this binding mutable: `let mut score`',
    showsError: true,
  ),
  PlaygroundExample(
    title: 'Shadowing',
    code: r'''fn main() {
    let x = 5;
    let x = x + 1;
    {
        let x = x * 2;
        println!("Dans le bloc : {}", x);
    }
    println!("Après le bloc : {}", x);
}''',
    expectedOutput: 'Dans le bloc : 12\nAprès le bloc : 6',
  ),
  PlaygroundExample(
    title: 'Petit calcul arithmétique',
    code: r'''fn main() {
    let a = 17;
    let b = 5;
    println!("{} + {} = {}", a, b, a + b);
    println!("{} - {} = {}", a, b, a - b);
    println!("{} * {} = {}", a, b, a * b);
    println!("{} / {} = {} (division entière)", a, b, a / b);
    println!("{} % {} = {} (reste)", a, b, a % b);
}''',
    expectedOutput: '17 + 5 = 22\n17 - 5 = 12\n17 * 5 = 85\n17 / 5 = 3 (division entière)\n17 % 5 = 2 (reste)',
  ),
  PlaygroundExample(
    title: 'Conversions avec as',
    code: r'''fn main() {
    let total = 7;
    let nombre = 2;
    let moyenne = total as f64 / nombre as f64;
    println!("Moyenne : {}", moyenne);
    println!("Tronqué : {}", 3.99 as i32);
    println!("300 en u8 : {}", 300 as u8);
}''',
    expectedOutput: 'Moyenne : 3.5\nTronqué : 3\n300 en u8 : 44',
  ),
  PlaygroundExample(
    title: 'Formater avec println!',
    code: r'''fn main() {
    let nom = "Ferris";
    let age = 8;
    let pi = 3.14159;
    println!("{nom} a {age} ans");
    println!("Pi arrondi : {:.2}", pi);
    println!("[{:>6}] [{:<6}] [{:^6}]", 42, "ab", "c");
    println!("Debug : {:?}", nom);
    println!("Accolades : {{ }}");
}''',
    expectedOutput: 'Ferris a 8 ans\nPi arrondi : 3.14\n[    42] [ab    ] [  c   ]\nDebug : "Ferris"\nAccolades : { }',
  ),
  PlaygroundExample(
    title: 'Conditions : if / else if / else',
    code: r'''fn main() {
    let note = 14;
    if note >= 16 {
        println!("Très bien");
    } else if note >= 12 {
        println!("Bien");
    } else if note >= 10 {
        println!("Passable");
    } else {
        println!("À retravailler");
    }
}''',
    expectedOutput: 'Bien',
  ),
  PlaygroundExample(
    title: 'if est une expression',
    code: r'''fn main() {
    let temperature = 28;
    let tenue = if temperature > 25 { "short" } else { "pull" };
    println!("Aujourd'hui : {}", tenue);
}''',
    expectedOutput: "Aujourd'hui : short",
  ),
  PlaygroundExample(
    title: 'Booléens et opérateurs logiques',
    code: r'''fn main() {
    let age = 20;
    let a_un_billet = true;
    let peut_entrer = age >= 18 && a_un_billet;
    let tarif_reduit = age < 26 || age >= 65;
    println!("Peut entrer : {}", peut_entrer);
    println!("Tarif réduit : {}", tarif_reduit);
    println!("Pas de billet : {}", !a_un_billet);
}''',
    expectedOutput: 'Peut entrer : true\nTarif réduit : true\nPas de billet : false',
  ),
  PlaygroundExample(
    title: 'Boucle for sur un intervalle',
    code: r'''fn main() {
    for i in 1..=5 {
        println!("Itération numéro {}", i);
    }
}''',
    expectedOutput: 'Itération numéro 1\nItération numéro 2\nItération numéro 3\nItération numéro 4\nItération numéro 5',
  ),
  PlaygroundExample(
    title: 'Table de multiplication',
    code: r'''fn main() {
    let table = 7;
    for i in 1..=10 {
        println!("{:>2} x {} = {:>2}", i, table, table * i);
    }
}''',
    expectedOutput: ' 1 x 7 =  7\n 2 x 7 = 14\n 3 x 7 = 21\n 4 x 7 = 28\n 5 x 7 = 35\n'
        ' 6 x 7 = 42\n 7 x 7 = 49\n 8 x 7 = 56\n 9 x 7 = 63\n10 x 7 = 70',
  ),
  PlaygroundExample(
    title: 'Pair ou impair',
    code: r'''fn main() {
    for n in 1..=6 {
        if n % 2 == 0 {
            println!("{} est pair", n);
        } else {
            println!("{} est impair", n);
        }
    }
}''',
    expectedOutput: '1 est impair\n2 est pair\n3 est impair\n4 est pair\n5 est impair\n6 est pair',
  ),
  PlaygroundExample(
    title: 'Compte à rebours avec while',
    code: r'''fn main() {
    let mut n = 5;
    while n > 0 {
        println!("{}...", n);
        n -= 1;
    }
    println!("Décollage !");
}''',
    expectedOutput: '5...\n4...\n3...\n2...\n1...\nDécollage !',
  ),
  PlaygroundExample(
    title: 'loop et break avec une valeur',
    code: r'''fn main() {
    let mut puissance = 1;
    let mut etapes = 0;
    let resultat = loop {
        puissance *= 2;
        etapes += 1;
        if puissance > 1000 {
            break puissance;
        }
    };
    println!("Première puissance de 2 > 1000 : {} ({} étapes)", resultat, etapes);
}''',
    expectedOutput: 'Première puissance de 2 > 1000 : 1024 (10 étapes)',
  ),
  PlaygroundExample(
    title: 'FizzBuzz',
    code: r'''fn main() {
    for n in 1..=15 {
        if n % 15 == 0 {
            println!("FizzBuzz");
        } else if n % 3 == 0 {
            println!("Fizz");
        } else if n % 5 == 0 {
            println!("Buzz");
        } else {
            println!("{}", n);
        }
    }
}''',
    expectedOutput: '1\n2\nFizz\n4\nBuzz\nFizz\n7\n8\nFizz\nBuzz\n11\nFizz\n13\n14\nFizzBuzz',
  ),
  PlaygroundExample(
    title: 'Factorielle',
    code: r'''fn main() {
    let n = 10;
    let mut factorielle = 1;
    for i in 1..=n {
        factorielle *= i;
    }
    println!("{}! = {}", n, factorielle);
}''',
    expectedOutput: '10! = 3628800',
  ),
  PlaygroundExample(
    title: 'Suite de Fibonacci',
    code: r'''fn main() {
    let mut a = 0;
    let mut b = 1;
    for _ in 0..10 {
        print!("{} ", a);
        let suivant = a + b;
        a = b;
        b = suivant;
    }
    println!();
}''',
    expectedOutput: '0 1 1 2 3 5 8 13 21 34',
  ),
  PlaygroundExample(
    title: 'Nombres premiers (continue et break)',
    code: r'''fn main() {
    for n in 2..30 {
        let mut premier = true;
        let mut d = 2;
        while d * d <= n {
            if n % d == 0 {
                premier = false;
                break;
            }
            d += 1;
        }
        if !premier {
            continue;
        }
        print!("{} ", n);
    }
    println!();
}''',
    expectedOutput: '2 3 5 7 11 13 17 19 23 29',
  ),
  PlaygroundExample(
    title: 'PGCD : algorithme d\'Euclide',
    code: r'''fn main() {
    let mut a = 84;
    let mut b = 36;
    println!("PGCD de {} et {}", a, b);
    while b != 0 {
        let reste = a % b;
        a = b;
        b = reste;
    }
    println!("= {}", a);
}''',
    expectedOutput: 'PGCD de 84 et 36\n= 12',
  ),
  PlaygroundExample(
    title: 'Conversion de températures',
    code: r'''fn main() {
    const ZERO_ABSOLU: f64 = -273.15;
    let mut celsius = -10.0;
    while celsius <= 30.0 {
        let fahrenheit = celsius * 9.0 / 5.0 + 32.0;
        println!("{:>5.1} °C = {:>5.1} °F", celsius, fahrenheit);
        celsius += 10.0;
    }
    println!("Zéro absolu : {} °C", ZERO_ABSOLU);
}''',
    expectedOutput: '-10.0 °C =  14.0 °F\n  0.0 °C =  32.0 °F\n 10.0 °C =  50.0 °F\n'
        ' 20.0 °C =  68.0 °F\n 30.0 °C =  86.0 °F\nZéro absolu : -273.15 °C',
  ),
];
