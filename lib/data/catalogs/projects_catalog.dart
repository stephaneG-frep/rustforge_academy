import '../../domain/models/project_item.dart';
import 'projects/projects_part1.dart';
import 'projects/projects_part2.dart';

/// Les 20 mini-projets progressifs de RustForge Academy, classés selon le
/// niveau du parcours à partir duquel chacun devient faisable.
final projectsCatalog = <ProjectItem>[
  ...projectsPart1,
  ...projectsPart2,
];
