import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_en.dart';
import 'app_l10n_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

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
    Locale('he'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ZT Privacy'**
  String get appTitle;

  /// No description provided for @phoneTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone test'**
  String get phoneTestTitle;

  /// No description provided for @buildLabel.
  ///
  /// In en, this message translates to:
  /// **'Build {build}'**
  String buildLabel(String build);

  /// No description provided for @intro.
  ///
  /// In en, this message translates to:
  /// **'This test checks what this phone lets ZT Privacy read. What it reads stays on the phone unless you share it yourself. Run the steps, then send the summary.'**
  String get intro;

  /// No description provided for @stepReadTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Read the phone'**
  String get stepReadTitle;

  /// No description provided for @stepReadBody.
  ///
  /// In en, this message translates to:
  /// **'Lists the installed apps with their permissions, who holds special access, and the settings a privacy check looks at.'**
  String get stepReadBody;

  /// No description provided for @readButton.
  ///
  /// In en, this message translates to:
  /// **'Read the phone'**
  String get readButton;

  /// No description provided for @readAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgainButton;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get reading;

  /// No description provided for @appsLine.
  ///
  /// In en, this message translates to:
  /// **'{total} apps, {user} of them yours'**
  String appsLine(int total, int user);

  /// No description provided for @settingsLine.
  ///
  /// In en, this message translates to:
  /// **'Settings read: {ok} of {total}'**
  String settingsLine(int ok, int total);

  /// No description provided for @accessListsLine.
  ///
  /// In en, this message translates to:
  /// **'Special access lists read: {ok} of {total}'**
  String accessListsLine(int ok, int total);

  /// No description provided for @networkOffLine.
  ///
  /// In en, this message translates to:
  /// **'Apps with the network switched off: {count}'**
  String networkOffLine(int count);

  /// No description provided for @stepFailed.
  ///
  /// In en, this message translates to:
  /// **'This step failed: {error}'**
  String stepFailed(String error);

  /// No description provided for @stepUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Usage access (optional)'**
  String get stepUsageTitle;

  /// No description provided for @stepUsageBody.
  ///
  /// In en, this message translates to:
  /// **'Shows when each app was last used and how much data it moved. Switch on ZT Privacy in the list, then come back.'**
  String get stepUsageBody;

  /// No description provided for @usageOn.
  ///
  /// In en, this message translates to:
  /// **'Usage access is on. Apps with a last-used time: {count}'**
  String usageOn(int count);

  /// No description provided for @usageOff.
  ///
  /// In en, this message translates to:
  /// **'Usage access is off.'**
  String get usageOff;

  /// No description provided for @openUsageAccess.
  ///
  /// In en, this message translates to:
  /// **'Open Usage access'**
  String get openUsageAccess;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @stepDeepTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Deep mode (optional, needs a computer)'**
  String get stepDeepTitle;

  /// No description provided for @stepDeepBody.
  ///
  /// In en, this message translates to:
  /// **'Android hides which app used the camera, microphone or location. A computer can unlock it once. Connect the phone with USB debugging on, run this command, then switch USB debugging off again.'**
  String get stepDeepBody;

  /// No description provided for @copyCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy the command'**
  String get copyCommand;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @deepNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Not unlocked yet.'**
  String get deepNotGranted;

  /// No description provided for @deepGrantedWorks.
  ///
  /// In en, this message translates to:
  /// **'Unlocked, and the history can be read: {count} rows.'**
  String deepGrantedWorks(int count);

  /// No description provided for @deepGrantedBlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked, but Android still refused the history. The summary has the details.'**
  String get deepGrantedBlocked;

  /// No description provided for @stepScanTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Tracker scan'**
  String get stepScanTitle;

  /// No description provided for @stepScanBody.
  ///
  /// In en, this message translates to:
  /// **'Reads the class names inside each of your apps and looks for well-known tracking and advertising kits. This measures how long a full scan takes.'**
  String get stepScanBody;

  /// No description provided for @scanNeedsApps.
  ///
  /// In en, this message translates to:
  /// **'Read the phone first.'**
  String get scanNeedsApps;

  /// No description provided for @startScan.
  ///
  /// In en, this message translates to:
  /// **'Start the scan'**
  String get startScan;

  /// No description provided for @stopScan.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopScan;

  /// No description provided for @scanProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} apps, {seconds} s'**
  String scanProgress(int done, int total, String seconds);

  /// No description provided for @scanDone.
  ///
  /// In en, this message translates to:
  /// **'Done: {done} apps in {seconds} s. {withKits} contain at least one kit.'**
  String scanDone(int done, String seconds, int withKits);

  /// No description provided for @scanErrors.
  ///
  /// In en, this message translates to:
  /// **'Apps that could not be read: {count}'**
  String scanErrors(int count);

  /// No description provided for @stepScreensTitle.
  ///
  /// In en, this message translates to:
  /// **'5. Android\'s own screens'**
  String get stepScreensTitle;

  /// No description provided for @stepScreensBody.
  ///
  /// In en, this message translates to:
  /// **'Checks which system screens ZT Privacy may open for you. Tap each one, then come back.'**
  String get stepScreensBody;

  /// No description provided for @screenPrivacyDashboard.
  ///
  /// In en, this message translates to:
  /// **'Privacy dashboard'**
  String get screenPrivacyDashboard;

  /// No description provided for @screenPermissionManager.
  ///
  /// In en, this message translates to:
  /// **'Permission manager'**
  String get screenPermissionManager;

  /// No description provided for @screenPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy settings'**
  String get screenPrivacy;

  /// No description provided for @screenAppDetails.
  ///
  /// In en, this message translates to:
  /// **'This app\'s settings'**
  String get screenAppDetails;

  /// No description provided for @screenOpened.
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get screenOpened;

  /// No description provided for @screenRefused.
  ///
  /// In en, this message translates to:
  /// **'refused'**
  String get screenRefused;

  /// No description provided for @stepSendTitle.
  ///
  /// In en, this message translates to:
  /// **'6. Send the results'**
  String get stepSendTitle;

  /// No description provided for @stepSendBody.
  ///
  /// In en, this message translates to:
  /// **'The summary holds counts only and names no app. The full report adds a line for each of your apps, so share it only if you are comfortable with that.'**
  String get stepSendBody;

  /// No description provided for @shareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share the summary'**
  String get shareSummary;

  /// No description provided for @copySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy the summary'**
  String get copySummary;

  /// No description provided for @saveFull.
  ///
  /// In en, this message translates to:
  /// **'Save the full report to Downloads'**
  String get saveFull;

  /// No description provided for @savedFull.
  ///
  /// In en, this message translates to:
  /// **'Saved to Downloads as {name}'**
  String savedFull(String name);

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work: {error}'**
  String actionFailed(String error);

  /// No description provided for @stepsMissing.
  ///
  /// In en, this message translates to:
  /// **'Not run yet: step {steps}. The summary is more useful with them.'**
  String stepsMissing(String steps);

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to send yet. Run step 1 first.'**
  String get nothingYet;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Read the phone again'**
  String get refreshTooltip;

  /// No description provided for @scoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy score'**
  String get scoreTitle;

  /// No description provided for @scoreOutOf.
  ///
  /// In en, this message translates to:
  /// **'of 100'**
  String get scoreOutOf;

  /// No description provided for @scoreAllGood.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix. Well kept.'**
  String get scoreAllGood;

  /// No description provided for @scoreToFix.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to look at} other{{count} things to look at}}'**
  String scoreToFix(int count);

  /// No description provided for @scoreExplain.
  ///
  /// In en, this message translates to:
  /// **'How the score is counted'**
  String get scoreExplain;

  /// No description provided for @phoneOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'What ZT Privacy reads about this phone stays on this phone.'**
  String get phoneOnlyNote;

  /// No description provided for @fixNext.
  ///
  /// In en, this message translates to:
  /// **'Fix next'**
  String get fixNext;

  /// No description provided for @allFindings.
  ///
  /// In en, this message translates to:
  /// **'Everything to look at'**
  String get allFindings;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String seeAll(int count);

  /// No description provided for @appsTile.
  ///
  /// In en, this message translates to:
  /// **'Apps and permissions'**
  String get appsTile;

  /// No description provided for @appsTileSub.
  ///
  /// In en, this message translates to:
  /// **'{apps} apps, {findings} to look at'**
  String appsTileSub(int apps, int findings);

  /// No description provided for @checklistTile.
  ///
  /// In en, this message translates to:
  /// **'Device checklist'**
  String get checklistTile;

  /// No description provided for @checklistTileSub.
  ///
  /// In en, this message translates to:
  /// **'{attention} to fix, {manual} to check yourself'**
  String checklistTileSub(int attention, int manual);

  /// No description provided for @usageCardTitle.
  ///
  /// In en, this message translates to:
  /// **'See which apps you no longer use'**
  String get usageCardTitle;

  /// No description provided for @usageCardBody.
  ///
  /// In en, this message translates to:
  /// **'Switch on Usage access for ZT Privacy, and it can point out apps you have not opened for 90 days that still hold permissions or still send and receive data. This stays on the phone.'**
  String get usageCardBody;

  /// No description provided for @usageCardButton.
  ///
  /// In en, this message translates to:
  /// **'Open Usage access'**
  String get usageCardButton;

  /// No description provided for @readFailed.
  ///
  /// In en, this message translates to:
  /// **'The phone could not be read: {error}'**
  String readFailed(String error);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @partsFailed.
  ///
  /// In en, this message translates to:
  /// **'Some parts could not be read, so they are left out: {parts}'**
  String partsFailed(String parts);

  /// No description provided for @openSetting.
  ///
  /// In en, this message translates to:
  /// **'Open the setting'**
  String get openSetting;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open the app\'s settings'**
  String get openAppSettings;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'That screen did not open: {error}'**
  String openFailed(String error);

  /// No description provided for @acceptButton.
  ///
  /// In en, this message translates to:
  /// **'I\'m fine with this'**
  String get acceptButton;

  /// No description provided for @unacceptButton.
  ///
  /// In en, this message translates to:
  /// **'Count it again'**
  String get unacceptButton;

  /// No description provided for @findingCosts.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{Takes 1 point off the score} other{Takes {points} points off the score}}'**
  String findingCosts(int points);

  /// No description provided for @findingAccepted.
  ///
  /// In en, this message translates to:
  /// **'You are fine with this, so it does not count.'**
  String get findingAccepted;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'That could not be saved: {error}'**
  String saveFailed(String error);

  /// No description provided for @scoreIntro.
  ///
  /// In en, this message translates to:
  /// **'The score starts at 100. Each thing found takes points off, up to a limit for each kind. Things you are fine with cost nothing.'**
  String get scoreIntro;

  /// No description provided for @scoreLine.
  ///
  /// In en, this message translates to:
  /// **'{open} found, {points} off'**
  String scoreLine(int open, int points);

  /// No description provided for @scoreLineAccepted.
  ///
  /// In en, this message translates to:
  /// **'{count} you are fine with'**
  String scoreLineAccepted(int count);

  /// No description provided for @scoreNoLines.
  ///
  /// In en, this message translates to:
  /// **'Nothing was found, so nothing is taken off.'**
  String get scoreNoLines;

  /// No description provided for @tabByPermission.
  ///
  /// In en, this message translates to:
  /// **'By permission'**
  String get tabByPermission;

  /// No description provided for @tabByApp.
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get tabByApp;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @showSystem.
  ///
  /// In en, this message translates to:
  /// **'Show system apps'**
  String get showSystem;

  /// No description provided for @sectionPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get sectionPermissions;

  /// No description provided for @sectionSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special access'**
  String get sectionSpecial;

  /// No description provided for @heldBy.
  ///
  /// In en, this message translates to:
  /// **'Held by {holding}, asked for by {asking}'**
  String heldBy(int holding, int asking);

  /// No description provided for @heldByOnly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No app} =1{1 app} other{{count} apps}}'**
  String heldByOnly(int count);

  /// No description provided for @noAppHolds.
  ///
  /// In en, this message translates to:
  /// **'No app of yours holds this.'**
  String get noAppHolds;

  /// No description provided for @noAppsMatch.
  ///
  /// In en, this message translates to:
  /// **'No app matches.'**
  String get noAppsMatch;

  /// No description provided for @appToLookAt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to look at} other{{count} to look at}}'**
  String appToLookAt(int count);

  /// No description provided for @appSystem.
  ///
  /// In en, this message translates to:
  /// **'Part of the system'**
  String get appSystem;

  /// No description provided for @appInstalledFrom.
  ///
  /// In en, this message translates to:
  /// **'Installed by {installer}'**
  String appInstalledFrom(String installer);

  /// No description provided for @appInstalledFromUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android does not say who installed it'**
  String get appInstalledFromUnknown;

  /// No description provided for @appBuiltFor.
  ///
  /// In en, this message translates to:
  /// **'Built for Android {version}'**
  String appBuiltFor(String version);

  /// No description provided for @appInstalledOn.
  ///
  /// In en, this message translates to:
  /// **'Installed {date}'**
  String appInstalledOn(String date);

  /// No description provided for @appUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String appUpdatedOn(String date);

  /// No description provided for @appLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String appLastUsed(String date);

  /// No description provided for @appNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used in the last 90 days'**
  String get appNotUsed;

  /// No description provided for @appHoldsTitle.
  ///
  /// In en, this message translates to:
  /// **'What it holds'**
  String get appHoldsTitle;

  /// No description provided for @appHoldsNothing.
  ///
  /// In en, this message translates to:
  /// **'None of the permissions ZT Privacy watches.'**
  String get appHoldsNothing;

  /// No description provided for @appFindingsTitle.
  ///
  /// In en, this message translates to:
  /// **'To look at'**
  String get appFindingsTitle;

  /// No description provided for @appNoFindings.
  ///
  /// In en, this message translates to:
  /// **'Nothing to point out.'**
  String get appNoFindings;

  /// No description provided for @checksRead.
  ///
  /// In en, this message translates to:
  /// **'Read from the phone'**
  String get checksRead;

  /// No description provided for @checksManual.
  ///
  /// In en, this message translates to:
  /// **'To check yourself'**
  String get checksManual;

  /// No description provided for @checksManualHint.
  ///
  /// In en, this message translates to:
  /// **'Android does not let an app read these. Open the setting, look, and tick it off.'**
  String get checksManualHint;

  /// No description provided for @checksGraphene.
  ///
  /// In en, this message translates to:
  /// **'GrapheneOS'**
  String get checksGraphene;

  /// No description provided for @stateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android does not say'**
  String get stateUnknown;

  /// No description provided for @valueOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get valueOn;

  /// No description provided for @valueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueOff;

  /// No description provided for @stateGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get stateGood;

  /// No description provided for @stateAttention.
  ///
  /// In en, this message translates to:
  /// **'Worth changing'**
  String get stateAttention;

  /// No description provided for @markChecked.
  ///
  /// In en, this message translates to:
  /// **'I checked this'**
  String get markChecked;

  /// No description provided for @settingsPhoneTest.
  ///
  /// In en, this message translates to:
  /// **'Phone test'**
  String get settingsPhoneTest;

  /// No description provided for @settingsPhoneTestHint.
  ///
  /// In en, this message translates to:
  /// **'What Android lets ZT Privacy read on this phone'**
  String get settingsPhoneTestHint;

  /// No description provided for @permLocationPrecise.
  ///
  /// In en, this message translates to:
  /// **'Location, precise'**
  String get permLocationPrecise;

  /// No description provided for @permLocationApprox.
  ///
  /// In en, this message translates to:
  /// **'Location, approximate'**
  String get permLocationApprox;

  /// No description provided for @permLocationAlways.
  ///
  /// In en, this message translates to:
  /// **'Location, all the time'**
  String get permLocationAlways;

  /// No description provided for @permCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permCamera;

  /// No description provided for @permMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permMicrophone;

  /// No description provided for @permContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get permContacts;

  /// No description provided for @permCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get permCalendar;

  /// No description provided for @permSms.
  ///
  /// In en, this message translates to:
  /// **'Text messages'**
  String get permSms;

  /// No description provided for @permCallLog.
  ///
  /// In en, this message translates to:
  /// **'Call log'**
  String get permCallLog;

  /// No description provided for @permPhoneState.
  ///
  /// In en, this message translates to:
  /// **'Phone number and call state'**
  String get permPhoneState;

  /// No description provided for @permPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos and videos'**
  String get permPhotos;

  /// No description provided for @permFilesOld.
  ///
  /// In en, this message translates to:
  /// **'Files (the old way)'**
  String get permFilesOld;

  /// No description provided for @permNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby devices'**
  String get permNearby;

  /// No description provided for @permBodySensors.
  ///
  /// In en, this message translates to:
  /// **'Body sensors'**
  String get permBodySensors;

  /// No description provided for @permActivity.
  ///
  /// In en, this message translates to:
  /// **'Physical activity'**
  String get permActivity;

  /// No description provided for @permNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permNotifications;

  /// No description provided for @ruleNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Screen lock'**
  String get ruleNoScreenLock;

  /// No description provided for @findingNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'The phone has no screen lock'**
  String get findingNoScreenLock;

  /// No description provided for @whyNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Anyone who picks up the phone can open everything on it. Set a PIN or a password.'**
  String get whyNoScreenLock;

  /// No description provided for @ruleOldSecurityPatch.
  ///
  /// In en, this message translates to:
  /// **'Security updates'**
  String get ruleOldSecurityPatch;

  /// No description provided for @findingOldSecurityPatch.
  ///
  /// In en, this message translates to:
  /// **'Last security update: {date}'**
  String findingOldSecurityPatch(String date);

  /// No description provided for @whyOldSecurityPatch.
  ///
  /// In en, this message translates to:
  /// **'Security updates close holes that are already known. More than 90 days without one is a long time. Check for a system update. If none is offered, the phone may no longer get them.'**
  String get whyOldSecurityPatch;

  /// No description provided for @ruleUsbDebugging.
  ///
  /// In en, this message translates to:
  /// **'USB debugging'**
  String get ruleUsbDebugging;

  /// No description provided for @findingUsbDebugging.
  ///
  /// In en, this message translates to:
  /// **'USB debugging is on'**
  String get findingUsbDebugging;

  /// No description provided for @whyUsbDebugging.
  ///
  /// In en, this message translates to:
  /// **'With USB debugging on, a computer the phone is plugged into can read and change almost everything, once you allow it. Switch it off when you are not using it.'**
  String get whyUsbDebugging;

  /// No description provided for @ruleWirelessDebugging.
  ///
  /// In en, this message translates to:
  /// **'Wireless debugging'**
  String get ruleWirelessDebugging;

  /// No description provided for @findingWirelessDebugging.
  ///
  /// In en, this message translates to:
  /// **'Wireless debugging is on'**
  String get findingWirelessDebugging;

  /// No description provided for @whyWirelessDebugging.
  ///
  /// In en, this message translates to:
  /// **'With wireless debugging on, a paired computer on the same Wi-Fi can read and change almost everything on the phone. Switch it off when you are not using it.'**
  String get whyWirelessDebugging;

  /// No description provided for @ruleDeveloperOptions.
  ///
  /// In en, this message translates to:
  /// **'Developer options'**
  String get ruleDeveloperOptions;

  /// No description provided for @findingDeveloperOptions.
  ///
  /// In en, this message translates to:
  /// **'Developer options are on'**
  String get findingDeveloperOptions;

  /// No description provided for @whyDeveloperOptions.
  ///
  /// In en, this message translates to:
  /// **'Developer options hold switches that weaken the phone\'s protections. If you are not using them, switch them off.'**
  String get whyDeveloperOptions;

  /// No description provided for @ruleLockScreenContent.
  ///
  /// In en, this message translates to:
  /// **'Messages on the lock screen'**
  String get ruleLockScreenContent;

  /// No description provided for @findingLockScreenContent.
  ///
  /// In en, this message translates to:
  /// **'Message text shows on the lock screen'**
  String get findingLockScreenContent;

  /// No description provided for @whyLockScreenContent.
  ///
  /// In en, this message translates to:
  /// **'Anyone who sees the locked phone can read your messages and sign-in codes as they arrive. Choose to hide sensitive content on the lock screen.'**
  String get whyLockScreenContent;

  /// No description provided for @ruleWifiScanning.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi scanning'**
  String get ruleWifiScanning;

  /// No description provided for @findingWifiScanning.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi scanning stays on when Wi-Fi is off'**
  String get findingWifiScanning;

  /// No description provided for @whyWifiScanning.
  ///
  /// In en, this message translates to:
  /// **'Apps and services can look for Wi-Fi networks even when Wi-Fi is switched off, which can be used to work out where you are.'**
  String get whyWifiScanning;

  /// No description provided for @ruleBluetoothScanning.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth scanning'**
  String get ruleBluetoothScanning;

  /// No description provided for @findingBluetoothScanning.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth scanning stays on when Bluetooth is off'**
  String get findingBluetoothScanning;

  /// No description provided for @whyBluetoothScanning.
  ///
  /// In en, this message translates to:
  /// **'Apps and services can look for Bluetooth devices even when Bluetooth is switched off, which can be used to work out where you are.'**
  String get whyBluetoothScanning;

  /// No description provided for @ruleAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility services'**
  String get ruleAccessibility;

  /// No description provided for @findingAccessibility.
  ///
  /// In en, this message translates to:
  /// **'{app} can read and control the screen'**
  String findingAccessibility(String app);

  /// No description provided for @whyAccessibility.
  ///
  /// In en, this message translates to:
  /// **'An accessibility service can read everything on the screen, including passwords and messages, and tap for you. Keep it only for apps you trust completely, such as a password manager or a screen reader you use.'**
  String get whyAccessibility;

  /// No description provided for @ruleDeviceAdmin.
  ///
  /// In en, this message translates to:
  /// **'Device admin apps'**
  String get ruleDeviceAdmin;

  /// No description provided for @findingDeviceAdmin.
  ///
  /// In en, this message translates to:
  /// **'{app} is a device admin'**
  String findingDeviceAdmin(String app);

  /// No description provided for @whyDeviceAdmin.
  ///
  /// In en, this message translates to:
  /// **'A device admin can change the screen lock rules, lock the phone or erase it, and is harder to uninstall. Keep it only for an app you chose for that job.'**
  String get whyDeviceAdmin;

  /// No description provided for @ruleNotificationAccess.
  ///
  /// In en, this message translates to:
  /// **'Notification access'**
  String get ruleNotificationAccess;

  /// No description provided for @findingNotificationAccess.
  ///
  /// In en, this message translates to:
  /// **'{app} can read all notifications'**
  String findingNotificationAccess(String app);

  /// No description provided for @whyNotificationAccess.
  ///
  /// In en, this message translates to:
  /// **'This app can read every notification, including messages and sign-in codes, and dismiss them. Keep it only for apps that need it, such as a watch or a car connection.'**
  String get whyNotificationAccess;

  /// No description provided for @ruleBackgroundLocation.
  ///
  /// In en, this message translates to:
  /// **'Location all the time'**
  String get ruleBackgroundLocation;

  /// No description provided for @findingBackgroundLocation.
  ///
  /// In en, this message translates to:
  /// **'{app} can see your location all the time'**
  String findingBackgroundLocation(String app);

  /// No description provided for @whyBackgroundLocation.
  ///
  /// In en, this message translates to:
  /// **'This app can see where you are even when you are not using it. Most apps work with \"Only while using the app\".'**
  String get whyBackgroundLocation;

  /// No description provided for @ruleSms.
  ///
  /// In en, this message translates to:
  /// **'Text messages'**
  String get ruleSms;

  /// No description provided for @findingSms.
  ///
  /// In en, this message translates to:
  /// **'{app} can read your text messages'**
  String findingSms(String app);

  /// No description provided for @whySms.
  ///
  /// In en, this message translates to:
  /// **'Text messages often carry sign-in codes. Only your messaging app needs to read them.'**
  String get whySms;

  /// No description provided for @ruleCallLog.
  ///
  /// In en, this message translates to:
  /// **'Call log'**
  String get ruleCallLog;

  /// No description provided for @findingCallLog.
  ///
  /// In en, this message translates to:
  /// **'{app} can read your call log'**
  String findingCallLog(String app);

  /// No description provided for @whyCallLog.
  ///
  /// In en, this message translates to:
  /// **'The call log shows who you speak to and when. Only your phone app needs it.'**
  String get whyCallLog;

  /// No description provided for @ruleAllFiles.
  ///
  /// In en, this message translates to:
  /// **'All files access'**
  String get ruleAllFiles;

  /// No description provided for @findingAllFiles.
  ///
  /// In en, this message translates to:
  /// **'{app} can read all your files'**
  String findingAllFiles(String app);

  /// No description provided for @whyAllFiles.
  ///
  /// In en, this message translates to:
  /// **'This app can read and change every file in shared storage: photos, downloads, documents. A file manager needs it; most apps do not.'**
  String get whyAllFiles;

  /// No description provided for @ruleOverlay.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get ruleOverlay;

  /// No description provided for @findingOverlay.
  ///
  /// In en, this message translates to:
  /// **'{app} can draw over other apps'**
  String findingOverlay(String app);

  /// No description provided for @whyOverlay.
  ///
  /// In en, this message translates to:
  /// **'This app can draw on top of other apps. That can be used to cover what you see or to trick you into tapping.'**
  String get whyOverlay;

  /// No description provided for @ruleInstallsApps.
  ///
  /// In en, this message translates to:
  /// **'Installing other apps'**
  String get ruleInstallsApps;

  /// No description provided for @findingInstallsApps.
  ///
  /// In en, this message translates to:
  /// **'{app} can install other apps'**
  String findingInstallsApps(String app);

  /// No description provided for @whyInstallsApps.
  ///
  /// In en, this message translates to:
  /// **'This app can ask to install other apps from outside your app store. Keep it for the store or browser you install from.'**
  String get whyInstallsApps;

  /// No description provided for @ruleUsageAccess.
  ///
  /// In en, this message translates to:
  /// **'Usage access'**
  String get ruleUsageAccess;

  /// No description provided for @findingUsageAccess.
  ///
  /// In en, this message translates to:
  /// **'{app} can see which apps you use'**
  String findingUsageAccess(String app);

  /// No description provided for @whyUsageAccess.
  ///
  /// In en, this message translates to:
  /// **'This app can see which apps you use, when and for how long.'**
  String get whyUsageAccess;

  /// No description provided for @ruleOldTarget.
  ///
  /// In en, this message translates to:
  /// **'Built for an old Android'**
  String get ruleOldTarget;

  /// No description provided for @findingOldTarget.
  ///
  /// In en, this message translates to:
  /// **'{app} was built for Android {version}'**
  String findingOldTarget(String app, String version);

  /// No description provided for @whyOldTarget.
  ///
  /// In en, this message translates to:
  /// **'Apps built for Android 10 or older skip protections added since, such as limits on reading files and the automatic removal of unused permissions.'**
  String get whyOldTarget;

  /// No description provided for @ruleNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'Not updated for two years'**
  String get ruleNotUpdated;

  /// No description provided for @findingNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'{app} has not been updated for over {years} years'**
  String findingNotUpdated(String app, int years);

  /// No description provided for @whyNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'An app with no updates for two years is probably no longer looked after, so known problems in it stay open.'**
  String get whyNotUpdated;

  /// No description provided for @ruleUnused.
  ///
  /// In en, this message translates to:
  /// **'Unused apps with permissions'**
  String get ruleUnused;

  /// No description provided for @findingUnused.
  ///
  /// In en, this message translates to:
  /// **'{app} has not been used for 90 days'**
  String findingUnused(String app);

  /// No description provided for @whyUnused.
  ///
  /// In en, this message translates to:
  /// **'You have not opened this app for 90 days, and it still holds permissions. Remove it, or take the permissions away.'**
  String get whyUnused;

  /// No description provided for @ruleHiddenApp.
  ///
  /// In en, this message translates to:
  /// **'Apps with no icon and strong access'**
  String get ruleHiddenApp;

  /// No description provided for @findingHiddenApp.
  ///
  /// In en, this message translates to:
  /// **'{app} has no icon to open it and holds: {access}'**
  String findingHiddenApp(String app, String access);

  /// No description provided for @whyHiddenApp.
  ///
  /// In en, this message translates to:
  /// **'This app cannot be opened from the app list, so it is easy to forget that it is on the phone, and it holds access that tells it a lot about you. Some apps are like this for a good reason: a part of another app, or a service you set up yourself. If you do not know what it is or who put it there, open it in Settings, then remove it or take the access away. An app that switched its own icon off can still show one in the app list, but that icon opens Settings and not the app.'**
  String get whyHiddenApp;

  /// No description provided for @hiddenAccessibility.
  ///
  /// In en, this message translates to:
  /// **'accessibility service'**
  String get hiddenAccessibility;

  /// No description provided for @hiddenDeviceAdmin.
  ///
  /// In en, this message translates to:
  /// **'device admin'**
  String get hiddenDeviceAdmin;

  /// No description provided for @hiddenNotificationAccess.
  ///
  /// In en, this message translates to:
  /// **'notification access'**
  String get hiddenNotificationAccess;

  /// No description provided for @hiddenLocation.
  ///
  /// In en, this message translates to:
  /// **'location'**
  String get hiddenLocation;

  /// No description provided for @hiddenMicrophone.
  ///
  /// In en, this message translates to:
  /// **'microphone'**
  String get hiddenMicrophone;

  /// No description provided for @hiddenCamera.
  ///
  /// In en, this message translates to:
  /// **'camera'**
  String get hiddenCamera;

  /// No description provided for @hiddenSms.
  ///
  /// In en, this message translates to:
  /// **'text messages'**
  String get hiddenSms;

  /// No description provided for @hiddenCallLog.
  ///
  /// In en, this message translates to:
  /// **'call log'**
  String get hiddenCallLog;

  /// No description provided for @ruleQuietData.
  ///
  /// In en, this message translates to:
  /// **'Unopened apps that still use data'**
  String get ruleQuietData;

  /// No description provided for @findingQuietData.
  ///
  /// In en, this message translates to:
  /// **'{app} was not opened for 90 days and still sent and received {amount}'**
  String findingQuietData(String app, String amount);

  /// No description provided for @findingQuietDataAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{app} was not opened for 90 days and still sent and received at least {amount}'**
  String findingQuietDataAtLeast(String app, String amount);

  /// No description provided for @whyQuietData.
  ///
  /// In en, this message translates to:
  /// **'You have not opened this app for 90 days, yet in that time it sent or received data over Wi-Fi or mobile data. Android does not say what was sent or to whom. Some apps do their work without being opened, such as a widget, a backup or an app that syncs a watch. If you no longer use this one, remove it. If you want to keep it, its page in Settings shows its data use and lets you switch off background data.'**
  String get whyQuietData;

  /// No description provided for @appNoIcon.
  ///
  /// In en, this message translates to:
  /// **'Has no icon of its own in the app list'**
  String get appNoIcon;

  /// No description provided for @appDataUsed.
  ///
  /// In en, this message translates to:
  /// **'Sent and received {amount} in the last 90 days'**
  String appDataUsed(String amount);

  /// No description provided for @appDataUsedAtLeast.
  ///
  /// In en, this message translates to:
  /// **'Sent and received at least {amount} in the last 90 days. Android gave only part of the count.'**
  String appDataUsedAtLeast(String amount);

  /// No description provided for @appNoDataUsed.
  ///
  /// In en, this message translates to:
  /// **'Android counted no data for it in the last 90 days'**
  String get appNoDataUsed;

  /// No description provided for @checkScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Screen lock'**
  String get checkScreenLock;

  /// No description provided for @checkEncryption.
  ///
  /// In en, this message translates to:
  /// **'Storage encryption'**
  String get checkEncryption;

  /// No description provided for @checkWhyEncryption.
  ///
  /// In en, this message translates to:
  /// **'Everything stored on the phone is encrypted, and opens only with your screen lock.'**
  String get checkWhyEncryption;

  /// No description provided for @checkSecurityPatch.
  ///
  /// In en, this message translates to:
  /// **'Security update'**
  String get checkSecurityPatch;

  /// No description provided for @checkUsbDebugging.
  ///
  /// In en, this message translates to:
  /// **'USB debugging'**
  String get checkUsbDebugging;

  /// No description provided for @checkWirelessDebugging.
  ///
  /// In en, this message translates to:
  /// **'Wireless debugging'**
  String get checkWirelessDebugging;

  /// No description provided for @checkDeveloperOptions.
  ///
  /// In en, this message translates to:
  /// **'Developer options'**
  String get checkDeveloperOptions;

  /// No description provided for @checkLockScreenContent.
  ///
  /// In en, this message translates to:
  /// **'Message text on the lock screen'**
  String get checkLockScreenContent;

  /// No description provided for @checkWifiScanning.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi scanning while Wi-Fi is off'**
  String get checkWifiScanning;

  /// No description provided for @checkBluetoothScanning.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth scanning while Bluetooth is off'**
  String get checkBluetoothScanning;

  /// No description provided for @checkPrivateDns.
  ///
  /// In en, this message translates to:
  /// **'Private DNS'**
  String get checkPrivateDns;

  /// No description provided for @checkWhyPrivateDns.
  ///
  /// In en, this message translates to:
  /// **'Private DNS hides the names of the sites you look up from the network you are on, and can block trackers if you pick a filtering service.'**
  String get checkWhyPrivateDns;

  /// No description provided for @checkVpn.
  ///
  /// In en, this message translates to:
  /// **'VPN'**
  String get checkVpn;

  /// No description provided for @checkWhyVpn.
  ///
  /// In en, this message translates to:
  /// **'A VPN hides what you do from the network you are on, and your address from the sites you visit. It moves that trust to the VPN provider.'**
  String get checkWhyVpn;

  /// No description provided for @checkAdvancedProtection.
  ///
  /// In en, this message translates to:
  /// **'Advanced Protection'**
  String get checkAdvancedProtection;

  /// No description provided for @checkWhyAdvancedProtection.
  ///
  /// In en, this message translates to:
  /// **'Android\'s Advanced Protection switches on its strongest safeguards at once. Worth it if you are at higher risk.'**
  String get checkWhyAdvancedProtection;

  /// No description provided for @checkAlwaysOnVpn.
  ///
  /// In en, this message translates to:
  /// **'VPN always on, with nothing allowed outside it'**
  String get checkAlwaysOnVpn;

  /// No description provided for @checkWhyAlwaysOnVpn.
  ///
  /// In en, this message translates to:
  /// **'With \"Always-on VPN\" and \"Block connections without VPN\", nothing leaves the phone outside the VPN, not even for a moment while it reconnects. Android does not let apps read this setting.'**
  String get checkWhyAlwaysOnVpn;

  /// No description provided for @checkAdvertisingId.
  ///
  /// In en, this message translates to:
  /// **'Advertising ID deleted'**
  String get checkAdvertisingId;

  /// No description provided for @checkWhyAdvertisingId.
  ///
  /// In en, this message translates to:
  /// **'The advertising ID lets apps link what you do across them. Delete it under Settings, Privacy, Ads.'**
  String get checkWhyAdvertisingId;

  /// No description provided for @checkAutoReboot.
  ///
  /// In en, this message translates to:
  /// **'Auto reboot'**
  String get checkAutoReboot;

  /// No description provided for @checkWhyAutoReboot.
  ///
  /// In en, this message translates to:
  /// **'GrapheneOS can restart the phone when it has not been unlocked for a while, which puts your data back at rest, fully encrypted. Look under Settings, Security & privacy, Exploit protection.'**
  String get checkWhyAutoReboot;

  /// No description provided for @checkUsbPort.
  ///
  /// In en, this message translates to:
  /// **'USB-C port closed while the phone is locked'**
  String get checkUsbPort;

  /// No description provided for @checkWhyUsbPort.
  ///
  /// In en, this message translates to:
  /// **'GrapheneOS can refuse new USB connections while the phone is locked. Look under Settings, Security & privacy, Exploit protection.'**
  String get checkWhyUsbPort;

  /// No description provided for @checkWifiAutoOff.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi switches itself off when not connected'**
  String get checkWifiAutoOff;

  /// No description provided for @checkWhyWifiAutoOff.
  ///
  /// In en, this message translates to:
  /// **'GrapheneOS can switch Wi-Fi off after it has had no connection for a while. Look under Settings, Network & internet, Internet, Network preferences.'**
  String get checkWhyWifiAutoOff;

  /// No description provided for @checkBluetoothAutoOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth switches itself off when not connected'**
  String get checkBluetoothAutoOff;

  /// No description provided for @checkWhyBluetoothAutoOff.
  ///
  /// In en, this message translates to:
  /// **'GrapheneOS can switch Bluetooth off after it has had no connection for a while. Look under Settings, Connected devices, Connection preferences, Bluetooth.'**
  String get checkWhyBluetoothAutoOff;

  /// No description provided for @checkPinScrambling.
  ///
  /// In en, this message translates to:
  /// **'Scrambled PIN keypad'**
  String get checkPinScrambling;

  /// No description provided for @checkWhyPinScrambling.
  ///
  /// In en, this message translates to:
  /// **'A keypad with the digits in a new order each time stops someone learning your PIN from where you tap. Look under Settings, Security & privacy, Device unlock.'**
  String get checkWhyPinScrambling;

  /// No description provided for @checkDuressPin.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN'**
  String get checkDuressPin;

  /// No description provided for @checkWhyDuressPin.
  ///
  /// In en, this message translates to:
  /// **'A second PIN that erases the phone when it is entered. Look under Settings, Security & privacy, Device unlock.'**
  String get checkWhyDuressPin;

  /// No description provided for @checkNetworkSensors.
  ///
  /// In en, this message translates to:
  /// **'Network and Sensors permissions reviewed'**
  String get checkNetworkSensors;

  /// No description provided for @checkWhyNetworkSensors.
  ///
  /// In en, this message translates to:
  /// **'On GrapheneOS every app has a Network and a Sensors permission that you can switch off. Go through your apps and take them away where an app has no need for them.'**
  String get checkWhyNetworkSensors;

  /// No description provided for @findingCostsEach.
  ///
  /// In en, this message translates to:
  /// **'Each one takes {points} off the score, and all of this kind together {cap} at most.'**
  String findingCostsEach(int points, int cap);

  /// No description provided for @acceptedHeading.
  ///
  /// In en, this message translates to:
  /// **'You are fine with these'**
  String get acceptedHeading;

  /// No description provided for @nothingToLookAt.
  ///
  /// In en, this message translates to:
  /// **'Nothing to look at here.'**
  String get nothingToLookAt;

  /// No description provided for @aboutThisApp.
  ///
  /// In en, this message translates to:
  /// **'About this app'**
  String get aboutThisApp;

  /// No description provided for @readingPhone.
  ///
  /// In en, this message translates to:
  /// **'Reading the phone…'**
  String get readingPhone;

  /// No description provided for @lastUsedNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Switch on Usage access to see when it was last used'**
  String get lastUsedNeedsAccess;

  /// No description provided for @lastUsedUnknown.
  ///
  /// In en, this message translates to:
  /// **'Android did not say when it was last used'**
  String get lastUsedUnknown;

  /// No description provided for @holdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps that hold this'**
  String get holdersTitle;

  /// No description provided for @trackersTile.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get trackersTile;

  /// No description provided for @trackersTileWaiting.
  ///
  /// In en, this message translates to:
  /// **'Getting ready…'**
  String get trackersTileWaiting;

  /// No description provided for @trackersScanning.
  ///
  /// In en, this message translates to:
  /// **'Checking apps: {done} of {total}'**
  String trackersScanning(int done, int total);

  /// No description provided for @trackersTileSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tracker code found in your {apps} apps} =1{1 of your {apps} apps contains tracker code} other{{count} of your {apps} apps contain tracker code}}'**
  String trackersTileSub(int count, int apps);

  /// No description provided for @trackersIntro.
  ///
  /// In en, this message translates to:
  /// **'A tracker is code made to collect data about you or about how you use an app. ZT Privacy reads the names of the code inside each app on this phone and compares them with Exodus Privacy\'s list of known trackers. Nothing is sent anywhere: the list is inside this app.'**
  String get trackersIntro;

  /// No description provided for @trackersCaveat.
  ///
  /// In en, this message translates to:
  /// **'This shows that the code is in the app. It does not prove that the code runs, or what it sends. Code whose names were scrambled cannot be seen.'**
  String get trackersCaveat;

  /// No description provided for @trackersCredit.
  ///
  /// In en, this message translates to:
  /// **'Tracker list: Exodus Privacy, under the Open Database License (ODbL 1.0). {count} trackers, newest entry {date}.'**
  String trackersCredit(int count, String date);

  /// No description provided for @tabByTracker.
  ///
  /// In en, this message translates to:
  /// **'By tracker'**
  String get tabByTracker;

  /// No description provided for @appTrackerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Code from 1 tracker} other{Code from {count} trackers}}'**
  String appTrackerCount(int count);

  /// No description provided for @appNoTrackers.
  ///
  /// In en, this message translates to:
  /// **'No tracker code found'**
  String get appNoTrackers;

  /// No description provided for @appNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get appNotChecked;

  /// No description provided for @appUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Its code could not be read'**
  String get appUnreadable;

  /// No description provided for @noTrackersAnywhere.
  ///
  /// In en, this message translates to:
  /// **'No tracker code was found in these apps.'**
  String get noTrackersAnywhere;

  /// No description provided for @noTrackersYet.
  ///
  /// In en, this message translates to:
  /// **'No tracker code found so far.'**
  String get noTrackersYet;

  /// No description provided for @trackerInApps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 app} other{In {count} apps}}'**
  String trackerInApps(int count);

  /// No description provided for @appTrackersTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker code'**
  String get appTrackersTitle;

  /// No description provided for @appTrackersFound.
  ///
  /// In en, this message translates to:
  /// **'Contains code from:'**
  String get appTrackersFound;

  /// No description provided for @appTrackersNone.
  ///
  /// In en, this message translates to:
  /// **'No code from known trackers was found in this app.'**
  String get appTrackersNone;

  /// No description provided for @appTrackersNotChecked.
  ///
  /// In en, this message translates to:
  /// **'This app has not been checked yet.'**
  String get appTrackersNotChecked;

  /// No description provided for @appTrackersUnreadable.
  ///
  /// In en, this message translates to:
  /// **'ZT Privacy could not read this app\'s code.'**
  String get appTrackersUnreadable;

  /// No description provided for @kindAds.
  ///
  /// In en, this message translates to:
  /// **'Advertising'**
  String get kindAds;

  /// No description provided for @kindAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get kindAnalytics;

  /// No description provided for @kindLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get kindLocation;

  /// No description provided for @kindProfiling.
  ///
  /// In en, this message translates to:
  /// **'Profiling'**
  String get kindProfiling;

  /// No description provided for @kindIdentification.
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get kindIdentification;

  /// No description provided for @kindCrashReporting.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting'**
  String get kindCrashReporting;

  /// No description provided for @kindUnknown.
  ///
  /// In en, this message translates to:
  /// **'Kind not stated'**
  String get kindUnknown;

  /// No description provided for @trackerAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps that contain this code'**
  String get trackerAppsTitle;

  /// No description provided for @trackerNoApps.
  ///
  /// In en, this message translates to:
  /// **'No app on this list contains it now.'**
  String get trackerNoApps;

  /// No description provided for @trackerReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read about it at Exodus Privacy'**
  String get trackerReadMore;

  /// No description provided for @ruleTrackerCode.
  ///
  /// In en, this message translates to:
  /// **'Tracker code with permissions'**
  String get ruleTrackerCode;

  /// No description provided for @findingTrackerCode.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{app} contains code from 1 tracker and holds sensitive permissions} other{{app} contains code from {count} trackers and holds sensitive permissions}}'**
  String findingTrackerCode(String app, int count);

  /// No description provided for @whyTrackerCode.
  ///
  /// In en, this message translates to:
  /// **'This app contains code made for advertising, analytics or the like, and it also holds a permission that tells it something about you, such as location, contacts, camera or microphone. Finding the code does not prove that it runs or what it sends. The two together are still worth a look: take away the permissions the app does not need, or look for an app without this code.'**
  String get whyTrackerCode;

  /// No description provided for @appIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Part of its code could not be read'**
  String get appIncomplete;

  /// No description provided for @appTrackersIncompleteNone.
  ///
  /// In en, this message translates to:
  /// **'No tracker code was found in the part of this app that could be read. The rest could not be read, so it is not known whether the app is free of it.'**
  String get appTrackersIncompleteNone;

  /// No description provided for @appTrackersIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Part of this app\'s code could not be read, so there may be more.'**
  String get appTrackersIncomplete;

  /// No description provided for @changesTile.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get changesTile;

  /// No description provided for @changesTileNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new change since you last looked} other{{count} new changes since you last looked}}'**
  String changesTileNew(int count);

  /// No description provided for @changesTileNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new since you last looked'**
  String get changesTileNothingNew;

  /// No description provided for @changesTileNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed yet'**
  String get changesTileNone;

  /// No description provided for @changesIntro.
  ///
  /// In en, this message translates to:
  /// **'Each time you open ZT Privacy it compares your apps with the last time. A new app that contains tracker code is listed here, and so is an update that brought tracker code or started asking for a sensitive permission, and strong access switched on for an app, such as an accessibility service or a sensitive permission it now holds. The list is kept on this phone only.'**
  String get changesIntro;

  /// No description provided for @changesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed since ZT Privacy first looked at this phone.'**
  String get changesEmpty;

  /// No description provided for @changesNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get changesNew;

  /// No description provided for @changeNewApp.
  ///
  /// In en, this message translates to:
  /// **'{app} was installed. It contains code from: {names}'**
  String changeNewApp(String app, String names);

  /// No description provided for @changeTrackersAdded.
  ///
  /// In en, this message translates to:
  /// **'An update of {app} added code from: {names}'**
  String changeTrackersAdded(String app, String names);

  /// No description provided for @changeTrackersRemoved.
  ///
  /// In en, this message translates to:
  /// **'An update of {app} removed code from: {names}'**
  String changeTrackersRemoved(String app, String names);

  /// No description provided for @changePermissionsAdded.
  ///
  /// In en, this message translates to:
  /// **'An update of {app} started asking for: {names}'**
  String changePermissionsAdded(String app, String names);

  /// No description provided for @changeAppGone.
  ///
  /// In en, this message translates to:
  /// **'{app} is no longer on this phone.'**
  String changeAppGone(String app);

  /// No description provided for @breachTile.
  ///
  /// In en, this message translates to:
  /// **'Breach watch'**
  String get breachTile;

  /// No description provided for @breachTileStart.
  ///
  /// In en, this message translates to:
  /// **'See whether services you use were breached'**
  String get breachTileStart;

  /// No description provided for @breachTileNoServices.
  ///
  /// In en, this message translates to:
  /// **'Pick the services you use'**
  String get breachTileNoServices;

  /// No description provided for @breachTileOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 breach to deal with} other{{count} breaches to deal with}}'**
  String breachTileOpen(int count);

  /// No description provided for @breachTileClear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Nothing to deal with in 1 service} other{Nothing to deal with in {count} services}}'**
  String breachTileClear(int count);

  /// No description provided for @breachIntro.
  ///
  /// In en, this message translates to:
  /// **'A breach is when a service loses its users\' data to someone who should not have it. Pick the services you use, and ZT Privacy tells you which of them were breached, what leaked and what to do about it.'**
  String get breachIntro;

  /// No description provided for @breachStartExplain.
  ///
  /// In en, this message translates to:
  /// **'For this, ZT Privacy downloads the public list of known breaches from Have I Been Pwned. It is the same list for everyone. Nothing about you or the services you pick is sent: the comparison happens on this phone.'**
  String get breachStartExplain;

  /// No description provided for @breachDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the list'**
  String get breachDownload;

  /// No description provided for @breachDownloading.
  ///
  /// In en, this message translates to:
  /// **'Asking Have I Been Pwned…'**
  String get breachDownloading;

  /// No description provided for @breachDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The list could not be downloaded ({reason}). Check the connection and try again.'**
  String breachDownloadFailed(String reason);

  /// No description provided for @breachRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not look for new breaches ({reason}). This is the list of {date}.'**
  String breachRefreshFailed(String reason, String date);

  /// No description provided for @breachRefresh.
  ///
  /// In en, this message translates to:
  /// **'Look for new breaches'**
  String get breachRefresh;

  /// No description provided for @breachOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'To deal with'**
  String get breachOpenTitle;

  /// No description provided for @breachNoServices.
  ///
  /// In en, this message translates to:
  /// **'You have not picked any services yet.'**
  String get breachNoServices;

  /// No description provided for @breachNothingOpen.
  ///
  /// In en, this message translates to:
  /// **'Nothing to deal with: no known breach of your services is left open.'**
  String get breachNothingOpen;

  /// No description provided for @breachLeaked.
  ///
  /// In en, this message translates to:
  /// **'Leaked: {what}'**
  String breachLeaked(String what);

  /// No description provided for @breachServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services you use'**
  String get breachServicesTitle;

  /// No description provided for @breachServiceHandled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 known breach, dealt with} other{{count} known breaches, all dealt with}}'**
  String breachServiceHandled(int count);

  /// No description provided for @breachServiceNone.
  ///
  /// In en, this message translates to:
  /// **'No known breach'**
  String get breachServiceNone;

  /// No description provided for @breachAddServices.
  ///
  /// In en, this message translates to:
  /// **'Add services'**
  String get breachAddServices;

  /// No description provided for @breachMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Also here'**
  String get breachMoreTitle;

  /// No description provided for @passwordCheckTile.
  ///
  /// In en, this message translates to:
  /// **'Check a password'**
  String get passwordCheckTile;

  /// No description provided for @passwordCheckTileSub.
  ///
  /// In en, this message translates to:
  /// **'See whether a password shows up in known breaches'**
  String get passwordCheckTileSub;

  /// No description provided for @breachCredit.
  ///
  /// In en, this message translates to:
  /// **'Breach data: Have I Been Pwned, under the Creative Commons Attribution 4.0 licence. {count} breaches, list of {date}.'**
  String breachCredit(int count, String date);

  /// No description provided for @breachSourceLink.
  ///
  /// In en, this message translates to:
  /// **'Open haveibeenpwned.com'**
  String get breachSourceLink;

  /// No description provided for @breachUpToDate.
  ///
  /// In en, this message translates to:
  /// **'The list is up to date.'**
  String get breachUpToDate;

  /// No description provided for @serviceBreachesTitle.
  ///
  /// In en, this message translates to:
  /// **'Known breaches'**
  String get serviceBreachesTitle;

  /// No description provided for @serviceNoBreaches.
  ///
  /// In en, this message translates to:
  /// **'No breach of {name} is known. ZT Privacy looks for new breaches when you open it, once a day at most, and shows one here when it is added to the list.'**
  String serviceNoBreaches(String name);

  /// No description provided for @serviceHandleAll.
  ///
  /// In en, this message translates to:
  /// **'I dealt with all of these'**
  String get serviceHandleAll;

  /// No description provided for @serviceRemove.
  ///
  /// In en, this message translates to:
  /// **'Stop watching'**
  String get serviceRemove;

  /// No description provided for @serviceRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer watched.'**
  String serviceRemoved(String name);

  /// No description provided for @breachStateOpen.
  ///
  /// In en, this message translates to:
  /// **'To deal with'**
  String get breachStateOpen;

  /// No description provided for @breachStateHandled.
  ///
  /// In en, this message translates to:
  /// **'Dealt with'**
  String get breachStateHandled;

  /// No description provided for @breachHappened.
  ///
  /// In en, this message translates to:
  /// **'Happened: {date}'**
  String breachHappened(String date);

  /// No description provided for @breachAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Known since: {date}'**
  String breachAddedOn(String date);

  /// No description provided for @breachAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts in it: {count}'**
  String breachAccounts(String count);

  /// No description provided for @breachLeakedTitle.
  ///
  /// In en, this message translates to:
  /// **'What leaked'**
  String get breachLeakedTitle;

  /// No description provided for @breachUnverified.
  ///
  /// In en, this message translates to:
  /// **'Nobody could confirm that this breach is real.'**
  String get breachUnverified;

  /// No description provided for @breachFabricated.
  ///
  /// In en, this message translates to:
  /// **'Part of this data was made up.'**
  String get breachFabricated;

  /// No description provided for @breachAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get breachAdviceTitle;

  /// No description provided for @advicePassword.
  ///
  /// In en, this message translates to:
  /// **'Change your password at {service}. If you used the same password anywhere else, change it there too.'**
  String advicePassword(String service);

  /// No description provided for @adviceSecondStep.
  ///
  /// In en, this message translates to:
  /// **'Turn on a second step for signing in (two-factor) where {service} offers it.'**
  String adviceSecondStep(String service);

  /// No description provided for @adviceEmail.
  ///
  /// In en, this message translates to:
  /// **'Expect more spam and fake emails that mention {service}. Do not follow links in them.'**
  String adviceEmail(String service);

  /// No description provided for @advicePhone.
  ///
  /// In en, this message translates to:
  /// **'Expect scam calls and text messages. A caller who knows your details is not proof of who they are.'**
  String get advicePhone;

  /// No description provided for @adviceMoney.
  ///
  /// In en, this message translates to:
  /// **'Watch your bank and card statements. Ask your bank for a new card if anything looks wrong.'**
  String get adviceMoney;

  /// No description provided for @adviceQuestions.
  ///
  /// In en, this message translates to:
  /// **'Change your security questions, here and wherever you gave the same answers.'**
  String get adviceQuestions;

  /// No description provided for @adviceIdentity.
  ///
  /// In en, this message translates to:
  /// **'Be careful with anyone who knows these details and says they are a company or an authority.'**
  String get adviceIdentity;

  /// No description provided for @adviceUnused.
  ///
  /// In en, this message translates to:
  /// **'If you no longer use {service}, ask them to delete your account.'**
  String adviceUnused(String service);

  /// No description provided for @breachAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About this breach'**
  String get breachAboutTitle;

  /// No description provided for @breachEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'The description comes from Have I Been Pwned, in English.'**
  String get breachEnglishOnly;

  /// No description provided for @breachHandle.
  ///
  /// In en, this message translates to:
  /// **'I dealt with this'**
  String get breachHandle;

  /// No description provided for @breachUnhandle.
  ///
  /// In en, this message translates to:
  /// **'Not dealt with yet'**
  String get breachUnhandle;

  /// No description provided for @breachDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Open the service\'s own notice'**
  String get breachDisclosure;

  /// No description provided for @breachSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Source: Have I Been Pwned'**
  String get breachSourceNote;

  /// No description provided for @breachGone.
  ///
  /// In en, this message translates to:
  /// **'This breach is no longer in the list.'**
  String get breachGone;

  /// No description provided for @pickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or site'**
  String get pickerSearch;

  /// No description provided for @pickerIntro.
  ///
  /// In en, this message translates to:
  /// **'These are the services with a known breach. To watch a service that is not listed, type its site, for example example.com.'**
  String get pickerIntro;

  /// No description provided for @pickerBreaches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 known breach} other{{count} known breaches}}'**
  String pickerBreaches(int count);

  /// No description provided for @pickerWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get pickerWatching;

  /// No description provided for @pickerCustom.
  ///
  /// In en, this message translates to:
  /// **'Watch {site}'**
  String pickerCustom(String site);

  /// No description provided for @pickerCustomSub.
  ///
  /// In en, this message translates to:
  /// **'No known breach yet. You will see it here if one is added.'**
  String get pickerCustomSub;

  /// No description provided for @pickerNothing.
  ///
  /// In en, this message translates to:
  /// **'No service with a known breach matches. Type a full site name, like example.com, to watch it anyway.'**
  String get pickerNothing;

  /// No description provided for @pickerAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added.'**
  String pickerAdded(String name);

  /// No description provided for @passwordIntro.
  ///
  /// In en, this message translates to:
  /// **'Type a password to see whether it shows up in known breaches. A password that leaked once is among the first that anyone breaking into accounts will try.'**
  String get passwordIntro;

  /// No description provided for @passwordHow.
  ///
  /// In en, this message translates to:
  /// **'The password does not leave this phone. ZT Privacy scrambles it here and sends only the first five characters of the scrambled form to Have I Been Pwned, which answers with about a thousand possible matches. The comparison happens on this phone, and nothing is kept.'**
  String get passwordHow;

  /// No description provided for @passwordField.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordField;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get passwordHide;

  /// No description provided for @passwordCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get passwordCheck;

  /// No description provided for @passwordFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This password was seen once in known breaches.} other{This password was seen {shown} times in known breaches.}}'**
  String passwordFound(int count, String shown);

  /// No description provided for @passwordFoundAdvice.
  ///
  /// In en, this message translates to:
  /// **'Do not use it. If you use it anywhere, change it there.'**
  String get passwordFoundAdvice;

  /// No description provided for @passwordNotFound.
  ///
  /// In en, this message translates to:
  /// **'This password is not in the known breaches.'**
  String get passwordNotFound;

  /// No description provided for @passwordNotFoundNote.
  ///
  /// In en, this message translates to:
  /// **'That does not make it a strong password. Long, and different for every service, is what counts.'**
  String get passwordNotFoundNote;

  /// No description provided for @passwordFailed.
  ///
  /// In en, this message translates to:
  /// **'The check could not be done ({reason}). Check the connection and try again.'**
  String passwordFailed(String reason);

  /// No description provided for @apkTile.
  ///
  /// In en, this message translates to:
  /// **'Check an APK'**
  String get apkTile;

  /// No description provided for @apkTileSub.
  ///
  /// In en, this message translates to:
  /// **'Before installing an app from outside a store'**
  String get apkTileSub;

  /// No description provided for @apkTitle.
  ///
  /// In en, this message translates to:
  /// **'Check an APK'**
  String get apkTitle;

  /// No description provided for @apkReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the file…'**
  String get apkReading;

  /// No description provided for @apkScanning.
  ///
  /// In en, this message translates to:
  /// **'Looking for tracker code…'**
  String get apkScanning;

  /// No description provided for @apkNotAnApp.
  ///
  /// In en, this message translates to:
  /// **'This file is not an app Android can read. Only single .apk files can be checked, not bundles such as .apks or .xapk.'**
  String get apkNotAnApp;

  /// No description provided for @apkTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to be an app.'**
  String get apkTooLarge;

  /// No description provided for @apkNoPicker.
  ///
  /// In en, this message translates to:
  /// **'This phone has no file picker to open.'**
  String get apkNoPicker;

  /// No description provided for @apkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read.'**
  String get apkUnreadable;

  /// No description provided for @apkVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String apkVersion(String version);

  /// No description provided for @apkFile.
  ///
  /// In en, this message translates to:
  /// **'File: {name}, {size}'**
  String apkFile(String name, String size);

  /// No description provided for @apkNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'What to know'**
  String get apkNotesTitle;

  /// No description provided for @apkDifferentKey.
  ///
  /// In en, this message translates to:
  /// **'Signed with another key than the installed app'**
  String get apkDifferentKey;

  /// No description provided for @apkDifferentKeyWhy.
  ///
  /// In en, this message translates to:
  /// **'Android will not install this file over the installed {app}. It may not come from the same maker. Installing it would mean removing the installed app and its data first.'**
  String apkDifferentKeyWhy(String app);

  /// No description provided for @apkKeyUnknown.
  ///
  /// In en, this message translates to:
  /// **'The signing keys could not be compared'**
  String get apkKeyUnknown;

  /// No description provided for @apkKeyUnknownWhy.
  ///
  /// In en, this message translates to:
  /// **'Android did not give the signing key of the file or of the installed app.'**
  String get apkKeyUnknownWhy;

  /// No description provided for @apkOlder.
  ///
  /// In en, this message translates to:
  /// **'Older than the installed version'**
  String get apkOlder;

  /// No description provided for @apkOlderWhy.
  ///
  /// In en, this message translates to:
  /// **'The installed version is {version}. An older version can bring back problems fixed since, and installing it means removing the installed app and its data first.'**
  String apkOlderWhy(String version);

  /// No description provided for @apkBuiltFor.
  ///
  /// In en, this message translates to:
  /// **'Built for Android {version}'**
  String apkBuiltFor(String version);

  /// No description provided for @apkRefusedTargetWhy.
  ///
  /// In en, this message translates to:
  /// **'New Android versions refuse to install apps built for Android 6 or older. An app this old also skips years of protections.'**
  String get apkRefusedTargetWhy;

  /// No description provided for @apkAskAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Can ask to be an accessibility service'**
  String get apkAskAccessibility;

  /// No description provided for @apkAskNotifications.
  ///
  /// In en, this message translates to:
  /// **'Can ask to read notifications'**
  String get apkAskNotifications;

  /// No description provided for @apkAskDeviceAdmin.
  ///
  /// In en, this message translates to:
  /// **'Can ask to be a device admin'**
  String get apkAskDeviceAdmin;

  /// No description provided for @apkAskKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Can be used as a keyboard'**
  String get apkAskKeyboard;

  /// No description provided for @apkAskVpn.
  ///
  /// In en, this message translates to:
  /// **'Can run as a VPN'**
  String get apkAskVpn;

  /// No description provided for @apkWhyKeyboard.
  ///
  /// In en, this message translates to:
  /// **'A keyboard sees everything typed with it. Use one only from a maker you trust.'**
  String get apkWhyKeyboard;

  /// No description provided for @apkWhyVpn.
  ///
  /// In en, this message translates to:
  /// **'A VPN app can see where all of the phone\'s internet traffic goes. Use one only from a maker you trust.'**
  String get apkWhyVpn;

  /// No description provided for @apkAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Android gives these only once they are switched on by hand in Settings.'**
  String get apkAccessNote;

  /// No description provided for @apkTrackers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Code from 1 tracker} other{Code from {count} trackers}}'**
  String apkTrackers(int count);

  /// No description provided for @apkTrackersWhy.
  ///
  /// In en, this message translates to:
  /// **'Kits from other companies are built into it. The list is below.'**
  String get apkTrackersWhy;

  /// No description provided for @apkNewPermissions.
  ///
  /// In en, this message translates to:
  /// **'Asks for more than the installed version'**
  String get apkNewPermissions;

  /// No description provided for @apkNewPermissionsWhy.
  ///
  /// In en, this message translates to:
  /// **'New: {names}'**
  String apkNewPermissionsWhy(String names);

  /// No description provided for @apkNothingStandsOut.
  ///
  /// In en, this message translates to:
  /// **'Nothing stands out. Still, install apps only from makers you trust.'**
  String get apkNothingStandsOut;

  /// No description provided for @apkInstalledTitle.
  ///
  /// In en, this message translates to:
  /// **'The installed app'**
  String get apkInstalledTitle;

  /// No description provided for @apkNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed on this phone.'**
  String get apkNotInstalled;

  /// No description provided for @apkInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed: version {version}.'**
  String apkInstalledVersion(String version);

  /// No description provided for @apkIsNewer.
  ///
  /// In en, this message translates to:
  /// **'This file is a newer version.'**
  String get apkIsNewer;

  /// No description provided for @apkIsSame.
  ///
  /// In en, this message translates to:
  /// **'This file is the same version.'**
  String get apkIsSame;

  /// No description provided for @apkIsOlder.
  ///
  /// In en, this message translates to:
  /// **'This file is an older version.'**
  String get apkIsOlder;

  /// No description provided for @apkSameKey.
  ///
  /// In en, this message translates to:
  /// **'Signed with the same key as the installed app, so it comes from the same maker.'**
  String get apkSameKey;

  /// No description provided for @apkDifferentKeyShort.
  ///
  /// In en, this message translates to:
  /// **'Signed with another key than the installed app.'**
  String get apkDifferentKeyShort;

  /// No description provided for @apkKeyUnknownShort.
  ///
  /// In en, this message translates to:
  /// **'The signing keys could not be compared.'**
  String get apkKeyUnknownShort;

  /// No description provided for @apkNoNewPermissions.
  ///
  /// In en, this message translates to:
  /// **'Asks for no permission the installed version does not.'**
  String get apkNoNewPermissions;

  /// No description provided for @apkNewPermissionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Asks for 1 permission the installed version does not.} other{Asks for {count} permissions the installed version does not.}}'**
  String apkNewPermissionCount(int count);

  /// No description provided for @apkPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions it asks for'**
  String get apkPermissionsTitle;

  /// No description provided for @apkNoPermissions.
  ///
  /// In en, this message translates to:
  /// **'It asks for no permissions.'**
  String get apkNoPermissions;

  /// No description provided for @apkNoNamedPermissions.
  ///
  /// In en, this message translates to:
  /// **'None of the permissions ZT Privacy points out.'**
  String get apkNoNamedPermissions;

  /// No description provided for @apkAllPermissions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 permission by Android\'s name} other{All {count} by Android\'s names}}'**
  String apkAllPermissions(int count);

  /// No description provided for @apkKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Signing key'**
  String get apkKeyTitle;

  /// No description provided for @apkKeyWhy.
  ///
  /// In en, this message translates to:
  /// **'Some makers publish this fingerprint so that it can be compared before installing.'**
  String get apkKeyWhy;

  /// No description provided for @apkKeyNotRead.
  ///
  /// In en, this message translates to:
  /// **'Android did not give the file\'s signing key.'**
  String get apkKeyNotRead;

  /// No description provided for @apkKeyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get apkKeyCopy;

  /// No description provided for @apkKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint copied'**
  String get apkKeyCopied;

  /// No description provided for @apkPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'The file was read on this phone only. Nothing was installed or sent, and the copy is deleted when this page closes.'**
  String get apkPhoneOnly;

  /// No description provided for @apkHowToInstall.
  ///
  /// In en, this message translates to:
  /// **'To install it, open the file from where it was saved.'**
  String get apkHowToInstall;

  /// No description provided for @changeAccessTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Access switched on for {app}: {names}'**
  String changeAccessTurnedOn(String app, String names);

  /// No description provided for @accessKeyboard.
  ///
  /// In en, this message translates to:
  /// **'keyboard'**
  String get accessKeyboard;

  /// No description provided for @accessAlwaysOnVpn.
  ///
  /// In en, this message translates to:
  /// **'always-on VPN'**
  String get accessAlwaysOnVpn;

  /// No description provided for @dailyCheckChannel.
  ///
  /// In en, this message translates to:
  /// **'Daily check'**
  String get dailyCheckChannel;

  /// No description provided for @dailyCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check every day'**
  String get dailyCheckTitle;

  /// No description provided for @dailyCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Once a day, also while ZT Privacy is locked, your apps are compared with the last time, and a notification says how many changes there are, never which apps. For this, the list is sealed with a key kept on this phone instead of your account\'s key. It stays on this phone either way.'**
  String get dailyCheckBody;

  /// No description provided for @dailyCheckNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for ZT Privacy, so the daily check fills in this list without telling.'**
  String get dailyCheckNoNotifications;

  /// No description provided for @dailyCheckAllowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get dailyCheckAllowNotifications;

  /// No description provided for @toolsTile.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTile;

  /// No description provided for @toolsTileSub.
  ///
  /// In en, this message translates to:
  /// **'Photo check, link cleaner, tracker-blocking DNS'**
  String get toolsTileSub;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @toolsIntro.
  ///
  /// In en, this message translates to:
  /// **'Small tools that work on this phone only. Nothing you check here is sent anywhere.'**
  String get toolsIntro;

  /// No description provided for @photoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo check'**
  String get photoTitle;

  /// No description provided for @photoToolSub.
  ///
  /// In en, this message translates to:
  /// **'See where and with what a photo was taken, and share it without that'**
  String get photoToolSub;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to be a photo.'**
  String get photoTooLarge;

  /// No description provided for @photoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as a photo.'**
  String get photoUnreadable;

  /// No description provided for @photoReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the photo…'**
  String get photoReading;

  /// No description provided for @photoNothing.
  ///
  /// In en, this message translates to:
  /// **'This photo carries no details about where, when or with what it was taken.'**
  String get photoNothing;

  /// No description provided for @photoTellsPlace.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This photo tells where it was taken} other{This photo tells where it was taken, and {count} details in all}}'**
  String photoTellsPlace(int count);

  /// No description provided for @photoTells.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This photo carries 1 detail} other{This photo carries {count} details}}'**
  String photoTells(int count);

  /// No description provided for @photoClean.
  ///
  /// In en, this message translates to:
  /// **'Make a copy without these details'**
  String get photoClean;

  /// No description provided for @photoCleanAnyway.
  ///
  /// In en, this message translates to:
  /// **'Make a clean copy anyway'**
  String get photoCleanAnyway;

  /// No description provided for @photoCleanFailed.
  ///
  /// In en, this message translates to:
  /// **'The copy could not be made. The photo was left as it is.'**
  String get photoCleanFailed;

  /// No description provided for @photoCleanMade.
  ///
  /// In en, this message translates to:
  /// **'Made {name}.'**
  String photoCleanMade(String name);

  /// No description provided for @photoCleanVerified.
  ///
  /// In en, this message translates to:
  /// **'{name} is ready, and none of these details are in it: the copy was read again to make sure.'**
  String photoCleanVerified(String name);

  /// No description provided for @photoCleanLeftover.
  ///
  /// In en, this message translates to:
  /// **'The copy still has: {parts}. Share it with care.'**
  String photoCleanLeftover(String parts);

  /// No description provided for @photoRedrawn.
  ///
  /// In en, this message translates to:
  /// **'This kind of photo cannot be cleaned part by part, so the copy is the picture drawn again as a JPEG.'**
  String get photoRedrawn;

  /// No description provided for @photoTurned.
  ///
  /// In en, this message translates to:
  /// **'This photo was stored turned on its side, so the copy is the picture drawn again the right way up as a PNG.'**
  String get photoTurned;

  /// No description provided for @photoShare.
  ///
  /// In en, this message translates to:
  /// **'Share the copy'**
  String get photoShare;

  /// No description provided for @photoSave.
  ///
  /// In en, this message translates to:
  /// **'Save the copy'**
  String get photoSave;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get photoSaved;

  /// No description provided for @photoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The copy could not be saved there.'**
  String get photoSaveFailed;

  /// No description provided for @photoShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The copy could not be shared.'**
  String get photoShareFailed;

  /// No description provided for @photoPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'The photo ({size}) and its copy stay on this phone and are deleted when you leave this page. The original photo is not changed.'**
  String photoPhoneOnly(String size);

  /// No description provided for @photoKindLocation.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get photoKindLocation;

  /// No description provided for @photoKindTime.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get photoKindTime;

  /// No description provided for @photoKindDevice.
  ///
  /// In en, this message translates to:
  /// **'With what'**
  String get photoKindDevice;

  /// No description provided for @photoKindIdentity.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get photoKindIdentity;

  /// No description provided for @photoKindText.
  ///
  /// In en, this message translates to:
  /// **'Words in the photo'**
  String get photoKindText;

  /// No description provided for @photoKindHidden.
  ///
  /// In en, this message translates to:
  /// **'Parts that can hold more'**
  String get photoKindHidden;

  /// No description provided for @photoFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Place (latitude, longitude)'**
  String get photoFieldLocation;

  /// No description provided for @photoFieldAltitude.
  ///
  /// In en, this message translates to:
  /// **'Height above the sea'**
  String get photoFieldAltitude;

  /// No description provided for @photoFieldGpsDate.
  ///
  /// In en, this message translates to:
  /// **'Date of the location fix'**
  String get photoFieldGpsDate;

  /// No description provided for @photoFieldTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get photoFieldTaken;

  /// No description provided for @photoFieldChanged.
  ///
  /// In en, this message translates to:
  /// **'Last changed'**
  String get photoFieldChanged;

  /// No description provided for @photoFieldOffset.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get photoFieldOffset;

  /// No description provided for @photoFieldMake.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get photoFieldMake;

  /// No description provided for @photoFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Phone or camera'**
  String get photoFieldModel;

  /// No description provided for @photoFieldLensMake.
  ///
  /// In en, this message translates to:
  /// **'Lens made by'**
  String get photoFieldLensMake;

  /// No description provided for @photoFieldLensModel.
  ///
  /// In en, this message translates to:
  /// **'Lens'**
  String get photoFieldLensModel;

  /// No description provided for @photoFieldSoftware.
  ///
  /// In en, this message translates to:
  /// **'App or software'**
  String get photoFieldSoftware;

  /// No description provided for @photoFieldOwner.
  ///
  /// In en, this message translates to:
  /// **'Camera owner'**
  String get photoFieldOwner;

  /// No description provided for @photoFieldArtist.
  ///
  /// In en, this message translates to:
  /// **'Photographer'**
  String get photoFieldArtist;

  /// No description provided for @photoFieldCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get photoFieldCopyright;

  /// No description provided for @photoFieldBodySerial.
  ///
  /// In en, this message translates to:
  /// **'Camera serial number'**
  String get photoFieldBodySerial;

  /// No description provided for @photoFieldLensSerial.
  ///
  /// In en, this message translates to:
  /// **'Lens serial number'**
  String get photoFieldLensSerial;

  /// No description provided for @photoFieldUniqueId.
  ///
  /// In en, this message translates to:
  /// **'Photo id'**
  String get photoFieldUniqueId;

  /// No description provided for @photoFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get photoFieldDescription;

  /// No description provided for @photoFieldComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get photoFieldComment;

  /// No description provided for @photoFieldMakerNote.
  ///
  /// In en, this message translates to:
  /// **'Maker data'**
  String get photoFieldMakerNote;

  /// No description provided for @photoFieldXmp.
  ///
  /// In en, this message translates to:
  /// **'XMP data'**
  String get photoFieldXmp;

  /// No description provided for @photoFieldFileComment.
  ///
  /// In en, this message translates to:
  /// **'File comment'**
  String get photoFieldFileComment;

  /// No description provided for @photoFieldAppended.
  ///
  /// In en, this message translates to:
  /// **'Data after the picture'**
  String get photoFieldAppended;

  /// No description provided for @photoFieldPngText.
  ///
  /// In en, this message translates to:
  /// **'Text parts'**
  String get photoFieldPngText;

  /// No description provided for @photoExplainMakerNote.
  ///
  /// In en, this message translates to:
  /// **'Data in the maker\'s own form. It can hold the serial number, settings and more.'**
  String get photoExplainMakerNote;

  /// No description provided for @photoExplainXmp.
  ///
  /// In en, this message translates to:
  /// **'Extra details written by apps: edits, ratings, sometimes names and places.'**
  String get photoExplainXmp;

  /// No description provided for @photoExplainFileComment.
  ///
  /// In en, this message translates to:
  /// **'A note written into the file.'**
  String get photoExplainFileComment;

  /// No description provided for @photoExplainAppended.
  ///
  /// In en, this message translates to:
  /// **'More stored after the picture: the video of a motion photo, or a second picture. It can carry its own details.'**
  String get photoExplainAppended;

  /// No description provided for @photoExplainPngText.
  ///
  /// In en, this message translates to:
  /// **'Text written into the file by the app that saved it.'**
  String get photoExplainPngText;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link cleaner'**
  String get linkTitle;

  /// No description provided for @linkToolSub.
  ///
  /// In en, this message translates to:
  /// **'Take the tracking parts out of a link before you share it'**
  String get linkToolSub;

  /// No description provided for @linkIntro.
  ///
  /// In en, this message translates to:
  /// **'Sites and apps add parts to a link that tell who shared it and where it was clicked. Paste a link here, or share it to ZT Privacy from any app.'**
  String get linkIntro;

  /// No description provided for @linkInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkInputLabel;

  /// No description provided for @linkPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get linkPaste;

  /// No description provided for @linkNone.
  ///
  /// In en, this message translates to:
  /// **'No web link in this text.'**
  String get linkNone;

  /// No description provided for @linkCleaned.
  ///
  /// In en, this message translates to:
  /// **'Cleaned'**
  String get linkCleaned;

  /// No description provided for @linkAlreadyClean.
  ///
  /// In en, this message translates to:
  /// **'No tracking parts known to ZT Privacy'**
  String get linkAlreadyClean;

  /// No description provided for @linkUnwrapped.
  ///
  /// In en, this message translates to:
  /// **'Taken out of a {host} link, which counts the click before sending you on.'**
  String linkUnwrapped(String host);

  /// No description provided for @linkRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part taken out:} other{{count} parts taken out:}}'**
  String linkRemoved(int count);

  /// No description provided for @linkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get linkCopy;

  /// No description provided for @linkShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get linkShare;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get linkCopied;

  /// No description provided for @linkPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'The link is cleaned on this phone. It is not opened or looked up, and only parts known to track are taken out, so it still opens the same page.'**
  String get linkPhoneOnly;

  /// No description provided for @dnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Block trackers with Private DNS'**
  String get dnsTitle;

  /// No description provided for @dnsToolSub.
  ///
  /// In en, this message translates to:
  /// **'A guide and a test, without using the VPN slot'**
  String get dnsToolSub;

  /// No description provided for @dnsToolBlocking.
  ///
  /// In en, this message translates to:
  /// **'In use: {name}'**
  String dnsToolBlocking(String name);

  /// No description provided for @dnsToolOwn.
  ///
  /// In en, this message translates to:
  /// **'In use: {host}'**
  String dnsToolOwn(String host);

  /// No description provided for @dnsStateOff.
  ///
  /// In en, this message translates to:
  /// **'Private DNS is off: the network you are on can read which sites and services the phone looks up.'**
  String get dnsStateOff;

  /// No description provided for @dnsStateAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Private DNS is on \"Automatic\": lookups are hidden when the network allows it, and nothing is blocked.'**
  String get dnsStateAutomatic;

  /// No description provided for @dnsStateService.
  ///
  /// In en, this message translates to:
  /// **'Private DNS uses {name}, which blocks trackers.'**
  String dnsStateService(String name);

  /// No description provided for @dnsStateHost.
  ///
  /// In en, this message translates to:
  /// **'Private DNS uses {host}. Use the test below to see whether it blocks trackers.'**
  String dnsStateHost(String host);

  /// No description provided for @dnsVpnNote.
  ///
  /// In en, this message translates to:
  /// **'A VPN is on. While it runs it may answer lookups itself; the test shows what the phone gets now.'**
  String get dnsVpnNote;

  /// No description provided for @dnsWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get dnsWhyTitle;

  /// No description provided for @dnsWhy.
  ///
  /// In en, this message translates to:
  /// **'Before an app sends anything to a tracker company, the phone looks up the company\'s server by name. A DNS service that blocks trackers answers \"no such server\", so the data has nowhere to go. Android has this built in as Private DNS: no app is needed, and the one VPN slot stays free for a real VPN. It blocks by name only, so a site may now and then miss an ad or a link that goes through a tracker; switching Private DNS back takes a moment.'**
  String get dnsWhy;

  /// No description provided for @dnsServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services that block trackers'**
  String get dnsServicesTitle;

  /// No description provided for @dnsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the name'**
  String get dnsCopy;

  /// No description provided for @dnsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {host}.'**
  String dnsCopied(String host);

  /// No description provided for @dnsAboutAdguard.
  ///
  /// In en, this message translates to:
  /// **'Blocks ads and trackers. Free, no account.'**
  String get dnsAboutAdguard;

  /// No description provided for @dnsAboutAdguardFamily.
  ///
  /// In en, this message translates to:
  /// **'Also blocks adult sites and turns on safe search.'**
  String get dnsAboutAdguardFamily;

  /// No description provided for @dnsAboutDns4eu.
  ///
  /// In en, this message translates to:
  /// **'Blocks ads and trackers. Backed by the European Union, free, no account.'**
  String get dnsAboutDns4eu;

  /// No description provided for @dnsServicesNote.
  ///
  /// In en, this message translates to:
  /// **'The service you pick sees the names the phone looks up, as your internet provider does now. ZT Privacy has no tie to these services. Checked 6 December 2026.'**
  String get dnsServicesNote;

  /// No description provided for @dnsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to set it'**
  String get dnsHowTitle;

  /// No description provided for @dnsHow.
  ///
  /// In en, this message translates to:
  /// **'1. Copy a name above.\n2. Open Network & internet below, then Private DNS.\n3. Pick \"Private DNS provider hostname\", paste the name and save.\n4. Come back here and run the test.'**
  String get dnsHow;

  /// No description provided for @dnsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Network & internet'**
  String get dnsOpenSettings;

  /// No description provided for @dnsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get dnsTestTitle;

  /// No description provided for @dnsTestIntro.
  ///
  /// In en, this message translates to:
  /// **'Asks the phone\'s DNS for five tracker servers of different companies, and for zerotrust.bz to make sure the phone is online.'**
  String get dnsTestIntro;

  /// No description provided for @dnsTest.
  ///
  /// In en, this message translates to:
  /// **'Test blocking'**
  String get dnsTest;

  /// No description provided for @dnsTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get dnsTesting;

  /// No description provided for @dnsResultBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocking works: {blocked} of {total} tracker servers were refused.'**
  String dnsResultBlocks(int blocked, int total);

  /// No description provided for @dnsResultPartly.
  ///
  /// In en, this message translates to:
  /// **'Only {blocked} of {total} tracker servers were refused: this DNS blocks a few, not most.'**
  String dnsResultPartly(int blocked, int total);

  /// No description provided for @dnsResultNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is blocked: every tracker server was found.'**
  String get dnsResultNone;

  /// No description provided for @dnsResultOffline.
  ///
  /// In en, this message translates to:
  /// **'The phone could not look up anything right now, so blocking cannot be told. Check the connection and try again.'**
  String get dnsResultOffline;

  /// No description provided for @dnsHostBlocked.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get dnsHostBlocked;

  /// No description provided for @dnsHostAnswered.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get dnsHostAnswered;

  /// No description provided for @dnsHostTimeout.
  ///
  /// In en, this message translates to:
  /// **'No answer in time'**
  String get dnsHostTimeout;

  /// No description provided for @dnsTestCache.
  ///
  /// In en, this message translates to:
  /// **'Just changed the setting? The phone remembers answers for a short while: wait a minute and test again.'**
  String get dnsTestCache;

  /// No description provided for @dnsTestPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The test only looks up these names with the phone\'s own DNS. Nothing is fetched from them, and nothing else is sent.'**
  String get dnsTestPrivacy;

  /// No description provided for @accountTile.
  ///
  /// In en, this message translates to:
  /// **'ZT account'**
  String get accountTile;

  /// No description provided for @accountTileSub.
  ///
  /// In en, this message translates to:
  /// **'Where it\'s signed in, what the server keeps, what is shared'**
  String get accountTileSub;

  /// No description provided for @accountLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The account server could not be reached: {error}'**
  String accountLoadFailed(String error);

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Account: {email}'**
  String accountEmail(String email);

  /// No description provided for @accountDeletion.
  ///
  /// In en, this message translates to:
  /// **'This account is set to be deleted on {date}. It can still be kept, in Settings.'**
  String accountDeletion(String date);

  /// No description provided for @accountAllGood.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the account needs a look.'**
  String get accountAllGood;

  /// No description provided for @accountOldSignIns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One sign-in hasn\'t been used for 90 days} other{{count} sign-ins haven\'t been used for 90 days}}'**
  String accountOldSignIns(int count);

  /// No description provided for @accountOldSignInsText.
  ///
  /// In en, this message translates to:
  /// **'Most likely an old phone or an app that was removed. Ending them does no harm: an app still in use asks to sign in again.'**
  String get accountOldSignInsText;

  /// No description provided for @accountEndOld.
  ///
  /// In en, this message translates to:
  /// **'End them'**
  String get accountEndOld;

  /// No description provided for @accountAnswered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Someone answered an invite and waits to be let in} other{{count} people answered invites and wait to be let in}}'**
  String accountAnswered(int count);

  /// No description provided for @accountAnsweredText.
  ///
  /// In en, this message translates to:
  /// **'Let them in, or cancel the invite, in the app it came from. Only someone expected should be let in.'**
  String get accountAnsweredText;

  /// No description provided for @accountRecovery.
  ///
  /// In en, this message translates to:
  /// **'Is the recovery key kept somewhere safe?'**
  String get accountRecovery;

  /// No description provided for @accountRecoveryText.
  ///
  /// In en, this message translates to:
  /// **'It\'s the only way back into the account if the password is forgotten. Nobody, not even Zero Trust, can reset the password and keep the data readable.'**
  String get accountRecoveryText;

  /// No description provided for @accountRecoveryKept.
  ///
  /// In en, this message translates to:
  /// **'It\'s kept somewhere safe'**
  String get accountRecoveryKept;

  /// No description provided for @accountRecoveryNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new one in Settings'**
  String get accountRecoveryNew;

  /// No description provided for @accountOpenInvites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One invite link still works} other{{count} invite links still work}}'**
  String accountOpenInvites(int count);

  /// No description provided for @accountOpenInvitesText.
  ///
  /// In en, this message translates to:
  /// **'Anyone who has the link can ask to join until it ends. One that is no longer needed can be cancelled in its app.'**
  String get accountOpenInvitesText;

  /// No description provided for @accountSignInsTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in ({count})'**
  String accountSignInsTitle(int count);

  /// No description provided for @accountSignInsIntro.
  ///
  /// In en, this message translates to:
  /// **'Each ZT app signs in on its own, so a phone shows once for every ZT app on it.'**
  String get accountSignInsIntro;

  /// No description provided for @accountSignInUnknown.
  ///
  /// In en, this message translates to:
  /// **'A ZT app (an older version)'**
  String get accountSignInUnknown;

  /// No description provided for @accountSignInThis.
  ///
  /// In en, this message translates to:
  /// **'This app on this phone'**
  String get accountSignInThis;

  /// No description provided for @accountSignInDates.
  ///
  /// In en, this message translates to:
  /// **'Since {since}, last used {used}'**
  String accountSignInDates(String since, String used);

  /// No description provided for @accountSignInAddress.
  ///
  /// In en, this message translates to:
  /// **'From {address}'**
  String accountSignInAddress(String address);

  /// No description provided for @accountEnd.
  ///
  /// In en, this message translates to:
  /// **'End this sign-in'**
  String get accountEnd;

  /// No description provided for @accountEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End this sign-in?'**
  String get accountEndTitle;

  /// No description provided for @accountEndText.
  ///
  /// In en, this message translates to:
  /// **'That app is signed out within the hour and asks for the password next time. Nothing is deleted.'**
  String get accountEndText;

  /// No description provided for @accountEndOldTitle.
  ///
  /// In en, this message translates to:
  /// **'End the sign-ins not used for 90 days?'**
  String get accountEndOldTitle;

  /// No description provided for @accountEndOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere else'**
  String get accountEndOthers;

  /// No description provided for @accountEndOthersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere else?'**
  String get accountEndOthersTitle;

  /// No description provided for @accountEndOthersText.
  ///
  /// In en, this message translates to:
  /// **'Every other ZT app, on this phone and on others, is signed out within the hour and asks for the password next time. Nothing is deleted.'**
  String get accountEndOthersText;

  /// No description provided for @accountEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get accountEndConfirm;

  /// No description provided for @accountEndOthersConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountEndOthersConfirm;

  /// No description provided for @accountCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountCancel;

  /// No description provided for @accountEnded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One sign-in ended.} other{{count} sign-ins ended.}}'**
  String accountEnded(int count);

  /// No description provided for @accountEndedOthers.
  ///
  /// In en, this message translates to:
  /// **'Signed out everywhere else.'**
  String get accountEndedOthers;

  /// No description provided for @accountEndFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work: {error}'**
  String accountEndFailed(String error);

  /// No description provided for @accountDataTitle.
  ///
  /// In en, this message translates to:
  /// **'On the server'**
  String get accountDataTitle;

  /// No description provided for @accountDataIntro.
  ///
  /// In en, this message translates to:
  /// **'Sealed with the account\'s key on the phone before it leaves: the server keeps it but can\'t read it. In all, {size}.'**
  String accountDataIntro(String size);

  /// No description provided for @accountDataNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is kept on the server yet.'**
  String get accountDataNone;

  /// No description provided for @accountItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One item} other{{count} items}}'**
  String accountItems(int count);

  /// No description provided for @accountFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{one file} other{{count} files}}'**
  String accountFiles(int count);

  /// No description provided for @accountLastChange.
  ///
  /// In en, this message translates to:
  /// **'Last change {date}'**
  String accountLastChange(String date);

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Download the data, or delete the account, in Settings'**
  String get accountSettings;

  /// No description provided for @accountShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get accountShareTitle;

  /// No description provided for @accountShareNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is shared.'**
  String get accountShareNone;

  /// No description provided for @accountSpaceAdmin.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Run by this account, nobody else in it yet} other{Run by this account, {count} people in it}}'**
  String accountSpaceAdmin(int count);

  /// No description provided for @accountSpaceMember.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only this account in it} other{{count} people in it}}'**
  String accountSpaceMember(int count);

  /// No description provided for @accountInviteOpen.
  ///
  /// In en, this message translates to:
  /// **'Invite link, works until {date}'**
  String accountInviteOpen(String date);

  /// No description provided for @accountInviteAnswered.
  ///
  /// In en, this message translates to:
  /// **'Invite answered, waiting to be let in'**
  String get accountInviteAnswered;

  /// No description provided for @accountLocation.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The last place is shared with one Family circle} other{The last place is shared with {count} Family circles}}'**
  String accountLocation(int count);

  /// No description provided for @accountLocationSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent {date}'**
  String accountLocationSent(String date);

  /// No description provided for @accountPublicTitle.
  ///
  /// In en, this message translates to:
  /// **'Links anyone can open'**
  String get accountPublicTitle;

  /// No description provided for @accountPublicText.
  ///
  /// In en, this message translates to:
  /// **'They need no ZT account. They end by themselves, or can be stopped in their app.'**
  String get accountPublicText;

  /// No description provided for @accountTripLinks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One Family trip link, live until {date}} other{{count} Family trip links, the last live until {date}}}'**
  String accountTripLinks(int count, String date);

  /// No description provided for @accountBookingPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One Calendar booking page} other{{count} Calendar booking pages}}'**
  String accountBookingPages(int count);

  /// No description provided for @accountPolls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One open meeting poll, until {date}} other{{count} open meeting polls, the last until {date}}}'**
  String accountPolls(int count, String date);

  /// No description provided for @accountPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPasswordTitle;

  /// No description provided for @accountPrivacy.
  ///
  /// In en, this message translates to:
  /// **'This page asks the account server only for the account\'s own records, as counts, sizes and dates. Nothing about the phone or its apps is sent.'**
  String get accountPrivacy;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Over time'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'The score is noted each day the app is opened, on this phone only. The line starts from the second day.'**
  String get historyEmpty;

  /// No description provided for @historyRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}: lowest {low}, highest {high}'**
  String historyRange(String from, String to, int low, int high);

  /// No description provided for @monthTile.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get monthTile;

  /// No description provided for @monthTileSub.
  ///
  /// In en, this message translates to:
  /// **'What was fixed and what is new'**
  String get monthTileSub;

  /// No description provided for @monthNone.
  ///
  /// In en, this message translates to:
  /// **'There\'s no earlier day to compare with yet. It shows from the second day the app is opened.'**
  String get monthNone;

  /// No description provided for @monthScore.
  ///
  /// In en, this message translates to:
  /// **'Since {date} the score went from {then} to {now}.'**
  String monthScore(String date, int then, int now);

  /// No description provided for @monthScoreSame.
  ///
  /// In en, this message translates to:
  /// **'Since {date} the score stayed at {now}.'**
  String monthScoreSame(String date, int now);

  /// No description provided for @monthFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed or gone ({count})'**
  String monthFixed(int count);

  /// No description provided for @monthFixedNote.
  ///
  /// In en, this message translates to:
  /// **'This includes findings marked as fine and apps that were removed.'**
  String get monthFixedNote;

  /// No description provided for @monthAdded.
  ///
  /// In en, this message translates to:
  /// **'New ({count})'**
  String monthAdded(int count);

  /// No description provided for @monthNothingChanged.
  ///
  /// In en, this message translates to:
  /// **'No finding came or went.'**
  String get monthNothingChanged;

  /// No description provided for @monthChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No changes noticed in the apps} =1{One change noticed in the apps} other{{count} changes noticed in the apps}}'**
  String monthChanges(int count);

  /// No description provided for @monthPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Kept on this phone only, in the tracker scan\'s file. It is never put in the account.'**
  String get monthPhoneOnly;

  /// No description provided for @checkupSetting.
  ///
  /// In en, this message translates to:
  /// **'Monthly check-up reminder'**
  String get checkupSetting;

  /// No description provided for @checkupSettingSub.
  ///
  /// In en, this message translates to:
  /// **'A notification once a month, from the daily check. It says only that it\'s time.'**
  String get checkupSettingSub;

  /// No description provided for @checkupNeedsDaily.
  ///
  /// In en, this message translates to:
  /// **'Needs the daily check, under What changed.'**
  String get checkupNeedsDaily;

  /// No description provided for @checkupTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly privacy check-up'**
  String get checkupTitle;

  /// No description provided for @checkupText.
  ///
  /// In en, this message translates to:
  /// **'A few minutes: what changed this month, and what to fix next.'**
  String get checkupText;

  /// No description provided for @widgetChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {date}'**
  String widgetChecked(DateTime date);

  /// No description provided for @widgetHint.
  ///
  /// In en, this message translates to:
  /// **'A home screen widget can show this score and how many things there are to look at, never which ones. Find it in the home screen\'s widget list.'**
  String get widgetHint;

  /// No description provided for @altTitle.
  ///
  /// In en, this message translates to:
  /// **'Friendlier apps'**
  String get altTitle;

  /// No description provided for @altToolSub.
  ///
  /// In en, this message translates to:
  /// **'Other apps for the same jobs that send less about you'**
  String get altToolSub;

  /// No description provided for @altIntro.
  ///
  /// In en, this message translates to:
  /// **'Apps that do the same job as ones on this phone and send less about you. The list is inside the app and is matched on the phone: nothing is looked up or sent. Tapping one opens its website.'**
  String get altIntro;

  /// No description provided for @altNone.
  ///
  /// In en, this message translates to:
  /// **'None of the apps this list knows are on this phone, or their alternatives are already here.'**
  String get altNone;

  /// No description provided for @altFor.
  ///
  /// In en, this message translates to:
  /// **'Instead of {app}'**
  String altFor(String app);

  /// No description provided for @appAltTitle.
  ///
  /// In en, this message translates to:
  /// **'Friendlier alternatives'**
  String get appAltTitle;

  /// No description provided for @altZt.
  ///
  /// In en, this message translates to:
  /// **'Sealed on the phone before it syncs'**
  String get altZt;

  /// No description provided for @altOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get altOpenSource;

  /// No description provided for @altNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get altNoAccount;

  /// No description provided for @altNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get altNoAds;

  /// No description provided for @altEndToEnd.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get altEndToEnd;

  /// No description provided for @altOffline.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get altOffline;

  /// No description provided for @deepTile.
  ///
  /// In en, this message translates to:
  /// **'Camera, mic and location'**
  String get deepTile;

  /// No description provided for @deepTileSetup.
  ///
  /// In en, this message translates to:
  /// **'Which app used them and when: a one-time step on a computer'**
  String get deepTileSetup;

  /// No description provided for @deepTileSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No app used them in the last 7 days} =1{1 app used them in the last 7 days} other{{count} apps used them in the last 7 days}}'**
  String deepTileSub(int count);

  /// No description provided for @deepTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera, microphone and location'**
  String get deepTitle;

  /// No description provided for @deepIntro.
  ///
  /// In en, this message translates to:
  /// **'Android\'s own record of the last time each app used these, on screen or in the background. Read on this phone and never sent.'**
  String get deepIntro;

  /// No description provided for @deepCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get deepCamera;

  /// No description provided for @deepMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get deepMicrophone;

  /// No description provided for @deepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get deepLocation;

  /// No description provided for @deepContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get deepContacts;

  /// No description provided for @deepNoneOfKind.
  ///
  /// In en, this message translates to:
  /// **'No app used this.'**
  String get deepNoneOfKind;

  /// No description provided for @deepNow.
  ///
  /// In en, this message translates to:
  /// **'In use now'**
  String get deepNow;

  /// No description provided for @deepLast.
  ///
  /// In en, this message translates to:
  /// **'Last used {time}'**
  String deepLast(String time);

  /// No description provided for @deepRefused.
  ///
  /// In en, this message translates to:
  /// **'Android refused it {time}'**
  String deepRefused(String time);

  /// No description provided for @deepWhy.
  ///
  /// In en, this message translates to:
  /// **'Android keeps a record of which app last used the camera, microphone, location or contacts, and when. It lets an app read that record only after a one-time step on a computer.'**
  String get deepWhy;

  /// No description provided for @deepStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'The step on a computer'**
  String get deepStepsTitle;

  /// No description provided for @deepStep1.
  ///
  /// In en, this message translates to:
  /// **'Install Android\'s platform tools (adb) on the computer.'**
  String get deepStep1;

  /// No description provided for @deepStep2.
  ///
  /// In en, this message translates to:
  /// **'On the phone, switch on USB debugging under Developer options, and connect it to the computer with a cable.'**
  String get deepStep2;

  /// No description provided for @deepStep3.
  ///
  /// In en, this message translates to:
  /// **'On the computer, run this once:'**
  String get deepStep3;

  /// No description provided for @deepStep4.
  ///
  /// In en, this message translates to:
  /// **'Switch USB debugging off again. The step stays until the app is removed.'**
  String get deepStep4;

  /// No description provided for @deepCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get deepCopy;

  /// No description provided for @deepCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get deepCopied;

  /// No description provided for @deepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get deepCheck;

  /// No description provided for @deepGrantedNoRecord.
  ///
  /// In en, this message translates to:
  /// **'The step was done, but Android gave no record on this phone.'**
  String get deepGrantedNoRecord;

  /// No description provided for @deepNoComputerTitle.
  ///
  /// In en, this message translates to:
  /// **'Without a computer'**
  String get deepNoComputerTitle;

  /// No description provided for @deepNoComputer.
  ///
  /// In en, this message translates to:
  /// **'Android\'s own Privacy dashboard, under Privacy in Settings, shows the last 24 hours.'**
  String get deepNoComputer;

  /// No description provided for @deepOpenPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Open privacy settings'**
  String get deepOpenPrivacy;

  /// No description provided for @closeTitle.
  ///
  /// In en, this message translates to:
  /// **'Old accounts'**
  String get closeTitle;

  /// No description provided for @closeToolSub.
  ///
  /// In en, this message translates to:
  /// **'Close an account, or ask a service for a copy of your data or to delete it'**
  String get closeToolSub;

  /// No description provided for @closeIntro.
  ///
  /// In en, this message translates to:
  /// **'Where and how to close an account, from JustDeleteMe\'s list inside the app, and letters that ask a service for your data or to delete it. Searched on the phone; nothing is looked up.'**
  String get closeIntro;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a service'**
  String get closeSearch;

  /// No description provided for @closeWatched.
  ///
  /// In en, this message translates to:
  /// **'From Breach watch'**
  String get closeWatched;

  /// No description provided for @closeWatchedNone.
  ///
  /// In en, this message translates to:
  /// **'Services added in Breach watch show here.'**
  String get closeWatchedNone;

  /// No description provided for @closeNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not in the list'**
  String get closeNotListed;

  /// No description provided for @closeNoResults.
  ///
  /// In en, this message translates to:
  /// **'No service by that name in the list.'**
  String get closeNoResults;

  /// No description provided for @closeWriteTo.
  ///
  /// In en, this message translates to:
  /// **'Write a letter to {service}'**
  String closeWriteTo(String service);

  /// No description provided for @closeCredit.
  ///
  /// In en, this message translates to:
  /// **'Account list: JustDeleteMe, MIT licence.'**
  String get closeCredit;

  /// No description provided for @closeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy: a simple way to close it'**
  String get closeEasy;

  /// No description provided for @closeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium: some extra steps'**
  String get closeMedium;

  /// No description provided for @closeHard.
  ///
  /// In en, this message translates to:
  /// **'Hard: has to be asked for, often by email or phone'**
  String get closeHard;

  /// No description provided for @closeLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited: only some of it can be deleted'**
  String get closeLimited;

  /// No description provided for @closeImpossible.
  ///
  /// In en, this message translates to:
  /// **'Cannot be closed, says the list'**
  String get closeImpossible;

  /// No description provided for @closeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known how hard'**
  String get closeUnknown;

  /// No description provided for @closeNotes.
  ///
  /// In en, this message translates to:
  /// **'How, from the list'**
  String get closeNotes;

  /// No description provided for @closeNotesEnglish.
  ///
  /// In en, this message translates to:
  /// **'The list\'s notes are in English.'**
  String get closeNotesEnglish;

  /// No description provided for @closeOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the page for closing it'**
  String get closeOpenPage;

  /// No description provided for @closeLetter.
  ///
  /// In en, this message translates to:
  /// **'Write a letter'**
  String get closeLetter;

  /// No description provided for @letterTitle.
  ///
  /// In en, this message translates to:
  /// **'Letter to {service}'**
  String letterTitle(String service);

  /// No description provided for @letterKindCopy.
  ///
  /// In en, this message translates to:
  /// **'A copy of my data'**
  String get letterKindCopy;

  /// No description provided for @letterKindDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my account and data'**
  String get letterKindDelete;

  /// No description provided for @letterLawGdpr.
  ///
  /// In en, this message translates to:
  /// **'GDPR (Europe)'**
  String get letterLawGdpr;

  /// No description provided for @letterLawIsrael.
  ///
  /// In en, this message translates to:
  /// **'Israeli law'**
  String get letterLawIsrael;

  /// No description provided for @letterLawNone.
  ///
  /// In en, this message translates to:
  /// **'No law'**
  String get letterLawNone;

  /// No description provided for @letterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Letter in'**
  String get letterLanguage;

  /// No description provided for @letterEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get letterEnglish;

  /// No description provided for @letterHebrew.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get letterHebrew;

  /// No description provided for @letterName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get letterName;

  /// No description provided for @letterAccount.
  ///
  /// In en, this message translates to:
  /// **'Email or user name of that account'**
  String get letterAccount;

  /// No description provided for @letterGdprNote.
  ///
  /// In en, this message translates to:
  /// **'The GDPR covers services in Europe and any service that offers itself to people there. It gives one month to answer, which a service may stretch by two more months for a hard request.'**
  String get letterGdprNote;

  /// No description provided for @letterIsraelNote.
  ///
  /// In en, this message translates to:
  /// **'Israel\'s Protection of Privacy Law gives a right to inspect the information a database holds about you, and to have it taken out of direct mailing databases. Keep the date the letter was sent.'**
  String get letterIsraelNote;

  /// No description provided for @letterNotAdvice.
  ///
  /// In en, this message translates to:
  /// **'A starting point, not legal advice. The letter is written on the phone; nothing is sent until you send it.'**
  String get letterNotAdvice;

  /// No description provided for @letterCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get letterCopy;

  /// No description provided for @letterCopied.
  ///
  /// In en, this message translates to:
  /// **'Letter copied.'**
  String get letterCopied;

  /// No description provided for @letterShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get letterShare;

  /// No description provided for @letterEmail.
  ///
  /// In en, this message translates to:
  /// **'Email {address}'**
  String letterEmail(String address);

  /// No description provided for @accountAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'ZT apps on this phone'**
  String get accountAppsTitle;

  /// No description provided for @accountAppsIntro.
  ///
  /// In en, this message translates to:
  /// **'How each ZT app locks on this phone. An app tells only this, and only to apps signed with the same key.'**
  String get accountAppsIntro;

  /// No description provided for @accountAppsNone.
  ///
  /// In en, this message translates to:
  /// **'No other ZT apps on this phone.'**
  String get accountAppsNone;

  /// No description provided for @protectLocksNow.
  ///
  /// In en, this message translates to:
  /// **'Locks as soon as it leaves the screen'**
  String get protectLocksNow;

  /// No description provided for @protectLocksAfter.
  ///
  /// In en, this message translates to:
  /// **'Locks after {minutes} min'**
  String protectLocksAfter(int minutes);

  /// No description provided for @protectNeverLocks.
  ///
  /// In en, this message translates to:
  /// **'Never locks on its own'**
  String get protectNeverLocks;

  /// No description provided for @protectStaysUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Stays unlocked even after closing'**
  String get protectStaysUnlocked;

  /// No description provided for @protectBiometric.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock on'**
  String get protectBiometric;

  /// No description provided for @protectScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots allowed'**
  String get protectScreenshots;

  /// No description provided for @protectLocal.
  ///
  /// In en, this message translates to:
  /// **'Used without an account'**
  String get protectLocal;

  /// No description provided for @protectNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Open it once to see how it locks'**
  String get protectNotOpened;

  /// No description provided for @protectUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update it to see how it locks'**
  String get protectUpdate;

  /// No description provided for @protectOtherKey.
  ///
  /// In en, this message translates to:
  /// **'A test build signed with another key, so it does not tell'**
  String get protectOtherKey;

  /// No description provided for @protectNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'It did not answer'**
  String get protectNoAnswer;

  /// No description provided for @protectWeakHint.
  ///
  /// In en, this message translates to:
  /// **'To lock it sooner or hide it from screenshots: open it, then Settings.'**
  String get protectWeakHint;

  /// No description provided for @fixLaterButton.
  ///
  /// In en, this message translates to:
  /// **'Fix later in ZT Tasks'**
  String get fixLaterButton;

  /// No description provided for @fixLaterHint.
  ///
  /// In en, this message translates to:
  /// **'ZT Tasks opens with this filled in, due in a week. Nothing is saved until Save there.'**
  String get fixLaterHint;

  /// No description provided for @fixLaterNotes.
  ///
  /// In en, this message translates to:
  /// **'From ZT Privacy: open this finding there to go straight to the setting.'**
  String get fixLaterNotes;

  /// No description provided for @tasksNotOpened.
  ///
  /// In en, this message translates to:
  /// **'ZT Tasks didn\'t open.'**
  String get tasksNotOpened;

  /// No description provided for @letterRemindButton.
  ///
  /// In en, this message translates to:
  /// **'Remind me in ZT Tasks'**
  String get letterRemindButton;

  /// No description provided for @letterRemindHintGdpr.
  ///
  /// In en, this message translates to:
  /// **'For after sending: a task to check for the answer, due one month from today.'**
  String get letterRemindHintGdpr;

  /// No description provided for @letterRemindHintOther.
  ///
  /// In en, this message translates to:
  /// **'For after sending: a task to check for the answer, due in 30 days.'**
  String get letterRemindHintOther;

  /// No description provided for @letterReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Check {service}\'s answer'**
  String letterReminderTitle(String service);

  /// No description provided for @letterReminderNotesCopy.
  ///
  /// In en, this message translates to:
  /// **'A request for a copy of my data was sent to {service}. If no answer has come, write again.'**
  String letterReminderNotesCopy(String service);

  /// No description provided for @letterReminderNotesDelete.
  ///
  /// In en, this message translates to:
  /// **'A request to delete my data was sent to {service}. If it hasn\'t been done, write again.'**
  String letterReminderNotesDelete(String service);
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'he':
      return AppL10nHe();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
