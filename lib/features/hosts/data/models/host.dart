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

  /// 主机级终端主题覆盖；为空时表示跟随全局设置。
  String? terminalThemeIdOverride;

  /// 主机级终端字号覆盖；为空时表示跟随全局设置。
  double? terminalFontSizeOverride;

  /// 主机级终端光标样式覆盖（block / underline / bar）；为空时跟随全局。
  String? terminalCursorStyleOverride;
}
