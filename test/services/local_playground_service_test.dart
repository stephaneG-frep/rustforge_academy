import 'package:flutter_test/flutter_test.dart';
import 'package:rustforge_academy/data/catalogs/playground_examples_catalog.dart';
import 'package:rustforge_academy/data/services/local_playground_service.dart';

void main() {
  final service = LocalPlaygroundService();

  test('exécute un programme simple', () async {
    final result = await service.run('fn main() {\n    let x = 2;\n    println!("{}", x * 21);\n}');
    expect(result.success, isTrue);
    expect(result.output, '42');
  });

  test('les accolades d\'un format println! ne sont pas prises pour un bloc', () async {
    final result = await service.run('fn main() {\n    for i in 1..=3 {\n        println!("n = {}", i);\n    }\n}');
    expect(result.success, isTrue, reason: result.output);
    expect(result.output, 'n = 1\nn = 2\nn = 3');
  });

  test('les opérandes situés après le début de l\'expression sont reconnus', () async {
    final result = await service.run('fn main() {\n    let a = 12;\n    let b = 5;\n    println!("{} {}", a + b, a * (b - 1));\n}');
    expect(result.success, isTrue, reason: result.output);
    expect(result.output, '17 48');
  });

  test('chaque exemple fourni avec le Playground produit la sortie attendue', () async {
    expect(playgroundExamplesCatalog.length, greaterThanOrEqualTo(20));
    expect(playgroundExamplesCatalog.map((e) => e.title).toSet().length, playgroundExamplesCatalog.length);
    for (final example in playgroundExamplesCatalog) {
      final result = await service.run(example.code);
      expect(result.success, !example.showsError, reason: '${example.title} :\n${result.output}');
      expect(result.output, example.expectedOutput, reason: example.title);
    }
  });

  Future<String> sortie(String corps) async {
    final result = await service.run('fn main() {\n$corps\n}');
    return result.output;
  }

  test('une ligne précédée d\'un commentaire est bien exécutée', () async {
    expect(await sortie('    // commentaire\n    let x = 3; /* bloc */\n    println!("{}", x);'), '3');
  });

  test('if, while, loop, break et continue', () async {
    expect(await sortie('let n = 7;\nif n > 10 { println!("grand"); } else if n > 5 { println!("moyen"); } else { println!("petit"); }'), 'moyen');
    expect(await sortie('let mut i = 0;\nwhile i < 3 { i += 1; }\nprintln!("{}", i);'), '3');
    expect(await sortie('let mut i = 0;\nlet v = loop { i += 1; if i == 4 { break i * 10; } };\nprintln!("{v}");'), '40');
    expect(await sortie('for i in 0..10 { if i % 2 == 0 { continue; } if i > 6 { break; } print!("{i}"); }\nprintln!();'), '135');
    expect(await sortie('let s = if true { "oui" } else { "non" };\nprintln!("{}", s);'), 'oui');
  });

  test('les portées de bloc et le shadowing sont respectés', () async {
    expect(await sortie('let x = 1;\n{ let x = 2; println!("{}", x); }\nprintln!("{}", x);'), '2\n1');
    expect(await sortie('let mut x = 1;\n{ x = 5; }\nprintln!("{}", x);'), '5');
    final hors = await service.run('fn main() {\n{ let y = 1; }\nprintln!("{}", y);\n}');
    expect(hors.success, isFalse);
    expect(hors.output, contains('E0425'));
  });

  test('&& et || court-circuitent comme en Rust', () async {
    expect(await sortie('let d = 0;\nprintln!("{}", d != 0 && 10 % d == 0);'), 'false');
    expect(await sortie('let d = 0;\nprintln!("{}", d == 0 || 10 / d > 1);'), 'true');
  });

  test('arithmétique et affichage fidèles à Rust', () async {
    expect(await sortie('println!("{} {}", -7 / 2, -7 % 2);'), '-3 -1');
    expect(await sortie('println!("{} {:?} {}", 2.0, 2.0, 0.5);'), '2 2.0 0.5');
    expect(await sortie('println!("{:05} {:.3}", 42, 1.0 / 3.0);'), '00042 0.333');
    expect(await sortie('println!("{} {}", 1_000 as u8, -1 as u8);'), '232 255');
  });

  test('les erreurs de type sont signalées comme par le compilateur', () async {
    final melange = await service.run('fn main() {\n    let x = 5 * 2.5;\n}');
    expect(melange.success, isFalse);
    expect(melange.output, contains('E0277'));
    final condition = await service.run('fn main() {\n    if 1 { println!("x"); }\n}');
    expect(condition.success, isFalse);
    expect(condition.output, contains('expected `bool`'));
    final annotation = await service.run('fn main() {\n    let x: f64 = 5;\n}');
    expect(annotation.output, contains('E0308'));
    final sansElse = await service.run('fn main() {\n    let x = if false { 1 };\n}');
    expect(sansElse.output, contains('E0317'));
    final breakSeul = await service.run('fn main() {\n    break;\n}');
    expect(breakSeul.output, contains('E0268'));
  });

  test('une boucle while infinie est interrompue', () async {
    final result = await service.run('fn main() {\n    while true { }\n}');
    expect(result.success, isFalse);
    expect(result.output, contains('exécution interrompue'));
  });

  test('le code hors du sous-ensemble affiche un message clair', () async {
    final result = await service.run('fn main() {\n    let v = vec![1, 2, 3];\n}');
    expect(result.output, contains('Simulation limitée'));
  });

  test('interrompt une boucle géante au lieu de figer l\'application', () async {
    final watch = Stopwatch()..start();
    final result = await service.run(
      'fn main() {\n    let mut total = 0;\n    for i in 0..1000000000 {\n        total += i;\n    }\n}',
    );
    expect(result.success, isFalse);
    expect(result.output, contains('exécution interrompue'));
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('interrompt une boucle géante même sans instruction dans son corps', () async {
    final result = await service.run('fn main() {\n    for i in 0..1000000000 {\n    }\n}');
    expect(result.success, isFalse);
    expect(result.output, contains('exécution interrompue'));
  });

  test('limite la taille de la sortie', () async {
    final result = await service.run(
      'fn main() {\n    for i in 0..50000 {\n        println!("ligne numéro {}", i);\n    }\n}',
    );
    expect(result.success, isFalse);
    expect(result.output, contains('sortie interrompue'));
    expect(result.output.length, lessThan(LocalPlaygroundService.maxOutputChars + 1000));
  });
}
