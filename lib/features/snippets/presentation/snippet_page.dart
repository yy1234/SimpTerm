import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/snippets/data/snippet_repository.dart';

final snippetListProvider =
    StateNotifierProvider<SnippetListController, AsyncValue<List<Snippet>>>((
      ref,
    ) {
      final repository = ref.watch(snippetRepositoryProvider);
      return SnippetListController(repository)..load();
    });

abstract class SnippetCommandSender {
  void send(String command);
}

class _ActiveConnectionSnippetCommandSender implements SnippetCommandSender {
  final Ref _ref;

  _ActiveConnectionSnippetCommandSender(this._ref);

  @override
  void send(String command) {
    _ref
        .read(connectionsManagerProvider.notifier)
        .sendActiveSnippetCommand(command);
  }
}

final snippetCommandSenderProvider = Provider<SnippetCommandSender>((ref) {
  return _ActiveConnectionSnippetCommandSender(ref);
});

class SnippetListController extends StateNotifier<AsyncValue<List<Snippet>>> {
  final SnippetRepository _repository;

  SnippetListController(this._repository) : super(const AsyncValue.loading());

  Future<void> load() async {
    final snippets = await _repository.list();
    state = AsyncValue.data(snippets);
  }

  Future<void> save({
    String? id,
    required String name,
    required String command,
    String category = 'general',
  }) async {
    final normalizedName = name.trim();
    final normalizedCommand = command.trim();
    if (normalizedName.isEmpty || normalizedCommand.isEmpty) return;

    final snippet = Snippet(
      id: (id == null || id.trim().isEmpty) ? _newSnippetId() : id,
      name: normalizedName,
      command: normalizedCommand,
      category: category,
    );
    await _repository.upsert(snippet);
    await load();
  }

  Future<void> remove(String id) async {
    await _repository.delete(id);
    await load();
  }

  String _newSnippetId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }
}

class SnippetPage extends ConsumerStatefulWidget {
  const SnippetPage({super.key});

  @override
  ConsumerState<SnippetPage> createState() => _SnippetPageState();
}

class _SnippetPageState extends ConsumerState<SnippetPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snippets = ref.watch(snippetListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Snippets')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('snippet-add-button'),
        onPressed: () => _openSnippetEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: snippets.when(
        data: (items) {
          final categories = _extractCategories(items);
          final filtered = _filterItems(items);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  key: const Key('snippet-search-input'),
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search snippets',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        key: const Key('snippet-category-filter-all'),
                        label: const Text('All'),
                        selected: _selectedCategory == 'all',
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = 'all';
                          });
                        },
                      ),
                    ),
                    for (final category in categories)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          key: Key(
                            'snippet-category-filter-${_categoryKey(category)}',
                          ),
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        key: Key('snippet-empty'),
                        child: Text('No snippets yet'),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final snippet = filtered[index];
                          return ListTile(
                            title: Text(snippet.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  snippet.command,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerHighest,
                                  ),
                                  child: Text(
                                    snippet.category,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  key: index == 0
                                      ? const Key('snippet-run-button')
                                      : Key('snippet-run-button-$index'),
                                  tooltip: 'Run',
                                  onPressed: () {
                                    ref
                                        .read(snippetCommandSenderProvider)
                                        .send(snippet.command);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Sent: ${snippet.name}'),
                                        duration: const Duration(
                                          milliseconds: 900,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.play_arrow_rounded),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () {
                                    ref
                                        .read(snippetListProvider.notifier)
                                        .remove(snippet.id);
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed: $error')),
      ),
    );
  }

  List<String> _extractCategories(List<Snippet> items) {
    final values = <String>{};
    for (final item in items) {
      values.add(item.category.trim().isEmpty ? 'general' : item.category);
    }
    final categories = values.toList()..sort();
    return categories;
  }

  List<Snippet> _filterItems(List<Snippet> items) {
    final query = _searchQuery.trim().toLowerCase();

    return items.where((item) {
      if (_selectedCategory != 'all' && item.category != _selectedCategory) {
        return false;
      }

      if (query.isEmpty) return true;

      final haystack = '${item.name} ${item.command} ${item.category}'
          .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  String _categoryKey(String category) {
    return category.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
  }

  Future<void> _openSnippetEditor(BuildContext context) async {
    final result = await Navigator.of(context).push<_SnippetDraft>(
      MaterialPageRoute(builder: (_) => const _SnippetEditorPage()),
    );
    if (result == null) return;

    await ref
        .read(snippetListProvider.notifier)
        .save(
          name: result.name,
          command: result.command,
          category: result.category,
        );
  }
}

class _SnippetDraft {
  final String name;
  final String command;
  final String category;

  const _SnippetDraft({
    required this.name,
    required this.command,
    required this.category,
  });
}

class _SnippetEditorPage extends StatefulWidget {
  const _SnippetEditorPage();

  @override
  State<_SnippetEditorPage> createState() => _SnippetEditorPageState();
}

class _SnippetEditorPageState extends State<_SnippetEditorPage> {
  final _nameController = TextEditingController();
  final _commandController = TextEditingController();
  final _categoryController = TextEditingController(text: 'general');

  @override
  void dispose() {
    _nameController.dispose();
    _commandController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Snippet')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                key: const Key('snippet-form-name'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('snippet-form-command'),
                controller: _commandController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Command'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('snippet-form-category'),
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('snippet-form-save'),
                  onPressed: () {
                    Navigator.of(context).pop(
                      _SnippetDraft(
                        name: _nameController.text,
                        command: _commandController.text,
                        category: _categoryController.text,
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
