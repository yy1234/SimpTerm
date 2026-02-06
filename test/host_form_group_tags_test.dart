import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/features/groups/data/group_repository.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';
import 'package:simptem/features/tags/data/tag_repository.dart';

import 'test_app.dart';

void main() {
  testWidgets('host form shows group and tags sections', (tester) async {
    final groupRepo = InMemoryGroupRepository();
    final tagRepo = InMemoryTagRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupRepositoryProvider.overrideWithValue(groupRepo),
          tagRepositoryProvider.overrideWithValue(tagRepo),
        ],
        child: buildTestApp(const HostFormPage()),
      ),
    );
    await tester.pump();

    expect(find.text('Group'), findsOneWidget);
    expect(find.text('Tags'), findsOneWidget);
    expect(find.byKey(const Key('add-group-button')), findsOneWidget);
    expect(find.byKey(const Key('add-tag-button')), findsOneWidget);
  });
}
