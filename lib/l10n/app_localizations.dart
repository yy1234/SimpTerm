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

  /// No description provided for @navConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get navConnections;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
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

  /// No description provided for @settingsFontFamily.
  ///
  /// In en, this message translates to:
  /// **'Font Family'**
  String get settingsFontFamily;

  /// No description provided for @settingsFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get settingsFontSize;

  /// No description provided for @settingsBiometricLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Lock'**
  String get settingsBiometricLock;

  /// No description provided for @settingsBiometricLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require authentication to open'**
  String get settingsBiometricLockSubtitle;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @sectionTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get sectionTerminal;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @sectionConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get sectionConnection;

  /// No description provided for @sectionAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get sectionAuthentication;

  /// No description provided for @sectionIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get sectionIdentity;

  /// No description provided for @sectionOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get sectionOrganization;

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

  /// No description provided for @hostsSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching hosts'**
  String get hostsSearchNoResults;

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

  /// No description provided for @addHost.
  ///
  /// In en, this message translates to:
  /// **'Add Host'**
  String get addHost;

  /// No description provided for @editHost.
  ///
  /// In en, this message translates to:
  /// **'Edit Host'**
  String get editHost;

  /// No description provided for @deleteHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete host?'**
  String get deleteHostTitle;

  /// No description provided for @ungrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get ungrouped;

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

  /// No description provided for @terminalStatusErrorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {details}'**
  String terminalStatusErrorWithDetails(Object details);

  /// No description provided for @terminalStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get terminalStatusDisconnected;

  /// No description provided for @connectionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No active connections'**
  String get connectionsEmptyTitle;

  /// No description provided for @connectionsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to a host from the Hosts tab'**
  String get connectionsEmptySubtitle;

  /// No description provided for @aliasLabel.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get aliasLabel;

  /// No description provided for @aliasHint.
  ///
  /// In en, this message translates to:
  /// **'My server'**
  String get aliasHint;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameHint;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagNameHint;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get newGroup;

  /// No description provided for @newTag.
  ///
  /// In en, this message translates to:
  /// **'New Tag'**
  String get newTag;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @terminalReconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Reconnect failed'**
  String get terminalReconnectFailed;

  /// No description provided for @terminalReconnectFailedWithReason.
  ///
  /// In en, this message translates to:
  /// **'Reconnect failed: {reason}'**
  String terminalReconnectFailedWithReason(Object reason);

  /// No description provided for @closeTab.
  ///
  /// In en, this message translates to:
  /// **'Close Tab'**
  String get closeTab;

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

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security, Cloud, and Subscription'**
  String get profileAccountSubtitle;

  /// No description provided for @profileSshId.
  ///
  /// In en, this message translates to:
  /// **'SSH.id'**
  String get profileSshId;

  /// No description provided for @profileHelpFeedback.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get profileHelpFeedback;

  /// No description provided for @profileDiscordTitle.
  ///
  /// In en, this message translates to:
  /// **'Join our Discord'**
  String get profileDiscordTitle;

  /// No description provided for @profileDiscordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback on the SimpTerm iOS app and get the latest updates in our Discord community.'**
  String get profileDiscordSubtitle;

  /// No description provided for @profileShareFeedback.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback'**
  String get profileShareFeedback;

  /// No description provided for @profileComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get profileComingSoon;

  /// No description provided for @profileAccountCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountCenterTitle;

  /// No description provided for @profileCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get profileCloudSync;

  /// No description provided for @profileSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get profileSubscription;

  /// No description provided for @profileSshIdTitle.
  ///
  /// In en, this message translates to:
  /// **'SSH.id'**
  String get profileSshIdTitle;

  /// No description provided for @profileHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Feedback'**
  String get profileHelpTitle;

  /// No description provided for @profileFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get profileFaq;

  /// No description provided for @profileContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get profileContactSupport;

  /// No description provided for @settingsTerminalTheme.
  ///
  /// In en, this message translates to:
  /// **'Terminal Theme'**
  String get settingsTerminalTheme;

  /// No description provided for @terminalThemeFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow app theme'**
  String get terminalThemeFollowSystem;

  /// No description provided for @settingsCursorStyle.
  ///
  /// In en, this message translates to:
  /// **'Cursor Style'**
  String get settingsCursorStyle;

  /// No description provided for @settingsReconnectAttempts.
  ///
  /// In en, this message translates to:
  /// **'Reconnect Attempts'**
  String get settingsReconnectAttempts;

  /// No description provided for @settingsReconnectDelay.
  ///
  /// In en, this message translates to:
  /// **'Reconnect Delay'**
  String get settingsReconnectDelay;

  /// No description provided for @settingsReconnectDelayUnitSeconds.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get settingsReconnectDelayUnitSeconds;

  /// No description provided for @settingsReconnectDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get settingsReconnectDisabled;

  /// No description provided for @cursorStyleBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get cursorStyleBlock;

  /// No description provided for @cursorStyleUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get cursorStyleUnderline;

  /// No description provided for @cursorStyleBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get cursorStyleBar;

  /// No description provided for @hostTerminalFollowGlobal.
  ///
  /// In en, this message translates to:
  /// **'Follow global setting'**
  String get hostTerminalFollowGlobal;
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
