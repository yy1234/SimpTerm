import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/di/settings_providers.dart';

const _snippetStorageKey = 'snippets.items.v1';

class Snippet {
  final String id;
  final String name;
  final String command;
  final String category;
  final int updatedAtMillis;

  const Snippet({
    required this.id,
    required this.name,
    required this.command,
    this.category = 'general',
    this.updatedAtMillis = 0,
  });

  Snippet copyWith({
    String? id,
    String? name,
    String? command,
    String? category,
    int? updatedAtMillis,
  }) {
    return Snippet(
      id: id ?? this.id,
      name: name ?? this.name,
      command: command ?? this.command,
      category: category ?? this.category,
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'command': command,
      'category': category,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  static Snippet fromJson(Map<String, dynamic> json) {
    return Snippet(
      id: (json['id'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      command: (json['command'] as String? ?? '').trim(),
      category: (json['category'] as String? ?? 'general').trim(),
      updatedAtMillis: (json['updatedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class SnippetRepository {
  Future<List<Snippet>> list();

  Future<void> upsert(Snippet snippet);

  Future<void> delete(String id);
}

class SharedPreferencesSnippetRepository implements SnippetRepository {
  final SharedPreferences _prefs;

  const SharedPreferencesSnippetRepository(this._prefs);

  @override
  Future<List<Snippet>> list() async {
    final items = _readSnippets();
    items.sort((a, b) => b.updatedAtMillis.compareTo(a.updatedAtMillis));
    return items;
  }

  @override
  Future<void> upsert(Snippet snippet) async {
    final items = _readSnippets();
    final id = snippet.id.trim();
    if (id.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    var maxUpdatedAt = now;
    for (final item in items) {
      if (item.updatedAtMillis > maxUpdatedAt) {
        maxUpdatedAt = item.updatedAtMillis;
      }
    }
    final nextUpdatedAt = maxUpdatedAt + 1;

    final normalized = snippet.copyWith(
      id: id,
      name: snippet.name.trim(),
      command: snippet.command.trim(),
      category: _normalizeCategory(snippet.category),
      updatedAtMillis: nextUpdatedAt,
    );

    final index = items.indexWhere((e) => e.id == id);
    if (index == -1) {
      items.add(normalized);
    } else {
      items[index] = normalized;
    }

    await _writeSnippets(items);
  }

  @override
  Future<void> delete(String id) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) return;

    final items = _readSnippets();
    items.removeWhere((item) => item.id == normalizedId);
    await _writeSnippets(items);
  }

  List<Snippet> _readSnippets() {
    final raw = _prefs.getString(_snippetStorageKey);
    if (raw == null || raw.trim().isEmpty) return <Snippet>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Snippet>[];

      final snippets = <Snippet>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final map = item.map((key, value) => MapEntry('$key', value));
        final snippet = Snippet.fromJson(map);
        if (snippet.id.isEmpty ||
            snippet.name.isEmpty ||
            snippet.command.isEmpty) {
          continue;
        }
        snippets.add(snippet);
      }
      return snippets;
    } catch (_) {
      return <Snippet>[];
    }
  }

  Future<void> _writeSnippets(List<Snippet> snippets) async {
    final encoded = jsonEncode(snippets.map((e) => e.toJson()).toList());
    await _prefs.setString(_snippetStorageKey, encoded);
  }

  String _normalizeCategory(String category) {
    final normalized = category.trim();
    if (normalized.isEmpty) return 'general';
    return normalized;
  }
}

final snippetRepositoryProvider = Provider<SnippetRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharedPreferencesSnippetRepository(prefs);
});
