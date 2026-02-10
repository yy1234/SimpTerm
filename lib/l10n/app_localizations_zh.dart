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
  String get navConnections => '连接';

  @override
  String get navSettings => '我的';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsThemeLabel => '主题';

  @override
  String get settingsLanguageLabel => '语言';

  @override
  String get settingsFontFamily => '字体';

  @override
  String get settingsFontSize => '字号';

  @override
  String get settingsBiometricLock => '生物识别锁';

  @override
  String get settingsBiometricLockSubtitle => '打开应用时需要认证';

  @override
  String get settingsVersion => '版本';

  @override
  String get sectionAppearance => '外观';

  @override
  String get sectionTerminal => '终端';

  @override
  String get sectionSecurity => '安全';

  @override
  String get sectionAbout => '关于';

  @override
  String get sectionConnection => '连接';

  @override
  String get sectionAuthentication => '认证';

  @override
  String get sectionIdentity => '标识';

  @override
  String get sectionOrganization => '组织';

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
  String get hostsSearchNoResults => '没有匹配的主机';

  @override
  String get hostsEmptyTitle => '暂无主机';

  @override
  String get hostsEmptySubtitle => '点击 + 快速连接';

  @override
  String hostsLoadFailed(Object error) {
    return '加载失败: $error';
  }

  @override
  String get addHost => '新增主机';

  @override
  String get editHost => '编辑主机';

  @override
  String get deleteHostTitle => '删除主机？';

  @override
  String get ungrouped => '未分组';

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
  String terminalStatusErrorWithDetails(Object details) {
    return '错误：$details';
  }

  @override
  String get terminalStatusDisconnected => '已断开';

  @override
  String get connectionsEmptyTitle => '无活跃连接';

  @override
  String get connectionsEmptySubtitle => '从主机列表连接到服务器';

  @override
  String get aliasLabel => '别名';

  @override
  String get aliasHint => '我的服务器';

  @override
  String get groupLabel => '分组';

  @override
  String get groupNameHint => '分组名称';

  @override
  String get tagsLabel => '标签';

  @override
  String get tagNameHint => '标签名称';

  @override
  String get newGroup => '新建分组';

  @override
  String get newTag => '新建标签';

  @override
  String get none => '无';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get add => '添加';

  @override
  String get disconnect => '断开';

  @override
  String get reconnect => '重连';

  @override
  String get terminalReconnectFailed => '重连失败';

  @override
  String terminalReconnectFailedWithReason(Object reason) {
    return '重连失败：$reason';
  }

  @override
  String get closeTab => '关闭标签';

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

  @override
  String get profileTitle => '个人';

  @override
  String get profileAccountSubtitle => '安全、云和订阅';

  @override
  String get profileSshId => 'SSH.id';

  @override
  String get profileHelpFeedback => '帮助与反馈';

  @override
  String get profileDiscordTitle => '加入我们的 Discord';

  @override
  String get profileDiscordSubtitle => '分享你对 SimpTerm iOS 的反馈，并获取最新动态。';

  @override
  String get profileShareFeedback => '分享反馈';

  @override
  String get profileComingSoon => '敬请期待';

  @override
  String get profileAccountCenterTitle => '账号中心';

  @override
  String get profileCloudSync => '云同步';

  @override
  String get profileSubscription => '订阅';

  @override
  String get profileSshIdTitle => 'SSH.id';

  @override
  String get profileHelpTitle => '帮助与反馈';

  @override
  String get profileFaq => '常见问题';

  @override
  String get profileContactSupport => '联系支持';

  @override
  String get settingsTerminalTheme => '终端主题';

  @override
  String get terminalThemeFollowSystem => '跟随应用主题';

  @override
  String get settingsCursorStyle => '光标样式';

  @override
  String get settingsReconnectAttempts => '重连次数';

  @override
  String get settingsReconnectDelay => '重连基础间隔';

  @override
  String get settingsReconnectDelayUnitSeconds => '秒';

  @override
  String get settingsReconnectDisabled => '已关闭';

  @override
  String get cursorStyleBlock => '块状';

  @override
  String get cursorStyleUnderline => '下划线';

  @override
  String get cursorStyleBar => '竖线';

  @override
  String get hostTerminalFollowGlobal => '跟随全局设置';
}
