import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/data/isar_service.dart';
import 'package:simptem/features/hosts/data/host_repository.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

final isarServiceProvider = Provider<IsarService>((ref) {
  return IsarService();
});

final hostRepositoryProvider = Provider<HostRepository>((ref) {
  final service = ref.read(isarServiceProvider);
  return IsarHostRepository(service);
});

final hostsStreamProvider = StreamProvider<List<Host>>((ref) {
  final repo = ref.watch(hostRepositoryProvider);
  return repo.watchAll();
});
