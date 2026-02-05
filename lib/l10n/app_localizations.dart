import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SimpTerm'**
  String get appTitle;

  /// No description provided for @navHosts.
  ///
  /// In en, this message translates to:
  /// **'Hosts'**
  String get navHosts;

  /// No description provided for @navTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get navTerminal;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get languageChinese;

  /// No description provided for @hostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hosts'**
  String get hostsTitle;

  /// No description provided for @hostsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search hosts'**
  String get hostsSearchHint;

  /// No description provided for @hostsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No hosts yet'**
  String get hostsEmptyTitle;

  /// No description provided for @hostsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to connect quickly'**
  String get hostsEmptySubtitle;

  /// No description provided for @hostsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String hostsLoadFailed(Object error);

  /// No description provided for @quickConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Connect'**
  String get quickConnectTitle;

  /// No description provided for @quickConnectImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get quickConnectImport;

  /// No description provided for @quickConnectPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get quickConnectPassword;

  /// No description provided for @quickConnectPrivateKey.
  ///
  /// In en, this message translates to:
  /// **'Private Key'**
  String get quickConnectPrivateKey;

  /// No description provided for @quickConnectHostLabel.
  ///
  /// In en, this message translates to:
  /// **'Host / IP'**
  String get quickConnectHostLabel;

  /// No description provided for @quickConnectHostHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.0.10'**
  String get quickConnectHostHint;

  /// No description provided for @quickConnectUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get quickConnectUsername;

  /// No description provided for @quickConnectUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'root'**
  String get quickConnectUsernameHint;

  /// No description provided for @quickConnectPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get quickConnectPasswordHint;

  /// No description provided for @quickConnectPrivateKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste or import private key'**
  String get quickConnectPrivateKeyHint;

  /// No description provided for @quickConnectImportKeyFile.
  ///
  /// In en, this message translates to:
  /// **'Import key file'**
  String get quickConnectImportKeyFile;

  /// No description provided for @quickConnectPasteKey.
  ///
  /// In en, this message translates to:
  /// **'Paste key'**
  String get quickConnectPasteKey;

  /// No description provided for @quickConnectPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase (optional)'**
  String get quickConnectPassphrase;

  /// No description provided for @quickConnectPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get quickConnectPort;

  /// No description provided for @quickConnectSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get quickConnectSave;

  /// No description provided for @quickConnectConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get quickConnectConnect;

  /// No description provided for @quickConnectEnterField.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String quickConnectEnterField(Object label);

  /// No description provided for @terminalTitle.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get terminalTitle;

  /// No description provided for @terminalStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get terminalStatusConnected;

  /// No description provided for @terminalStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get terminalStatusConnecting;

  /// No description provided for @terminalStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get terminalStatusError;

  /// No description provided for @terminalStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get terminalStatusDisconnected;

  /// No description provided for @errorClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get errorClipboardEmpty;

  /// No description provided for @errorInvalidSshCommand.
  ///
  /// In en, this message translates to:
  /// **'Invalid SSH command'**
  String get errorInvalidSshCommand;

  /// No description provided for @errorReadKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read private key'**
  String get errorReadKeyFailed;

  /// No description provided for @errorIncompleteForm.
  ///
  /// In en, this message translates to:
  /// **'Please complete connection info'**
  String get errorIncompleteForm;

  /// No description provided for @errorConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get errorConnectFailed;

  /// No description provided for @errorMissingCredentials.
  ///
  /// In en, this message translates to:
  /// **'Missing credentials. Reconnect and enable Save.'**
  String get errorMissingCredentials;

  /// No description provided for @errorCorruptCredentials.
  ///
  /// In en, this message translates to:
  /// **'Credentials are corrupted. Reconnect.'**
  String get errorCorruptCredentials;

  /// No description provided for @errorConnectionFailedWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {details}'**
  String errorConnectionFailedWithDetails(Object details);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
