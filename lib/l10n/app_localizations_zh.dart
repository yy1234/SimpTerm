// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'SimpTerm';

  @override
  String get navHosts => '主机';

  @override
  String get navTerminal => '终端';

  @override
  String get navSettings => '设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsThemeLabel => '主题';

  @override
  String get settingsLanguageLabel => '语言';

  @override
  String get themeSystem => '系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get languageEnglish => '英文';

  @override
  String get languageChinese => '中文';

  @override
  String get hostsTitle => '主机';

  @override
  String get hostsSearchHint => '搜索主机';

  @override
  String get hostsEmptyTitle => '暂无主机';

  @override
  String get hostsEmptySubtitle => '点击 + 快速连接';

  @override
  String hostsLoadFailed(Object error) {
    return '加载失败: $error';
  }

  @override
  String get quickConnectTitle => '快速连接';

  @override
  String get quickConnectImport => '导入';

  @override
  String get quickConnectPassword => '密码';

  @override
  String get quickConnectPrivateKey => '私钥';

  @override
  String get quickConnectHostLabel => '主机 / IP';

  @override
  String get quickConnectHostHint => '192.168.0.10';

  @override
  String get quickConnectUsername => '用户名';

  @override
  String get quickConnectUsernameHint => 'root';

  @override
  String get quickConnectPasswordHint => '必填';

  @override
  String get quickConnectPrivateKeyHint => '粘贴或导入私钥';

  @override
  String get quickConnectImportKeyFile => '导入私钥文件';

  @override
  String get quickConnectPasteKey => '粘贴私钥';

  @override
  String get quickConnectPassphrase => '口令（可选）';

  @override
  String get quickConnectPort => '端口';

  @override
  String get quickConnectSave => '保存';

  @override
  String get quickConnectConnect => '连接';

  @override
  String quickConnectEnterField(Object label) {
    return '请输入$label';
  }

  @override
  String get terminalTitle => '终端';

  @override
  String get terminalStatusConnected => '已连接';

  @override
  String get terminalStatusConnecting => '连接中';

  @override
  String get terminalStatusError => '错误';

  @override
  String get terminalStatusDisconnected => '已断开';

  @override
  String get errorClipboardEmpty => '剪贴板为空';

  @override
  String get errorInvalidSshCommand => '无法解析 SSH 命令';

  @override
  String get errorReadKeyFailed => '读取私钥失败';

  @override
  String get errorIncompleteForm => '请填写完整连接信息';

  @override
  String get errorConnectFailed => '连接失败';

  @override
  String get errorMissingCredentials => '未保存凭据，请重新连接并开启保存';

  @override
  String get errorCorruptCredentials => '凭据已损坏，请重新连接';

  @override
  String errorConnectionFailedWithDetails(Object details) {
    return '连接失败：$details';
  }
}
