// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SimpTerm';

  @override
  String get navHosts => 'Hosts';

  @override
  String get navConnections => 'Connections';

  @override
  String get navSettings => 'Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsFontFamily => 'Font Family';

  @override
  String get settingsFontSize => 'Font Size';

  @override
  String get settingsBiometricLock => 'Biometric Lock';

  @override
  String get settingsBiometricLockSubtitle => 'Require authentication to open';

  @override
  String get settingsVersion => 'Version';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionTerminal => 'Terminal';

  @override
  String get sectionSecurity => 'Security';

  @override
  String get sectionAbout => 'About';

  @override
  String get sectionConnection => 'Connection';

  @override
  String get sectionAuthentication => 'Authentication';

  @override
  String get sectionIdentity => 'Identity';

  @override
  String get sectionOrganization => 'Organization';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => 'Chinese';

  @override
  String get hostsTitle => 'Hosts';

  @override
  String get hostsSearchHint => 'Search hosts';

  @override
  String get hostsSearchNoResults => 'No matching hosts';

  @override
  String get hostsEmptyTitle => 'No hosts yet';

  @override
  String get hostsEmptySubtitle => 'Tap + to connect quickly';

  @override
  String hostsLoadFailed(Object error) {
    return 'Load failed: $error';
  }

  @override
  String get addHost => 'Add Host';

  @override
  String get editHost => 'Edit Host';

  @override
  String get deleteHostTitle => 'Delete host?';

  @override
  String get ungrouped => 'Ungrouped';

  @override
  String get quickConnectTitle => 'Quick Connect';

  @override
  String get quickConnectImport => 'Import';

  @override
  String get quickConnectPassword => 'Password';

  @override
  String get quickConnectPrivateKey => 'Private Key';

  @override
  String get quickConnectHostLabel => 'Host / IP';

  @override
  String get quickConnectHostHint => '192.168.0.10';

  @override
  String get quickConnectUsername => 'Username';

  @override
  String get quickConnectUsernameHint => 'root';

  @override
  String get quickConnectPasswordHint => 'Required';

  @override
  String get quickConnectPrivateKeyHint => 'Paste or import private key';

  @override
  String get quickConnectImportKeyFile => 'Import key file';

  @override
  String get quickConnectPasteKey => 'Paste key';

  @override
  String get quickConnectPassphrase => 'Passphrase (optional)';

  @override
  String get quickConnectPort => 'Port';

  @override
  String get quickConnectSave => 'Save';

  @override
  String get quickConnectConnect => 'Connect';

  @override
  String quickConnectEnterField(Object label) {
    return 'Enter $label';
  }

  @override
  String get terminalTitle => 'Terminal';

  @override
  String get terminalStatusConnected => 'Connected';

  @override
  String get terminalStatusConnecting => 'Connecting';

  @override
  String get terminalStatusError => 'Error';

  @override
  String terminalStatusErrorWithDetails(Object details) {
    return 'Error: $details';
  }

  @override
  String get terminalStatusDisconnected => 'Disconnected';

  @override
  String get connectionsEmptyTitle => 'No active connections';

  @override
  String get connectionsEmptySubtitle => 'Connect to a host from the Hosts tab';

  @override
  String get aliasLabel => 'Alias';

  @override
  String get aliasHint => 'My server';

  @override
  String get groupLabel => 'Group';

  @override
  String get groupNameHint => 'Group name';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagNameHint => 'Tag name';

  @override
  String get newGroup => 'New Group';

  @override
  String get newTag => 'New Tag';

  @override
  String get none => 'None';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get terminalReconnectFailed => 'Reconnect failed';

  @override
  String terminalReconnectFailedWithReason(Object reason) {
    return 'Reconnect failed: $reason';
  }

  @override
  String get closeTab => 'Close Tab';

  @override
  String get errorClipboardEmpty => 'Clipboard is empty';

  @override
  String get errorInvalidSshCommand => 'Invalid SSH command';

  @override
  String get errorReadKeyFailed => 'Failed to read private key';

  @override
  String get errorIncompleteForm => 'Please complete connection info';

  @override
  String get errorConnectFailed => 'Connection failed';

  @override
  String get errorMissingCredentials =>
      'Missing credentials. Reconnect and enable Save.';

  @override
  String get errorCorruptCredentials => 'Credentials are corrupted. Reconnect.';

  @override
  String errorConnectionFailedWithDetails(Object details) {
    return 'Connection failed: $details';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccountSubtitle => 'Security, Cloud, and Subscription';

  @override
  String get profileSshId => 'SSH.id';

  @override
  String get profileHelpFeedback => 'Help & Feedback';

  @override
  String get profileDiscordTitle => 'Join our Discord';

  @override
  String get profileDiscordSubtitle =>
      'Share your feedback on the SimpTerm iOS app and get the latest updates in our Discord community.';

  @override
  String get profileShareFeedback => 'Share your feedback';

  @override
  String get profileComingSoon => 'Coming soon';

  @override
  String get profileAccountCenterTitle => 'Account';

  @override
  String get profileCloudSync => 'Cloud Sync';

  @override
  String get profileSubscription => 'Subscription';

  @override
  String get profileSshIdTitle => 'SSH.id';

  @override
  String get profileHelpTitle => 'Help & Feedback';

  @override
  String get profileFaq => 'FAQ';

  @override
  String get profileContactSupport => 'Contact Support';

  @override
  String get settingsTerminalTheme => 'Terminal Theme';

  @override
  String get terminalThemeFollowSystem => 'Follow app theme';

  @override
  String get settingsCursorStyle => 'Cursor Style';

  @override
  String get settingsReconnectAttempts => 'Reconnect Attempts';

  @override
  String get settingsReconnectDelay => 'Reconnect Delay';

  @override
  String get settingsReconnectDelayUnitSeconds => 's';

  @override
  String get settingsReconnectDisabled => 'Disabled';

  @override
  String get cursorStyleBlock => 'Block';

  @override
  String get cursorStyleUnderline => 'Underline';

  @override
  String get cursorStyleBar => 'Bar';

  @override
  String get hostTerminalFollowGlobal => 'Follow global setting';
}
