import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final service = ref.read(isarServiceProvider);
  return IsarTagRepository(service);
});

final tagsStreamProvider = StreamProvider<List<Tag>>((ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.watchAll();
});
