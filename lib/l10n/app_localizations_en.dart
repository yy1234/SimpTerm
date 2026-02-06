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
  String get navTerminal => 'Terminal';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsLanguageLabel => 'Language';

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
  String get hostsEmptyTitle => 'No hosts yet';

  @override
  String get hostsEmptySubtitle => 'Tap + to connect quickly';

  @override
  String hostsLoadFailed(Object error) {
    return 'Load failed: $error';
  }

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
  String get terminalStatusDisconnected => 'Disconnected';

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
}
