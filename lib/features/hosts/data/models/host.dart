import 'package:isar/isar.dart';

part 'host.g.dart';

@collection
class Host {
  Id id = Isar.autoIncrement;
  late String alias;
  late String hostname;
  int port = 22;
  late String username;
  String authType = 'password';
  List<int> tagIds = [];
  int? groupId;
  DateTime? lastUsedAt;
  String osType = 'linux';
}
