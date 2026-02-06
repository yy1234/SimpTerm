import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/groups/data/models/group.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  final service = ref.read(isarServiceProvider);
  return IsarGroupRepository(service);
});

final groupsStreamProvider = StreamProvider<List<Group>>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.watchAll();
});
