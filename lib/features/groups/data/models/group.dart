import 'package:isar/isar.dart';

part 'group.g.dart';

@collection
class Group {
  Id id = Isar.autoIncrement;
  late String name;
  int sortOrder = 0;
}
