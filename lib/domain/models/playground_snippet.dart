import 'package:flutter/foundation.dart';

@immutable
class PlaygroundSnippet {
  const PlaygroundSnippet({
    required this.id,
    required this.title,
    required this.code,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String code;
  final DateTime createdAt;

  factory PlaygroundSnippet.fromMap(Map<dynamic, dynamic> map) {
    return PlaygroundSnippet(
      id: map['id'] as String,
      title: map['title'] as String,
      code: map['code'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'code': code,
        'createdAt': createdAt.toIso8601String(),
      };
}
