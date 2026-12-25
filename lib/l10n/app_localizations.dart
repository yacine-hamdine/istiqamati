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

  /// No description provided for @prayerMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get prayerMidnight;

  /// No description provided for @prayerLastThird.
  ///
  /// In en, this message translates to:
  /// **'Last Third'**
  String get prayerLastThird;

  /// No description provided for @prayerAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get prayerAdhan;

  /// No description provided for @prayerTodaysPrayers.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Prayers'**
  String get prayerTodaysPrayers;

  /// No description provided for @prayerRemainingShort.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get prayerRemainingShort;

  /// No description provided for @prayerMadhab.
  ///
  /// In en, this message translates to:
  /// **'Asr Calculation (Madhab)'**
  String get prayerMadhab;

  /// No description provided for @madhabShafi.
  ///
  /// In en, this message translates to:
  /// **'Shafi / Maliki / Hanbali'**
  String get madhabShafi;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @methodAlgeria.
  ///
  /// In en, this message translates to:
  /// **'Algeria (18° / 17°)'**
  String get methodAlgeria;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'MWL'**
  String get methodMwl;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get methodUmmAlQura;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'ISNA'**
  String get methodIsna;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian'**
  String get methodEgyptian;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get methodKarachi;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get methodDubai;

  /// No description provided for @methodTurkey.
  ///
  /// In en, this message translates to:
  /// **'Diyanet'**
  String get methodTurkey;

  /// No description provided for @methodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get methodCustom;

  /// No description provided for @customFajrAngle.
  ///
  /// In en, this message translates to:
  /// **'Fajr angle (°)'**
  String get customFajrAngle;

  /// No description provided for @customIshaAngle.
  ///
  /// In en, this message translates to:
  /// **'Isha angle (°)'**
  String get customIshaAngle;

  /// No description provided for @locationSelectCity.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get locationSelectCity;

  /// No description provided for @locationUseGps.
  ///
  /// In en, this message translates to:
  /// **'Use GPS Location'**
  String get locationUseGps;

  /// No description provided for @locationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search city or country...'**
  String get locationSearchHint;

  /// No description provided for @locationDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting location…'**
  String get locationDetecting;

  /// No description provided for @locationGpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS unavailable or denied. Choose a city offline below.'**
  String get locationGpsUnavailable;

  /// No description provided for @locationOfflineCitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Offline directory • No network required'**
  String get locationOfflineCitiesHint;

  /// No description provided for @notifReliabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Reliability Check'**
  String get notifReliabilityTitle;

  /// No description provided for @notifReliabilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ensure Adhan alarms fire on time'**
  String get notifReliabilitySubtitle;

  /// No description provided for @notifStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Exact Adhan Ready'**
  String get notifStatusReady;

  /// No description provided for @notifStatusNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs Attention'**
  String get notifStatusNeedsAttention;

  /// No description provided for @notifPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications Permission'**
  String get notifPermissionTitle;

  /// No description provided for @notifPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Required to show prayer and Adhkar alerts.'**
  String get notifPermissionDesc;

  /// No description provided for @notifExactAlarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact Alarms'**
  String get notifExactAlarmTitle;

  /// No description provided for @notifExactAlarmDesc.
  ///
  /// In en, this message translates to:
  /// **'Allows Adhan to trigger at the exact minute even in Doze mode.'**
  String get notifExactAlarmDesc;

  /// No description provided for @notifBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization'**
  String get notifBatteryTitle;

  /// No description provided for @notifBatteryDesc.
  ///
  /// In en, this message translates to:
  /// **'Disable restrictions so Android does not delay or silence alarms.'**
  String get notifBatteryDesc;

  /// No description provided for @notifActionGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get notifActionGrant;

  /// No description provided for @notifActionDisableOptimization.
  ///
  /// In en, this message translates to:
  /// **'Unrestrict'**
  String get notifActionDisableOptimization;

  /// No description provided for @notifActionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open App Settings'**
  String get notifActionOpenSettings;

  /// No description provided for @notifRescheduleNow.
  ///
  /// In en, this message translates to:
  /// **'Reschedule 14-Day Alarms'**
  String get notifRescheduleNow;

  /// No description provided for @notifRescheduledToast.
  ///
  /// In en, this message translates to:
  /// **'Scheduled prayer reminders for the next 14 days'**
  String get notifRescheduledToast;

  /// No description provided for @notifStatusGranted.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get notifStatusGranted;

  /// No description provided for @notifStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get notifStatusMissing;

  /// No description provided for @notifReliabilityGuide.
  ///
  /// In en, this message translates to:
  /// **'Tip: On Samsung/Xiaomi/Huawei devices, also disable sleeping apps for Istiqamati.'**
  String get notifReliabilityGuide;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarWhiteDaysLegend.
  ///
  /// In en, this message translates to:
  /// **'White Days (13–15)'**
  String get calendarWhiteDaysLegend;

  /// No description provided for @calendarUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Celebrations & Key Dates'**
  String get calendarUpcomingEvents;

  /// No description provided for @calendarOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get calendarOngoing;

  /// No description provided for @calendarEventToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarEventToday;

  /// No description provided for @calendarInDays.
  ///
  /// In en, this message translates to:
  /// **'In {count} days'**
  String calendarInDays(int count);

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get calendarNoEvents;

  /// No description provided for @eventRamadanStart.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Starts'**
  String get eventRamadanStart;

  /// No description provided for @eventLaylatAlQadr.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr (Odd Nights)'**
  String get eventLaylatAlQadr;

  /// No description provided for @eventEidAlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get eventEidAlFitr;

  /// No description provided for @eventDhulHijjahTen.
  ///
  /// In en, this message translates to:
  /// **'First 10 Days of Dhul Hijjah'**
  String get eventDhulHijjahTen;

  /// No description provided for @eventDayOfArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get eventDayOfArafah;

  /// No description provided for @eventEidAlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get eventEidAlAdha;

  /// No description provided for @eventIslamicNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get eventIslamicNewYear;

  /// No description provided for @eventAshura.
  ///
  /// In en, this message translates to:
  /// **'Ashura (9th & 10th Muharram)'**
  String get eventAshura;

  /// No description provided for @eventWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'White Days Fasting (13–15)'**
  String get eventWhiteDays;

  /// No description provided for @homeDailyIstiqama.
  ///
  /// In en, this message translates to:
  /// **'Daily Istiqama'**
  String get homeDailyIstiqama;

  /// No description provided for @homeCompletedToday.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} completed today'**
  String homeCompletedToday(int completed, int total);

  /// No description provided for @homeBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Saved to bookmarks'**
  String get homeBookmarked;

  /// No description provided for @homeBookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get homeBookmarkRemoved;

  /// No description provided for @routineAdhkarSabah.
  ///
  /// In en, this message translates to:
  /// **'Adhkar Sabah'**
  String get routineAdhkarSabah;

  /// No description provided for @routineDuha.
  ///
  /// In en, this message translates to:
  /// **'Duha'**
  String get routineDuha;

  /// No description provided for @routineQuranWird.
  ///
  /// In en, this message translates to:
  /// **'Quran Wird'**
  String get routineQuranWird;

  /// No description provided for @routineAdhkarMasaa.
  ///
  /// In en, this message translates to:
  /// **'Adhkar Masaa'**
  String get routineAdhkarMasaa;

  /// No description provided for @routineWhiteDaysFast.
  ///
  /// In en, this message translates to:
  /// **'White Days Fast'**
  String get routineWhiteDaysFast;

  /// No description provided for @quranSurahsOfflineCount.
  ///
  /// In en, this message translates to:
  /// **'114 Surahs • Offline'**
  String get quranSurahsOfflineCount;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Surah, Ayah, or keyword...'**
  String get quranSearchHint;

  /// No description provided for @quranTabSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get quranTabSurah;

  /// No description provided for @quranTabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz / Hizb'**
  String get quranTabJuz;

  /// No description provided for @quranTabBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranTabBookmarks;

  /// No description provided for @quranContinueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue Reading'**
  String get quranContinueReading;

  /// No description provided for @quranAyahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Ayat'**
  String quranAyahCount(int count);

  /// No description provided for @quranMakki.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get quranMakki;

  /// No description provided for @quranMadani.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get quranMadani;

  /// No description provided for @quranJuzLabel.
  ///
  /// In en, this message translates to:
  /// **'Juz {juz}'**
  String quranJuzLabel(int juz);

  /// No description provided for @quranHizbRange.
  ///
  /// In en, this message translates to:
  /// **'Hizb {start}–{end}'**
  String quranHizbRange(int start, int end);

  /// No description provided for @quranPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String quranPageLabel(int page);

  /// No description provided for @quranNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No Quran bookmarks yet'**
  String get quranNoBookmarks;

  /// No description provided for @quranNoBookmarksHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon next to any ayah to save it here.'**
  String get quranNoBookmarksHint;

  /// No description provided for @quranSearchSurahsSection.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get quranSearchSurahsSection;

  /// No description provided for @quranSearchAyahsSection.
  ///
  /// In en, this message translates to:
  /// **'Ayahs & Translations'**
  String get quranSearchAyahsSection;

  /// No description provided for @quranSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching surahs or ayahs found.'**
  String get quranSearchNoResults;

  /// No description provided for @quranStarterIncludedBadge.
  ///
  /// In en, this message translates to:
  /// **'Starter included (Al-Fatiha & Juz Amma)'**
  String get quranStarterIncludedBadge;

  /// No description provided for @quranReadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Quick Reading Settings'**
  String get quranReadingSettings;

  /// No description provided for @quranMushafScript.
  ///
  /// In en, this message translates to:
  /// **'Mushaf Script (Riwayah)'**
  String get quranMushafScript;

  /// No description provided for @quranReadingMode.
  ///
  /// In en, this message translates to:
  /// **'Reading Mode'**
  String get quranReadingMode;

  /// No description provided for @quranModeVerseByVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse-by-Verse'**
  String get quranModeVerseByVerse;

  /// No description provided for @quranModeMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf Page'**
  String get quranModeMushaf;

  /// No description provided for @quranArabicFontSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic Font Size'**
  String get quranArabicFontSize;

  /// No description provided for @quranTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get quranTranslation;

  /// No description provided for @quranTranslationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get quranTranslationNone;

  /// No description provided for @quranTranslationFr.
  ///
  /// In en, this message translates to:
  /// **'FR'**
  String get quranTranslationFr;

  /// No description provided for @quranTranslationEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get quranTranslationEn;

  /// No description provided for @quranTranslationBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get quranTranslationBoth;

  /// No description provided for @quranKeepScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen Awake'**
  String get quranKeepScreenAwake;

  /// No description provided for @quranKeepScreenAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'Prevent screen from dimming while reading'**
  String get quranKeepScreenAwakeHint;

  /// No description provided for @quranJumpToAyah.
  ///
  /// In en, this message translates to:
  /// **'Jump to Ayah'**
  String get quranJumpToAyah;

  /// No description provided for @quranPreviousSurah.
  ///
  /// In en, this message translates to:
  /// **'Previous Surah'**
  String get quranPreviousSurah;

  /// No description provided for @quranNextSurah.
  ///
  /// In en, this message translates to:
  /// **'Next Surah'**
  String get quranNextSurah;

  /// No description provided for @quranCopiedAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah copied'**
  String get quranCopiedAyah;

  /// No description provided for @quranAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get quranAddNote;

  /// No description provided for @quranEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get quranEditNote;

  /// No description provided for @quranNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reflection or note...'**
  String get quranNoteHint;

  /// No description provided for @quranNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get quranNoteSaved;

  /// No description provided for @quranPackRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Full Mushaf Pack'**
  String get quranPackRequiredTitle;

  /// No description provided for @quranPackRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Al-Fatiha and Juz Amma are built in. Download the full {script} pack from Offline Data Packs to read all 114 surahs offline.'**
  String quranPackRequiredBody(String script);

  /// No description provided for @quranOpenPackManager.
  ///
  /// In en, this message translates to:
  /// **'Open Pack Manager'**
  String get quranOpenPackManager;

  /// No description provided for @quranSwitchScriptDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Full {script} pack not downloaded yet. Starter chapters are available offline.'**
  String quranSwitchScriptDownloadHint(String script);

  /// No description provided for @quranTranslationPackMissingHint.
  ///
  /// In en, this message translates to:
  /// **'Download the full translation pack in Offline Data Packs for Surahs 2–77.'**
  String get quranTranslationPackMissingHint;

  /// No description provided for @libraryOfflineArchiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline Archive'**
  String get libraryOfflineArchiveBadge;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Hadith, Adhkar, or 99 Names...'**
  String get librarySearchHint;

  /// No description provided for @libraryQuickCategories.
  ///
  /// In en, this message translates to:
  /// **'Quick Categories'**
  String get libraryQuickCategories;

  /// No description provided for @libraryHadithCollectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'The 9 Hadith Books'**
  String get libraryHadithCollectionsTitle;

  /// No description provided for @libraryHadithCollectionsArabicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'الكتب التسعة'**
  String get libraryHadithCollectionsArabicSubtitle;

  /// No description provided for @libraryDownloadedStatus.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get libraryDownloadedStatus;

  /// No description provided for @libraryDownloadWithSize.
  ///
  /// In en, this message translates to:
  /// **'Download • {size}'**
  String libraryDownloadWithSize(String size);

  /// No description provided for @librarySearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get librarySearchResultsTitle;

  /// No description provided for @librarySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching Hadith, Adhkar, or Names found.'**
  String get librarySearchEmpty;

  /// No description provided for @librarySearchHadithSection.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get librarySearchHadithSection;

  /// No description provided for @librarySearchAdhkarSection.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get librarySearchAdhkarSection;

  /// No description provided for @librarySearchNamesSection.
  ///
  /// In en, this message translates to:
  /// **'99 Names of Allah'**
  String get librarySearchNamesSection;

  /// No description provided for @libraryOpenPackManager.
  ///
  /// In en, this message translates to:
  /// **'Pack Manager'**
  String get libraryOpenPackManager;

  /// No description provided for @libraryAdhkarCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} sets'**
  String libraryAdhkarCountBadge(int count);

  /// No description provided for @libraryNamesCountBadge.
  ///
  /// In en, this message translates to:
  /// **'99'**
  String get libraryNamesCountBadge;

  /// No description provided for @libraryHistoryErasBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} eras'**
  String libraryHistoryErasBadge(int count);

  /// No description provided for @libraryBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get libraryBookmarksTitle;

  /// No description provided for @hadithChaptersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String hadithChaptersCount(int count);

  /// No description provided for @hadithItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} hadiths'**
  String hadithItemsCount(int count);

  /// No description provided for @hadithSearchChaptersHint.
  ///
  /// In en, this message translates to:
  /// **'Search chapters...'**
  String get hadithSearchChaptersHint;

  /// No description provided for @hadithPackNotInstalledTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection not downloaded'**
  String get hadithPackNotInstalledTitle;

  /// No description provided for @hadithPackNotInstalledBody.
  ///
  /// In en, this message translates to:
  /// **'Download this book from Offline Data Packs to read and search all chapters offline with zero network usage.'**
  String get hadithPackNotInstalledBody;

  /// No description provided for @hadithDownloadPackAction.
  ///
  /// In en, this message translates to:
  /// **'Download from Pack Manager'**
  String get hadithDownloadPackAction;

  /// No description provided for @hadithLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'AR'**
  String get hadithLanguageArabic;

  /// No description provided for @hadithLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get hadithLanguageEnglish;

  /// No description provided for @hadithLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'FR'**
  String get hadithLanguageFrench;

  /// No description provided for @hadithVerifiedFrenchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Arabic / English text — verified French translation not available'**
  String get hadithVerifiedFrenchUnavailable;

  /// No description provided for @hadithNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'#{number}'**
  String hadithNumberLabel(String number);

  /// No description provided for @hadithCopiedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Hadith copied with citation'**
  String get hadithCopiedSnackbar;

  /// No description provided for @hadithBookmarkedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Hadith bookmarked'**
  String get hadithBookmarkedSnackbar;

  /// No description provided for @hadithBookmarkRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Hadith bookmark removed'**
  String get hadithBookmarkRemovedSnackbar;

  /// No description provided for @hadithChapterLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String hadithChapterLabel(String number);

  /// No description provided for @hadithAllChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get hadithAllChapters;

  /// No description provided for @hadithNoHadithsFound.
  ///
  /// In en, this message translates to:
  /// **'No hadiths found in this chapter.'**
  String get hadithNoHadithsFound;

  /// No description provided for @hadithTranslationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get hadithTranslationLabel;

  /// No description provided for @adhkarProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total}'**
  String adhkarProgressLabel(int completed, int total);

  /// No description provided for @adhkarResetCategory.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get adhkarResetCategory;

  /// No description provided for @adhkarResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset counters for this category?'**
  String get adhkarResetConfirm;

  /// No description provided for @adhkarTapToCount.
  ///
  /// In en, this message translates to:
  /// **'Tap to count'**
  String get adhkarTapToCount;

  /// No description provided for @adhkarCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get adhkarCompletedBadge;

  /// No description provided for @adhkarRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get adhkarRemindersTitle;

  /// No description provided for @adhkarMorningReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Morning Adhkar'**
  String get adhkarMorningReminderLabel;

  /// No description provided for @adhkarEveningReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Evening Adhkar'**
  String get adhkarEveningReminderLabel;

  /// No description provided for @adhkarReminderUpdatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Reminder updated'**
  String get adhkarReminderUpdatedSnackbar;

  /// No description provided for @adhkarSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get adhkarSourceLabel;

  /// No description provided for @adhkarTransliterationLabel.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get adhkarTransliterationLabel;

  /// No description provided for @adhkarCategoryComplete.
  ///
  /// In en, this message translates to:
  /// **'All adhkar completed today'**
  String get adhkarCategoryComplete;

  /// No description provided for @namesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, number, or meaning...'**
  String get namesSearchHint;

  /// No description provided for @namesBrowseMode.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get namesBrowseMode;

  /// No description provided for @namesFlashcardMode.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get namesFlashcardMode;

  /// No description provided for @namesTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap card to reveal'**
  String get namesTapToReveal;

  /// No description provided for @namesPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get namesPrevious;

  /// No description provided for @namesNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get namesNext;

  /// No description provided for @namesShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get namesShuffle;

  /// No description provided for @namesReflectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get namesReflectionLabel;

  /// No description provided for @namesProgressCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String namesProgressCounter(int current, int total);

  /// No description provided for @historyTimelineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Eight foundational eras from Seerah to Maghreb scholarship'**
  String get historyTimelineSubtitle;

  /// No description provided for @historyKeyMilestones.
  ///
  /// In en, this message translates to:
  /// **'Key Milestones'**
  String get historyKeyMilestones;

  /// No description provided for @historyExpandEra.
  ///
  /// In en, this message translates to:
  /// **'Show milestones'**
  String get historyExpandEra;

  /// No description provided for @historyCollapseEra.
  ///
  /// In en, this message translates to:
  /// **'Hide milestones'**
  String get historyCollapseEra;

  /// No description provided for @routinesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My Istiqama'**
  String get routinesScreenTitle;

  /// No description provided for @routinesRhythmBadge.
  ///
  /// In en, this message translates to:
  /// **'{days}-day rhythm'**
  String routinesRhythmBadge(int days);

  /// No description provided for @routinesAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Routine'**
  String get routinesAddButton;

  /// No description provided for @routinesManageArchived.
  ///
  /// In en, this message translates to:
  /// **'Hidden / Optional'**
  String get routinesManageArchived;

  /// No description provided for @routinesShowHidden.
  ///
  /// In en, this message translates to:
  /// **'Show hidden'**
  String get routinesShowHidden;

  /// No description provided for @routinesHideHidden.
  ///
  /// In en, this message translates to:
  /// **'Hide hidden'**
  String get routinesHideHidden;

  /// No description provided for @routinesBackfillBanner.
  ///
  /// In en, this message translates to:
  /// **'Logging for {date}'**
  String routinesBackfillBanner(String date);

  /// No description provided for @routinesBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get routinesBackToToday;

  /// No description provided for @routinesEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No active routines in this group yet.'**
  String get routinesEmptyCategory;

  /// No description provided for @routineCatPrayer.
  ///
  /// In en, this message translates to:
  /// **'Voluntary Prayers'**
  String get routineCatPrayer;

  /// No description provided for @routineCatFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get routineCatFasting;

  /// No description provided for @routineCatDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr & Quran'**
  String get routineCatDhikr;

  /// No description provided for @routineCatCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity & Character'**
  String get routineCatCharity;

  /// No description provided for @routineCatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Personal Habits'**
  String get routineCatCustom;

  /// No description provided for @routineMonThuFast.
  ///
  /// In en, this message translates to:
  /// **'Mon / Thu Sunnah Fast'**
  String get routineMonThuFast;

  /// No description provided for @routineRawatib.
  ///
  /// In en, this message translates to:
  /// **'Rawatib (12 rak\'at)'**
  String get routineRawatib;

  /// No description provided for @routineWitr.
  ///
  /// In en, this message translates to:
  /// **'Witr Prayer'**
  String get routineWitr;

  /// No description provided for @routineQiyam.
  ///
  /// In en, this message translates to:
  /// **'Qiyam al-Layl'**
  String get routineQiyam;

  /// No description provided for @routineDailySadaqah.
  ///
  /// In en, this message translates to:
  /// **'Daily Sadaqah'**
  String get routineDailySadaqah;

  /// No description provided for @routineSilatRahim.
  ///
  /// In en, this message translates to:
  /// **'Call / Visit Parents'**
  String get routineSilatRahim;

  /// No description provided for @routineHintDuha.
  ///
  /// In en, this message translates to:
  /// **'2–4 rak\'at'**
  String get routineHintDuha;

  /// No description provided for @routineHintRawatib.
  ///
  /// In en, this message translates to:
  /// **'{done}/{target} rak\'at'**
  String routineHintRawatib(int done, int target);

  /// No description provided for @routineHintWitr.
  ///
  /// In en, this message translates to:
  /// **'Before Fajr'**
  String get routineHintWitr;

  /// No description provided for @routineHintQiyam.
  ///
  /// In en, this message translates to:
  /// **'Last third'**
  String get routineHintQiyam;

  /// No description provided for @routineHintMonThu.
  ///
  /// In en, this message translates to:
  /// **'Mon & Thu'**
  String get routineHintMonThu;

  /// No description provided for @routineHintWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'13–15 Hijri'**
  String get routineHintWhiteDays;

  /// No description provided for @routineHintQuranWird.
  ///
  /// In en, this message translates to:
  /// **'{done}/{target} pages'**
  String routineHintQuranWird(int done, int target);

  /// No description provided for @routineHintPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get routineHintPrivate;

  /// No description provided for @routineHintDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get routineHintDaily;

  /// No description provided for @routineHintWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get routineHintWeekly;

  /// No description provided for @fastingBannerWhiteDaysToday.
  ///
  /// In en, this message translates to:
  /// **'White Days Fasting • 13–15 Hijri'**
  String get fastingBannerWhiteDaysToday;

  /// No description provided for @fastingBannerWhiteDaysInDays.
  ///
  /// In en, this message translates to:
  /// **'White Days 13–15 begin in {days} day(s)'**
  String fastingBannerWhiteDaysInDays(int days);

  /// No description provided for @fastingBannerTomorrowMonday.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is Monday — Sunnah Fast'**
  String get fastingBannerTomorrowMonday;

  /// No description provided for @fastingBannerTomorrowThursday.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is Thursday — Sunnah Fast'**
  String get fastingBannerTomorrowThursday;

  /// No description provided for @fastingBannerTodayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday Sunnah Fast today'**
  String get fastingBannerTodayMonday;

  /// No description provided for @fastingBannerTodayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday Sunnah Fast today'**
  String get fastingBannerTodayThursday;

  /// No description provided for @fastingBannerNextSunnah.
  ///
  /// In en, this message translates to:
  /// **'Next Sunnah Fast in {days} days'**
  String fastingBannerNextSunnah(int days);

  /// No description provided for @fastingSuhoorReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Eve reminder (21:00)'**
  String get fastingSuhoorReminderLabel;

  /// No description provided for @fastingReminderEnabledToast.
  ///
  /// In en, this message translates to:
  /// **'Evening-before fasting reminders scheduled'**
  String get fastingReminderEnabledToast;

  /// No description provided for @fastingReminderDisabledToast.
  ///
  /// In en, this message translates to:
  /// **'Fasting reminders turned off'**
  String get fastingReminderDisabledToast;

  /// No description provided for @routineEditorAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Routine'**
  String get routineEditorAddTitle;

  /// No description provided for @routineEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Routine'**
  String get routineEditorEditTitle;

  /// No description provided for @routineEditorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get routineEditorNameLabel;

  /// No description provided for @routineEditorNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Istighfar 100x, Surah Al-Mulk...'**
  String get routineEditorNameHint;

  /// No description provided for @routineEditorCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get routineEditorCategoryLabel;

  /// No description provided for @routineEditorScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get routineEditorScheduleLabel;

  /// No description provided for @routineScheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get routineScheduleDaily;

  /// No description provided for @routineScheduleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get routineScheduleWeekly;

  /// No description provided for @routineScheduleMonThu.
  ///
  /// In en, this message translates to:
  /// **'Mon / Thu'**
  String get routineScheduleMonThu;

  /// No description provided for @routineScheduleWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'White Days (13–15)'**
  String get routineScheduleWhiteDays;

  /// No description provided for @routineEditorTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily target count'**
  String get routineEditorTargetLabel;

  /// No description provided for @routineEditorReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Local reminder'**
  String get routineEditorReminderLabel;

  /// No description provided for @routineEditorReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get routineEditorReminderOff;

  /// No description provided for @routineEditorDisableRoutine.
  ///
  /// In en, this message translates to:
  /// **'Hide routine'**
  String get routineEditorDisableRoutine;

  /// No description provided for @routineEditorEnableRoutine.
  ///
  /// In en, this message translates to:
  /// **'Enable routine'**
  String get routineEditorEnableRoutine;

  /// No description provided for @routineEditorDeleteRoutine.
  ///
  /// In en, this message translates to:
  /// **'Delete routine'**
  String get routineEditorDeleteRoutine;

  /// No description provided for @routineEditorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a habit name'**
  String get routineEditorNameRequired;

  /// No description provided for @routineConsistencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Consistency'**
  String get routineConsistencyTitle;

  /// No description provided for @routineLast28Days.
  ///
  /// In en, this message translates to:
  /// **'Last 28 days'**
  String get routineLast28Days;

  /// No description provided for @routineActiveDaysSummary.
  ///
  /// In en, this message translates to:
  /// **'{active} active days in the last 28'**
  String routineActiveDaysSummary(int active);

  /// No description provided for @routineHeatmapQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get routineHeatmapQuiet;

  /// No description provided for @routineHeatmapSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get routineHeatmapSteady;

  /// No description provided for @toolsChangeLocation.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get toolsChangeLocation;

  /// No description provided for @qiblaSensorCalibrated.
  ///
  /// In en, this message translates to:
  /// **'Magnetic Sensor Calibrated'**
  String get qiblaSensorCalibrated;

  /// No description provided for @qiblaSensorNeedsCalibration.
  ///
  /// In en, this message translates to:
  /// **'Calibration Recommended'**
  String get qiblaSensorNeedsCalibration;

  /// No description provided for @qiblaSensorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Compass Sensor Unavailable'**
  String get qiblaSensorUnavailable;

  /// No description provided for @qiblaCalibrationTip.
  ///
  /// In en, this message translates to:
  /// **'Move your phone gently in a figure-8 motion away from metal or magnets to improve accuracy.'**
  String get qiblaCalibrationTip;

  /// No description provided for @qiblaUnavailableTip.
  ///
  /// In en, this message translates to:
  /// **'Showing true-North Qibla bearing from your saved location. Align the top of your phone with North.'**
  String get qiblaUnavailableTip;

  /// No description provided for @qiblaDistanceToMakkah.
  ///
  /// In en, this message translates to:
  /// **'{distance} km to Makkah • Kaaba Bearing'**
  String qiblaDistanceToMakkah(String distance);

  /// No description provided for @qiblaAlignedBadge.
  ///
  /// In en, this message translates to:
  /// **'Aligned with Qibla'**
  String get qiblaAlignedBadge;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {deg}°'**
  String qiblaTurnRight(int deg);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {deg}°'**
  String qiblaTurnLeft(int deg);

  /// No description provided for @mapFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mapFilterAll;

  /// No description provided for @mapFilterMosques.
  ///
  /// In en, this message translates to:
  /// **'Mosques'**
  String get mapFilterMosques;

  /// No description provided for @mapFilterHalalFood.
  ///
  /// In en, this message translates to:
  /// **'Halal Food'**
  String get mapFilterHalalFood;

  /// No description provided for @mapFilterHalalShops.
  ///
  /// In en, this message translates to:
  /// **'Halal Shops'**
  String get mapFilterHalalShops;

  /// No description provided for @mapOfflineCachedArea.
  ///
  /// In en, this message translates to:
  /// **'Offline Cached Area'**
  String get mapOfflineCachedArea;

  /// No description provided for @mapRefreshArea.
  ///
  /// In en, this message translates to:
  /// **'Refresh Area'**
  String get mapRefreshArea;

  /// No description provided for @mapRefreshingArea.
  ///
  /// In en, this message translates to:
  /// **'Searching nearby...'**
  String get mapRefreshingArea;

  /// No description provided for @mapRadiusKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String mapRadiusKm(int km);

  /// No description provided for @mapPlacesFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count} places cached'**
  String mapPlacesFoundCount(int count);

  /// No description provided for @mapEmptyAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Refresh Area to fetch nearby mosques and halal places from OpenStreetMap.'**
  String get mapEmptyAreaHint;

  /// No description provided for @mapOfflineFallbackNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing locally cached places.'**
  String get mapOfflineFallbackNotice;

  /// No description provided for @mapOverpassErrorNotice.
  ///
  /// In en, this message translates to:
  /// **'Could not reach OpenStreetMap Overpass right now. Showing cached places.'**
  String get mapOverpassErrorNotice;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap'**
  String get mapAttribution;

  /// No description provided for @mapOpenInExternalMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps / Navigation'**
  String get mapOpenInExternalMaps;

  /// No description provided for @mapAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get mapAddressLabel;

  /// No description provided for @mapOpeningHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get mapOpeningHoursLabel;

  /// No description provided for @mapDistanceAwayMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m away'**
  String mapDistanceAwayMeters(int meters);

  /// No description provided for @mapDistanceAwayKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String mapDistanceAwayKm(String km);

  /// No description provided for @mapPlaceTypeMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get mapPlaceTypeMosque;

  /// No description provided for @mapPlaceTypeHalalFood.
  ///
  /// In en, this message translates to:
  /// **'Halal Food'**
  String get mapPlaceTypeHalalFood;

  /// No description provided for @mapPlaceTypeHalalShop.
  ///
  /// In en, this message translates to:
  /// **'Halal Shop'**
  String get mapPlaceTypeHalalShop;

  /// No description provided for @mapFullScreenButton.
  ///
  /// In en, this message translates to:
  /// **'Full map'**
  String get mapFullScreenButton;

  /// No description provided for @mapRecenterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Center on my location'**
  String get mapRecenterTooltip;

  /// No description provided for @backupDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Drive AppData Sync'**
  String get backupDriveTitle;

  /// No description provided for @backupDriveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden private app folder. Istiqamati can only access its own backup file — never your personal Drive files.'**
  String get backupDriveSubtitle;

  /// No description provided for @backupDriveScopeNote.
  ///
  /// In en, this message translates to:
  /// **'Scope: drive.appdata only'**
  String get backupDriveScopeNote;

  /// No description provided for @backupDriveConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected as {email}'**
  String backupDriveConnectedAs(String email);

  /// No description provided for @backupDriveNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get backupDriveNotConnected;

  /// No description provided for @backupDriveLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last cloud backup: {date}'**
  String backupDriveLastSynced(String date);

  /// No description provided for @backupDriveNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'No cloud backup yet'**
  String get backupDriveNeverSynced;

  /// No description provided for @backupDriveConnectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Account'**
  String get backupDriveConnectButton;

  /// No description provided for @backupDriveBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Backup Now'**
  String get backupDriveBackupNow;

  /// No description provided for @backupDriveRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from Drive'**
  String get backupDriveRestore;

  /// No description provided for @backupDriveDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Sign Out & Disconnect'**
  String get backupDriveDisconnect;

  /// No description provided for @backupDriveUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Google Play Services unavailable'**
  String get backupDriveUnavailableTitle;

  /// No description provided for @backupDriveUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Google Drive sync is unavailable on this device. Use Local File Backup below — it works 100% offline.'**
  String get backupDriveUnavailableBody;

  /// No description provided for @backupDriveNoSnapshot.
  ///
  /// In en, this message translates to:
  /// **'No backup file found in your private Drive AppData folder.'**
  String get backupDriveNoSnapshot;

  /// No description provided for @backupDriveUploadedToast.
  ///
  /// In en, this message translates to:
  /// **'Backed up to private Google Drive AppData'**
  String get backupDriveUploadedToast;

  /// No description provided for @backupDriveDisconnectedToast.
  ///
  /// In en, this message translates to:
  /// **'Disconnected Google account'**
  String get backupDriveDisconnectedToast;

  /// No description provided for @backupDriveErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Google Drive sync could not complete. Your local data is safe.'**
  String get backupDriveErrorToast;

  /// No description provided for @backupLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Local File Backup'**
  String get backupLocalTitle;

  /// No description provided for @backupLocalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export or import your settings, routines, logs, and bookmarks as a portable JSON file. Downloaded Quran/Hadith packs are referenced by ID only.'**
  String get backupLocalSubtitle;

  /// No description provided for @backupExportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get backupExportJson;

  /// No description provided for @backupShareJson.
  ///
  /// In en, this message translates to:
  /// **'Share File'**
  String get backupShareJson;

  /// No description provided for @backupImportJson.
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get backupImportJson;

  /// No description provided for @backupExportSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get backupExportSuccessToast;

  /// No description provided for @backupRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get backupRestoreDialogTitle;

  /// No description provided for @backupRestoreDialogSummary.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date} • {routines} routines, {logs} logs, {bookmarks} bookmarks.'**
  String backupRestoreDialogSummary(
    String date,
    int routines,
    int logs,
    int bookmarks,
  );

  /// No description provided for @backupRestoreMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get backupRestoreMerge;

  /// No description provided for @backupRestoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace All'**
  String get backupRestoreReplace;

  /// No description provided for @backupRestoreSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully'**
  String get backupRestoreSuccessToast;

  /// No description provided for @backupInvalidFileError.
  ///
  /// In en, this message translates to:
  /// **'Selected file is not a valid Istiqamati backup.'**
  String get backupInvalidFileError;

  /// No description provided for @backupMissingPacksBanner.
  ///
  /// In en, this message translates to:
  /// **'{count} offline pack(s) from this backup are not downloaded yet.'**
  String backupMissingPacksBanner(int count);

  /// No description provided for @backupRedownloadPacksAction.
  ///
  /// In en, this message translates to:
  /// **'Re-download'**
  String get backupRedownloadPacksAction;

  /// No description provided for @settingsStorageTotal.
  ///
  /// In en, this message translates to:
  /// **'{size} total'**
  String settingsStorageTotal(String size);

  /// No description provided for @settingsStorageQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran {size}'**
  String settingsStorageQuran(String size);

  /// No description provided for @settingsStorageHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith {size}'**
  String settingsStorageHadith(String size);

  /// No description provided for @settingsVersionLicense.
  ///
  /// In en, this message translates to:
  /// **'Istiqamati v{version} • {license}'**
  String settingsVersionLicense(String version, String license);

  /// No description provided for @supportPhilosophyTitle.
  ///
  /// In en, this message translates to:
  /// **'Free, Open-Source & Private Forever'**
  String get supportPhilosophyTitle;

  /// No description provided for @supportPhilosophyBody.
  ///
  /// In en, this message translates to:
  /// **'Istiqamati is built as a quiet, dignified Islamic companion with zero ads, zero trackers, zero analytics, and zero backend servers. All worship data stays strictly on your device.'**
  String get supportPhilosophyBody;

  /// No description provided for @supportLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Project & Transparency'**
  String get supportLinksTitle;

  /// No description provided for @supportGithubLabel.
  ///
  /// In en, this message translates to:
  /// **'Source Code on GitHub'**
  String get supportGithubLabel;

  /// No description provided for @supportWebsiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Project Website'**
  String get supportWebsiteLabel;

  /// No description provided for @supportLicensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Open-Source Licenses'**
  String get supportLicensesLabel;

  /// No description provided for @supportVoluntaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Voluntary Support (Sadaqah Jariyah)'**
  String get supportVoluntaryTitle;

  /// No description provided for @supportVoluntaryBody.
  ///
  /// In en, this message translates to:
  /// **'If Istiqamati benefits your daily worship, voluntary contributions help cover build tooling and offline pack hosting. Every feature remains 100% free for everyone.'**
  String get supportVoluntaryBody;

  /// No description provided for @supportStoreSafeNote.
  ///
  /// In en, this message translates to:
  /// **'Thank you for using Istiqamati. You can support this open-source project by making du\'a, sharing the app with family, or contributing code and verified translations on GitHub.'**
  String get supportStoreSafeNote;

  /// No description provided for @supportAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied to clipboard'**
  String get supportAddressCopied;

  /// No description provided for @supportExternalLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Support Page'**
  String get supportExternalLinkButton;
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
