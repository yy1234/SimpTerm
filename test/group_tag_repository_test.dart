import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

void main() {
  test('in memory group/tag repo upsert and list', () async {
    final groupRepo = InMemoryGroupRepository();
    final tagRepo = InMemoryTagRepository();

    final group = Group()..name = 'Servers';
    final tag = Tag()..name = 'Prod';

    await groupRepo.upsert(group);
    await tagRepo.upsert(tag);

    final groups = await groupRepo.getAll();
    final tags = await tagRepo.getAll();

    expect(groups.length, 1);
    expect(groups.first.name, 'Servers');
    expect(tags.length, 1);
    expect(tags.first.name, 'Prod');
  });
}
