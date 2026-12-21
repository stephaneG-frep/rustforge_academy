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

  test('chaque exemple fourni avec le Playground s\'exécute', () async {
    for (final example in playgroundExamplesCatalog) {
      final result = await service.run(example.code);
      expect(result.success, isTrue, reason: '${example.title} :\n${result.output}');
      expect(result.output, isNot(contains('Simulation limitée')), reason: example.title);
    }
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
