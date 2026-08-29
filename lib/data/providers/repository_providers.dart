import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/hive_boxes.dart';
import '../services/local_playground_service.dart';
import '../services/playground_service.dart';
import '../repositories/content_repository.dart';
import '../repositories/progress_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/snippet_repository.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return const ContentRepository();
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(HiveBoxes.progressBox);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(HiveBoxes.settingsBox);
});

final snippetRepositoryProvider = Provider<SnippetRepository>((ref) {
  return SnippetRepository(HiveBoxes.snippetsBox);
});

final playgroundServiceProvider = Provider<PlaygroundService>((ref) {
  return LocalPlaygroundService();
});
