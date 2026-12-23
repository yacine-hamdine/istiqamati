import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'Istiqamati'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Serene, offline-first Islamic companion'**
  String get appTagline;

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineBadge;

  /// No description provided for @privacyPledgeTitle.
  ///
  /// In en, this message translates to:
  /// **'100% Local & Private'**
  String get privacyPledgeTitle;

  /// No description provided for @privacyPledgeBody.
  ///
  /// In en, this message translates to:
  /// **'Zero ads, zero trackers, zero servers. Your prayers, routines, and notes stay on this device.'**
  String get privacyPledgeBody;

  /// Bottom navigation tab label for Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navRoutines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get navRoutines;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navTools;

  /// No description provided for @routeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings & Privacy'**
  String get routeSettings;

  /// No description provided for @routeSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local-first control center'**
  String get routeSettingsSubtitle;

  /// No description provided for @routeBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & Sync'**
  String get routeBackup;

  /// No description provided for @routeBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local JSON export and private Drive AppData sync'**
  String get routeBackupSubtitle;

  /// No description provided for @routePackManager.
  ///
  /// In en, this message translates to:
  /// **'Offline Data Packs'**
  String get routePackManager;

  /// No description provided for @routePackManagerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Mushaf and Hadith offline packs'**
  String get routePackManagerSubtitle;

  /// No description provided for @routeQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla Compass'**
  String get routeQibla;

  /// No description provided for @routeQiblaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the direction of the Kaaba offline'**
  String get routeQiblaSubtitle;

  /// No description provided for @routeMap.
  ///
  /// In en, this message translates to:
  /// **'Mosques & Halal Map'**
  String get routeMap;

  /// No description provided for @routeMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore nearby mosques and halal places'**
  String get routeMapSubtitle;

  /// No description provided for @routeCalendar.
  ///
  /// In en, this message translates to:
  /// **'Hijri Calendar'**
  String get routeCalendar;

  /// No description provided for @routeCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dual calendar and Islamic events'**
  String get routeCalendarSubtitle;

  /// No description provided for @routeAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get routeAdhkar;

  /// No description provided for @routeAdhkarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily supplications and Hisn al-Muslim'**
  String get routeAdhkarSubtitle;

  /// No description provided for @routeNamesOfAllah.
  ///
  /// In en, this message translates to:
  /// **'99 Names of Allah'**
  String get routeNamesOfAllah;

  /// No description provided for @routeNamesOfAllahSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Asma ul-Husna with meanings'**
  String get routeNamesOfAllahSubtitle;

  /// No description provided for @routeHistory.
  ///
  /// In en, this message translates to:
  /// **'Islamic History'**
  String get routeHistory;

  /// No description provided for @routeHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Key milestones and prophetic timeline'**
  String get routeHistorySubtitle;

  /// No description provided for @routeSupport.
  ///
  /// In en, this message translates to:
  /// **'Support Istiqamati'**
  String get routeSupport;

  /// No description provided for @routeSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Voluntary Sadaqah Jariyah and open-source info'**
  String get routeSupportSubtitle;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @prayerJumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get prayerJumuah;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next Prayer'**
  String get nextPrayer;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get timeRemaining;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimesTitle;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Foundation Ready'**
  String get commonComingSoon;

  /// No description provided for @commonPlaceholderDescription.
  ///
  /// In en, this message translates to:
  /// **'This screen shell is wired to the navigation and design system and ready for feature implementation.'**
  String get commonPlaceholderDescription;

  /// No description provided for @commonOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get commonOffline;

  /// No description provided for @commonExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get commonExplore;

  /// No description provided for @commonQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get commonQuickLinks;

  /// No description provided for @commonManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get commonManage;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get commonBookmark;

  /// No description provided for @verseOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Verse of the Day'**
  String get verseOfTheDay;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get settingsThemeMode;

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

  /// No description provided for @settingsLanguageAndScript.
  ///
  /// In en, this message translates to:
  /// **'Language & Script'**
  String get settingsLanguageAndScript;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguage;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsQuranScript.
  ///
  /// In en, this message translates to:
  /// **'Preferred Quran Script'**
  String get settingsQuranScript;

  /// No description provided for @scriptWarsh.
  ///
  /// In en, this message translates to:
  /// **'Warsh \'an Nafi\''**
  String get scriptWarsh;

  /// No description provided for @scriptHafs.
  ///
  /// In en, this message translates to:
  /// **'Hafs \'an Asim'**
  String get scriptHafs;

  /// No description provided for @settingsPrayerAndAlarms.
  ///
  /// In en, this message translates to:
  /// **'Prayer & Alarms'**
  String get settingsPrayerAndAlarms;

  /// No description provided for @settingsCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get settingsCalculationMethod;

  /// No description provided for @settingsHijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Hijri Date Adjustment'**
  String get settingsHijriAdjustment;

  /// No description provided for @settingsBatteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization'**
  String get settingsBatteryOptimization;

  /// No description provided for @settingsOfflinePacks.
  ///
  /// In en, this message translates to:
  /// **'Offline Data Packs'**
  String get settingsOfflinePacks;

  /// No description provided for @settingsBackupAndSync.
  ///
  /// In en, this message translates to:
  /// **'Backup & Sync'**
  String get settingsBackupAndSync;

  /// No description provided for @settingsAboutAndSupport.
  ///
  /// In en, this message translates to:
  /// **'About & Support'**
  String get settingsAboutAndSupport;

  /// No description provided for @settingsOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source & Licenses'**
  String get settingsOpenSourceLicenses;

  /// No description provided for @settingsSupportDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Support Development'**
  String get settingsSupportDevelopment;

  /// No description provided for @packsStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Storage'**
  String get packsStorageTitle;

  /// No description provided for @packsStorageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No offline packs installed yet'**
  String get packsStorageEmpty;

  /// No description provided for @packsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: showing built-in catalog. Connect to fetch the latest manifest.'**
  String get packsOfflineBanner;

  /// No description provided for @packsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get packsRefresh;

  /// No description provided for @packsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get packsFilterAll;

  /// No description provided for @packsFilterQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get packsFilterQuran;

  /// No description provided for @packsFilterTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get packsFilterTranslations;

  /// No description provided for @packsFilterHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get packsFilterHadith;

  /// No description provided for @packsInstalledBadge.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get packsInstalledBadge;

  /// No description provided for @packsUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get packsUpdateAvailable;

  /// No description provided for @packsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get packsDownload;

  /// No description provided for @packsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get packsDownloading;

  /// No description provided for @packsVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying integrity…'**
  String get packsVerifying;

  /// No description provided for @packsExtracting.
  ///
  /// In en, this message translates to:
  /// **'Extracting…'**
  String get packsExtracting;

  /// No description provided for @packsInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get packsInstalling;

  /// No description provided for @packsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove offline pack?'**
  String get packsDeleteTitle;

  /// No description provided for @packsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\" from this device to free storage? You can download it again anytime.'**
  String packsDeleteMessage(String title);

  /// No description provided for @packsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get packsDeleteConfirm;

  /// No description provided for @packsDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Removed {title}'**
  String packsDeletedMessage(String title);

  /// No description provided for @packsInstalledMessage.
  ///
  /// In en, this message translates to:
  /// **'Installed {title}'**
  String packsInstalledMessage(String title);

  /// No description provided for @packsDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please check your connection and retry.'**
  String get packsDownloadFailed;

  /// No description provided for @packsIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'Integrity check failed (SHA-256 mismatch). File was discarded.'**
  String get packsIntegrityFailed;

  /// No description provided for @packsNoUrlConfigured.
  ///
  /// In en, this message translates to:
  /// **'No download URL is configured in this manifest yet.'**
  String get packsNoUrlConfigured;

  /// No description provided for @packsSectionQuranText.
  ///
  /// In en, this message translates to:
  /// **'Quran Text (Mushaf)'**
  String get packsSectionQuranText;

  /// No description provided for @packsSectionQuranTranslations.
  ///
  /// In en, this message translates to:
  /// **'Quran Translations'**
  String get packsSectionQuranTranslations;

  /// No description provided for @packsSectionHadith.
  ///
  /// In en, this message translates to:
  /// **'The 9 Hadith Books (Kutub al-Tis\'a)'**
  String get packsSectionHadith;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
