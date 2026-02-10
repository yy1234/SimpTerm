import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/features/snippets/data/snippet_repository.dart';

void main() {
  test('upsert/list/delete snippets with shared preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SharedPreferencesSnippetRepository(prefs);

    await repo.upsert(
      const Snippet(
        id: 's1',
        name: 'List files',
        command: 'ls -la',
        category: 'ops',
      ),
    );
    await repo.upsert(
      const Snippet(
        id: 's2',
        name: 'Print pwd',
        command: 'pwd',
        category: 'basic',
      ),
    );

    final all = await repo.list();
    expect(all.length, 2);
    expect(all.first.id, 's2');
    expect(all.first.category, 'basic');
    expect(all.last.id, 's1');

    await repo.delete('s1');
    final left = await repo.list();
    expect(left.map((e) => e.id).toList(), ['s2']);
  });

  test(
    'upsert updates existing snippet and keeps order by updatedAt',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesSnippetRepository(prefs);

      await repo.upsert(
        const Snippet(
          id: 's1',
          name: 'List files',
          command: 'ls -la',
          category: 'ops',
        ),
      );
      await repo.upsert(
        const Snippet(
          id: 's2',
          name: 'Print pwd',
          command: 'pwd',
          category: 'basic',
        ),
      );
      await repo.upsert(
        const Snippet(
          id: 's1',
          name: 'List files all',
          command: 'ls -lah',
          category: 'advanced',
        ),
      );

      final all = await repo.list();
      expect(all.length, 2);
      expect(all.first.id, 's1');
      expect(all.first.command, 'ls -lah');
      expect(all.first.category, 'advanced');
    },
  );
}
