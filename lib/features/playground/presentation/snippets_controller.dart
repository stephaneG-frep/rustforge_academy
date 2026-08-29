import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../data/repositories/snippet_repository.dart';
import '../../../domain/models/playground_snippet.dart';

final snippetsControllerProvider =
    NotifierProvider<SnippetsController, List<PlaygroundSnippet>>(
        SnippetsController.new);

class SnippetsController extends Notifier<List<PlaygroundSnippet>> {
  late final SnippetRepository _repository;
  static const _uuid = Uuid();

  @override
  List<PlaygroundSnippet> build() {
    _repository = ref.read(snippetRepositoryProvider);
    return _repository.loadAll();
  }

  Future<void> save({required String title, required String code}) async {
    final snippet = PlaygroundSnippet(
      id: _uuid.v4(),
      title: title.trim().isEmpty ? 'Snippet sans titre' : title.trim(),
      code: code,
      createdAt: DateTime.now(),
    );
    await _repository.save(snippet);
    state = _repository.loadAll();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    state = _repository.loadAll();
  }
}
