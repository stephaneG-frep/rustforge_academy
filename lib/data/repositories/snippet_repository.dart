import 'package:hive_ce/hive.dart';

import '../../domain/models/playground_snippet.dart';

/// Persiste les snippets sauvegardés par l'utilisateur depuis le Playground.
class SnippetRepository {
  SnippetRepository(this._box);

  final Box<dynamic> _box;

  List<PlaygroundSnippet> loadAll() {
    return _box.values
        .map((e) => PlaygroundSnippet.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(PlaygroundSnippet snippet) async {
    await _box.put(snippet.id, snippet.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
