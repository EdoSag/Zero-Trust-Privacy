// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ZT Privacy';

  @override
  String get phoneTestTitle => 'Phone test';

  @override
  String buildLabel(String build) {
    return 'Build $build';
  }

  @override
  String get intro =>
      'This test checks what this phone lets ZT Privacy read. What it reads stays on the phone unless you share it yourself. Run the steps, then send the summary.';

  @override
  String get stepReadTitle => '1. Read the phone';

  @override
  String get stepReadBody =>
      'Lists the installed apps with their permissions, who holds special access, and the settings a privacy check looks at.';

  @override
  String get readButton => 'Read the phone';

  @override
  String get readAgainButton => 'Read again';

  @override
  String get reading => 'Reading…';

  @override
  String appsLine(int total, int user) {
    return '$total apps, $user of them yours';
  }

  @override
  String settingsLine(int ok, int total) {
    return 'Settings read: $ok of $total';
  }

  @override
  String accessListsLine(int ok, int total) {
    return 'Special access lists read: $ok of $total';
  }

  @override
  String networkOffLine(int count) {
    return 'Apps with the network switched off: $count';
  }

  @override
  String stepFailed(String error) {
    return 'This step failed: $error';
  }

  @override
  String get stepUsageTitle => '2. Usage access (optional)';

  @override
  String get stepUsageBody =>
      'Shows when each app was last used and how much data it moved. Switch on ZT Privacy in the list, then come back.';

  @override
  String usageOn(int count) {
    return 'Usage access is on. Apps with a last-used time: $count';
  }

  @override
  String get usageOff => 'Usage access is off.';

  @override
  String get openUsageAccess => 'Open Usage access';

  @override
  String get checkAgain => 'Check again';

  @override
  String get stepDeepTitle => '3. Deep mode (optional, needs a computer)';

  @override
  String get stepDeepBody =>
      'Android hides which app used the camera, microphone or location. A computer can unlock it once. Connect the phone with USB debugging on, run this command, then switch USB debugging off again.';

  @override
  String get copyCommand => 'Copy the command';

  @override
  String get copied => 'Copied';

  @override
  String get deepNotGranted => 'Not unlocked yet.';

  @override
  String deepGrantedWorks(int count) {
    return 'Unlocked, and the history can be read: $count rows.';
  }

  @override
  String get deepGrantedBlocked =>
      'Unlocked, but Android still refused the history. The summary has the details.';

  @override
  String get stepScanTitle => '4. Tracker scan';

  @override
  String get stepScanBody =>
      'Reads the class names inside each of your apps and looks for well-known tracking and advertising kits. This measures how long a full scan takes.';

  @override
  String get scanNeedsApps => 'Read the phone first.';

  @override
  String get startScan => 'Start the scan';

  @override
  String get stopScan => 'Stop';

  @override
  String scanProgress(int done, int total, String seconds) {
    return '$done of $total apps, $seconds s';
  }

  @override
  String scanDone(int done, String seconds, int withKits) {
    return 'Done: $done apps in $seconds s. $withKits contain at least one kit.';
  }

  @override
  String scanErrors(int count) {
    return 'Apps that could not be read: $count';
  }

  @override
  String get stepScreensTitle => '5. Android\'s own screens';

  @override
  String get stepScreensBody =>
      'Checks which system screens ZT Privacy may open for you. Tap each one, then come back.';

  @override
  String get screenPrivacyDashboard => 'Privacy dashboard';

  @override
  String get screenPermissionManager => 'Permission manager';

  @override
  String get screenPrivacy => 'Privacy settings';

  @override
  String get screenAppDetails => 'This app\'s settings';

  @override
  String get screenOpened => 'opened';

  @override
  String get screenRefused => 'refused';

  @override
  String get stepSendTitle => '6. Send the results';

  @override
  String get stepSendBody =>
      'The summary holds counts only and names no app. The full report adds a line for each of your apps, so share it only if you are comfortable with that.';

  @override
  String get shareSummary => 'Share the summary';

  @override
  String get copySummary => 'Copy the summary';

  @override
  String get saveFull => 'Save the full report to Downloads';

  @override
  String savedFull(String name) {
    return 'Saved to Downloads as $name';
  }

  @override
  String actionFailed(String error) {
    return 'That did not work: $error';
  }

  @override
  String stepsMissing(String steps) {
    return 'Not run yet: step $steps. The summary is more useful with them.';
  }

  @override
  String get nothingYet => 'Nothing to send yet. Run step 1 first.';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get refreshTooltip => 'Read the phone again';

  @override
  String get scoreTitle => 'Privacy score';

  @override
  String get scoreOutOf => 'of 100';

  @override
  String get scoreAllGood => 'Nothing to fix. Well kept.';

  @override
  String scoreToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to look at',
      one: '1 thing to look at',
    );
    return '$_temp0';
  }

  @override
  String get scoreExplain => 'How the score is counted';

  @override
  String get phoneOnlyNote =>
      'What ZT Privacy reads about this phone stays on this phone.';

  @override
  String get fixNext => 'Fix next';

  @override
  String get allFindings => 'Everything to look at';

  @override
  String seeAll(int count) {
    return 'See all $count';
  }

  @override
  String get appsTile => 'Apps and permissions';

  @override
  String appsTileSub(int apps, int findings) {
    return '$apps apps, $findings to look at';
  }

  @override
  String get checklistTile => 'Device checklist';

  @override
  String checklistTileSub(int attention, int manual) {
    return '$attention to fix, $manual to check yourself';
  }

  @override
  String get usageCardTitle => 'See which apps you no longer use';

  @override
  String get usageCardBody =>
      'Switch on Usage access for ZT Privacy, and it can point out apps you have not opened for 90 days that still hold permissions or still send and receive data. This stays on the phone.';

  @override
  String get usageCardButton => 'Open Usage access';

  @override
  String readFailed(String error) {
    return 'The phone could not be read: $error';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String partsFailed(String parts) {
    return 'Some parts could not be read, so they are left out: $parts';
  }

  @override
  String get openSetting => 'Open the setting';

  @override
  String get openAppSettings => 'Open the app\'s settings';

  @override
  String openFailed(String error) {
    return 'That screen did not open: $error';
  }

  @override
  String get acceptButton => 'I\'m fine with this';

  @override
  String get unacceptButton => 'Count it again';

  @override
  String findingCosts(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Takes $points points off the score',
      one: 'Takes 1 point off the score',
    );
    return '$_temp0';
  }

  @override
  String get findingAccepted => 'You are fine with this, so it does not count.';

  @override
  String saveFailed(String error) {
    return 'That could not be saved: $error';
  }

  @override
  String get scoreIntro =>
      'The score starts at 100. Each thing found takes points off, up to a limit for each kind. Things you are fine with cost nothing.';

  @override
  String scoreLine(int open, int points) {
    return '$open found, $points off';
  }

  @override
  String scoreLineAccepted(int count) {
    return '$count you are fine with';
  }

  @override
  String get scoreNoLines => 'Nothing was found, so nothing is taken off.';

  @override
  String get tabByPermission => 'By permission';

  @override
  String get tabByApp => 'By app';

  @override
  String get searchApps => 'Search apps';

  @override
  String get showSystem => 'Show system apps';

  @override
  String get sectionPermissions => 'Permissions';

  @override
  String get sectionSpecial => 'Special access';

  @override
  String heldBy(int holding, int asking) {
    return 'Held by $holding, asked for by $asking';
  }

  @override
  String heldByOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
      zero: 'No app',
    );
    return '$_temp0';
  }

  @override
  String get noAppHolds => 'No app of yours holds this.';

  @override
  String get noAppsMatch => 'No app matches.';

  @override
  String appToLookAt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to look at',
      one: '1 to look at',
    );
    return '$_temp0';
  }

  @override
  String get appSystem => 'Part of the system';

  @override
  String appInstalledFrom(String installer) {
    return 'Installed by $installer';
  }

  @override
  String get appInstalledFromUnknown => 'Android does not say who installed it';

  @override
  String appBuiltFor(String version) {
    return 'Built for Android $version';
  }

  @override
  String appInstalledOn(String date) {
    return 'Installed $date';
  }

  @override
  String appUpdatedOn(String date) {
    return 'Last updated $date';
  }

  @override
  String appLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String get appNotUsed => 'Not used in the last 90 days';

  @override
  String get appHoldsTitle => 'What it holds';

  @override
  String get appHoldsNothing => 'None of the permissions ZT Privacy watches.';

  @override
  String get appFindingsTitle => 'To look at';

  @override
  String get appNoFindings => 'Nothing to point out.';

  @override
  String get checksRead => 'Read from the phone';

  @override
  String get checksManual => 'To check yourself';

  @override
  String get checksManualHint =>
      'Android does not let an app read these. Open the setting, look, and tick it off.';

  @override
  String get checksGraphene => 'GrapheneOS';

  @override
  String get stateUnknown => 'Android does not say';

  @override
  String get valueOn => 'On';

  @override
  String get valueOff => 'Off';

  @override
  String get stateGood => 'Good';

  @override
  String get stateAttention => 'Worth changing';

  @override
  String get markChecked => 'I checked this';

  @override
  String get settingsPhoneTest => 'Phone test';

  @override
  String get settingsPhoneTestHint =>
      'What Android lets ZT Privacy read on this phone';

  @override
  String get permLocationPrecise => 'Location, precise';

  @override
  String get permLocationApprox => 'Location, approximate';

  @override
  String get permLocationAlways => 'Location, all the time';

  @override
  String get permCamera => 'Camera';

  @override
  String get permMicrophone => 'Microphone';

  @override
  String get permContacts => 'Contacts';

  @override
  String get permCalendar => 'Calendar';

  @override
  String get permSms => 'Text messages';

  @override
  String get permCallLog => 'Call log';

  @override
  String get permPhoneState => 'Phone number and call state';

  @override
  String get permPhotos => 'Photos and videos';

  @override
  String get permFilesOld => 'Files (the old way)';

  @override
  String get permNearby => 'Nearby devices';

  @override
  String get permBodySensors => 'Body sensors';

  @override
  String get permActivity => 'Physical activity';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get ruleNoScreenLock => 'Screen lock';

  @override
  String get findingNoScreenLock => 'The phone has no screen lock';

  @override
  String get whyNoScreenLock =>
      'Anyone who picks up the phone can open everything on it. Set a PIN or a password.';

  @override
  String get ruleOldSecurityPatch => 'Security updates';

  @override
  String findingOldSecurityPatch(String date) {
    return 'Last security update: $date';
  }

  @override
  String get whyOldSecurityPatch =>
      'Security updates close holes that are already known. More than 90 days without one is a long time. Check for a system update. If none is offered, the phone may no longer get them.';

  @override
  String get ruleUsbDebugging => 'USB debugging';

  @override
  String get findingUsbDebugging => 'USB debugging is on';

  @override
  String get whyUsbDebugging =>
      'With USB debugging on, a computer the phone is plugged into can read and change almost everything, once you allow it. Switch it off when you are not using it.';

  @override
  String get ruleWirelessDebugging => 'Wireless debugging';

  @override
  String get findingWirelessDebugging => 'Wireless debugging is on';

  @override
  String get whyWirelessDebugging =>
      'With wireless debugging on, a paired computer on the same Wi-Fi can read and change almost everything on the phone. Switch it off when you are not using it.';

  @override
  String get ruleDeveloperOptions => 'Developer options';

  @override
  String get findingDeveloperOptions => 'Developer options are on';

  @override
  String get whyDeveloperOptions =>
      'Developer options hold switches that weaken the phone\'s protections. If you are not using them, switch them off.';

  @override
  String get ruleLockScreenContent => 'Messages on the lock screen';

  @override
  String get findingLockScreenContent =>
      'Message text shows on the lock screen';

  @override
  String get whyLockScreenContent =>
      'Anyone who sees the locked phone can read your messages and sign-in codes as they arrive. Choose to hide sensitive content on the lock screen.';

  @override
  String get ruleWifiScanning => 'Wi-Fi scanning';

  @override
  String get findingWifiScanning => 'Wi-Fi scanning stays on when Wi-Fi is off';

  @override
  String get whyWifiScanning =>
      'Apps and services can look for Wi-Fi networks even when Wi-Fi is switched off, which can be used to work out where you are.';

  @override
  String get ruleBluetoothScanning => 'Bluetooth scanning';

  @override
  String get findingBluetoothScanning =>
      'Bluetooth scanning stays on when Bluetooth is off';

  @override
  String get whyBluetoothScanning =>
      'Apps and services can look for Bluetooth devices even when Bluetooth is switched off, which can be used to work out where you are.';

  @override
  String get ruleAccessibility => 'Accessibility services';

  @override
  String findingAccessibility(String app) {
    return '$app can read and control the screen';
  }

  @override
  String get whyAccessibility =>
      'An accessibility service can read everything on the screen, including passwords and messages, and tap for you. Keep it only for apps you trust completely, such as a password manager or a screen reader you use.';

  @override
  String get ruleDeviceAdmin => 'Device admin apps';

  @override
  String findingDeviceAdmin(String app) {
    return '$app is a device admin';
  }

  @override
  String get whyDeviceAdmin =>
      'A device admin can change the screen lock rules, lock the phone or erase it, and is harder to uninstall. Keep it only for an app you chose for that job.';

  @override
  String get ruleNotificationAccess => 'Notification access';

  @override
  String findingNotificationAccess(String app) {
    return '$app can read all notifications';
  }

  @override
  String get whyNotificationAccess =>
      'This app can read every notification, including messages and sign-in codes, and dismiss them. Keep it only for apps that need it, such as a watch or a car connection.';

  @override
  String get ruleBackgroundLocation => 'Location all the time';

  @override
  String findingBackgroundLocation(String app) {
    return '$app can see your location all the time';
  }

  @override
  String get whyBackgroundLocation =>
      'This app can see where you are even when you are not using it. Most apps work with \"Only while using the app\".';

  @override
  String get ruleSms => 'Text messages';

  @override
  String findingSms(String app) {
    return '$app can read your text messages';
  }

  @override
  String get whySms =>
      'Text messages often carry sign-in codes. Only your messaging app needs to read them.';

  @override
  String get ruleCallLog => 'Call log';

  @override
  String findingCallLog(String app) {
    return '$app can read your call log';
  }

  @override
  String get whyCallLog =>
      'The call log shows who you speak to and when. Only your phone app needs it.';

  @override
  String get ruleAllFiles => 'All files access';

  @override
  String findingAllFiles(String app) {
    return '$app can read all your files';
  }

  @override
  String get whyAllFiles =>
      'This app can read and change every file in shared storage: photos, downloads, documents. A file manager needs it; most apps do not.';

  @override
  String get ruleOverlay => 'Display over other apps';

  @override
  String findingOverlay(String app) {
    return '$app can draw over other apps';
  }

  @override
  String get whyOverlay =>
      'This app can draw on top of other apps. That can be used to cover what you see or to trick you into tapping.';

  @override
  String get ruleInstallsApps => 'Installing other apps';

  @override
  String findingInstallsApps(String app) {
    return '$app can install other apps';
  }

  @override
  String get whyInstallsApps =>
      'This app can ask to install other apps from outside your app store. Keep it for the store or browser you install from.';

  @override
  String get ruleUsageAccess => 'Usage access';

  @override
  String findingUsageAccess(String app) {
    return '$app can see which apps you use';
  }

  @override
  String get whyUsageAccess =>
      'This app can see which apps you use, when and for how long.';

  @override
  String get ruleOldTarget => 'Built for an old Android';

  @override
  String findingOldTarget(String app, String version) {
    return '$app was built for Android $version';
  }

  @override
  String get whyOldTarget =>
      'Apps built for Android 10 or older skip protections added since, such as limits on reading files and the automatic removal of unused permissions.';

  @override
  String get ruleNotUpdated => 'Not updated for two years';

  @override
  String findingNotUpdated(String app, int years) {
    return '$app has not been updated for over $years years';
  }

  @override
  String get whyNotUpdated =>
      'An app with no updates for two years is probably no longer looked after, so known problems in it stay open.';

  @override
  String get ruleUnused => 'Unused apps with permissions';

  @override
  String findingUnused(String app) {
    return '$app has not been used for 90 days';
  }

  @override
  String get whyUnused =>
      'You have not opened this app for 90 days, and it still holds permissions. Remove it, or take the permissions away.';

  @override
  String get ruleHiddenApp => 'Apps with no icon and strong access';

  @override
  String findingHiddenApp(String app, String access) {
    return '$app has no icon to open it and holds: $access';
  }

  @override
  String get whyHiddenApp =>
      'This app cannot be opened from the app list, so it is easy to forget that it is on the phone, and it holds access that tells it a lot about you. Some apps are like this for a good reason: a part of another app, or a service you set up yourself. If you do not know what it is or who put it there, open it in Settings, then remove it or take the access away. An app that switched its own icon off can still show one in the app list, but that icon opens Settings and not the app.';

  @override
  String get hiddenAccessibility => 'accessibility service';

  @override
  String get hiddenDeviceAdmin => 'device admin';

  @override
  String get hiddenNotificationAccess => 'notification access';

  @override
  String get hiddenLocation => 'location';

  @override
  String get hiddenMicrophone => 'microphone';

  @override
  String get hiddenCamera => 'camera';

  @override
  String get hiddenSms => 'text messages';

  @override
  String get hiddenCallLog => 'call log';

  @override
  String get ruleQuietData => 'Unopened apps that still use data';

  @override
  String findingQuietData(String app, String amount) {
    return '$app was not opened for 90 days and still sent and received $amount';
  }

  @override
  String findingQuietDataAtLeast(String app, String amount) {
    return '$app was not opened for 90 days and still sent and received at least $amount';
  }

  @override
  String get whyQuietData =>
      'You have not opened this app for 90 days, yet in that time it sent or received data over Wi-Fi or mobile data. Android does not say what was sent or to whom. Some apps do their work without being opened, such as a widget, a backup or an app that syncs a watch. If you no longer use this one, remove it. If you want to keep it, its page in Settings shows its data use and lets you switch off background data.';

  @override
  String get appNoIcon => 'Has no icon of its own in the app list';

  @override
  String appDataUsed(String amount) {
    return 'Sent and received $amount in the last 90 days';
  }

  @override
  String appDataUsedAtLeast(String amount) {
    return 'Sent and received at least $amount in the last 90 days. Android gave only part of the count.';
  }

  @override
  String get appNoDataUsed =>
      'Android counted no data for it in the last 90 days';

  @override
  String get checkScreenLock => 'Screen lock';

  @override
  String get checkEncryption => 'Storage encryption';

  @override
  String get checkWhyEncryption =>
      'Everything stored on the phone is encrypted, and opens only with your screen lock.';

  @override
  String get checkSecurityPatch => 'Security update';

  @override
  String get checkUsbDebugging => 'USB debugging';

  @override
  String get checkWirelessDebugging => 'Wireless debugging';

  @override
  String get checkDeveloperOptions => 'Developer options';

  @override
  String get checkLockScreenContent => 'Message text on the lock screen';

  @override
  String get checkWifiScanning => 'Wi-Fi scanning while Wi-Fi is off';

  @override
  String get checkBluetoothScanning =>
      'Bluetooth scanning while Bluetooth is off';

  @override
  String get checkPrivateDns => 'Private DNS';

  @override
  String get checkWhyPrivateDns =>
      'Private DNS hides the names of the sites you look up from the network you are on, and can block trackers if you pick a filtering service.';

  @override
  String get checkVpn => 'VPN';

  @override
  String get checkWhyVpn =>
      'A VPN hides what you do from the network you are on, and your address from the sites you visit. It moves that trust to the VPN provider.';

  @override
  String get checkAdvancedProtection => 'Advanced Protection';

  @override
  String get checkWhyAdvancedProtection =>
      'Android\'s Advanced Protection switches on its strongest safeguards at once. Worth it if you are at higher risk.';

  @override
  String get checkAlwaysOnVpn =>
      'VPN always on, with nothing allowed outside it';

  @override
  String get checkWhyAlwaysOnVpn =>
      'With \"Always-on VPN\" and \"Block connections without VPN\", nothing leaves the phone outside the VPN, not even for a moment while it reconnects. Android does not let apps read this setting.';

  @override
  String get checkAdvertisingId => 'Advertising ID deleted';

  @override
  String get checkWhyAdvertisingId =>
      'The advertising ID lets apps link what you do across them. Delete it under Settings, Privacy, Ads.';

  @override
  String get checkAutoReboot => 'Auto reboot';

  @override
  String get checkWhyAutoReboot =>
      'GrapheneOS can restart the phone when it has not been unlocked for a while, which puts your data back at rest, fully encrypted. Look under Settings, Security & privacy, Exploit protection.';

  @override
  String get checkUsbPort => 'USB-C port closed while the phone is locked';

  @override
  String get checkWhyUsbPort =>
      'GrapheneOS can refuse new USB connections while the phone is locked. Look under Settings, Security & privacy, Exploit protection.';

  @override
  String get checkWifiAutoOff => 'Wi-Fi switches itself off when not connected';

  @override
  String get checkWhyWifiAutoOff =>
      'GrapheneOS can switch Wi-Fi off after it has had no connection for a while. Look under Settings, Network & internet, Internet, Network preferences.';

  @override
  String get checkBluetoothAutoOff =>
      'Bluetooth switches itself off when not connected';

  @override
  String get checkWhyBluetoothAutoOff =>
      'GrapheneOS can switch Bluetooth off after it has had no connection for a while. Look under Settings, Connected devices, Connection preferences, Bluetooth.';

  @override
  String get checkPinScrambling => 'Scrambled PIN keypad';

  @override
  String get checkWhyPinScrambling =>
      'A keypad with the digits in a new order each time stops someone learning your PIN from where you tap. Look under Settings, Security & privacy, Device unlock.';

  @override
  String get checkDuressPin => 'Duress PIN';

  @override
  String get checkWhyDuressPin =>
      'A second PIN that erases the phone when it is entered. Look under Settings, Security & privacy, Device unlock.';

  @override
  String get checkNetworkSensors => 'Network and Sensors permissions reviewed';

  @override
  String get checkWhyNetworkSensors =>
      'On GrapheneOS every app has a Network and a Sensors permission that you can switch off. Go through your apps and take them away where an app has no need for them.';

  @override
  String findingCostsEach(int points, int cap) {
    return 'Each one takes $points off the score, and all of this kind together $cap at most.';
  }

  @override
  String get acceptedHeading => 'You are fine with these';

  @override
  String get nothingToLookAt => 'Nothing to look at here.';

  @override
  String get aboutThisApp => 'About this app';

  @override
  String get readingPhone => 'Reading the phone…';

  @override
  String get lastUsedNeedsAccess =>
      'Switch on Usage access to see when it was last used';

  @override
  String get lastUsedUnknown => 'Android did not say when it was last used';

  @override
  String get holdersTitle => 'Apps that hold this';

  @override
  String get trackersTile => 'Trackers';

  @override
  String get trackersTileWaiting => 'Getting ready…';

  @override
  String trackersScanning(int done, int total) {
    return 'Checking apps: $done of $total';
  }

  @override
  String trackersTileSub(int count, int apps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of your $apps apps contain tracker code',
      one: '1 of your $apps apps contains tracker code',
      zero: 'No tracker code found in your $apps apps',
    );
    return '$_temp0';
  }

  @override
  String get trackersIntro =>
      'A tracker is code made to collect data about you or about how you use an app. ZT Privacy reads the names of the code inside each app on this phone and compares them with Exodus Privacy\'s list of known trackers. Nothing is sent anywhere: the list is inside this app.';

  @override
  String get trackersCaveat =>
      'This shows that the code is in the app. It does not prove that the code runs, or what it sends. Code whose names were scrambled cannot be seen.';

  @override
  String trackersCredit(int count, String date) {
    return 'Tracker list: Exodus Privacy, under the Open Database License (ODbL 1.0). $count trackers, newest entry $date.';
  }

  @override
  String get tabByTracker => 'By tracker';

  @override
  String appTrackerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code from $count trackers',
      one: 'Code from 1 tracker',
    );
    return '$_temp0';
  }

  @override
  String get appNoTrackers => 'No tracker code found';

  @override
  String get appNotChecked => 'Not checked yet';

  @override
  String get appUnreadable => 'Its code could not be read';

  @override
  String get noTrackersAnywhere => 'No tracker code was found in these apps.';

  @override
  String get noTrackersYet => 'No tracker code found so far.';

  @override
  String trackerInApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count apps',
      one: 'In 1 app',
    );
    return '$_temp0';
  }

  @override
  String get appTrackersTitle => 'Tracker code';

  @override
  String get appTrackersFound => 'Contains code from:';

  @override
  String get appTrackersNone =>
      'No code from known trackers was found in this app.';

  @override
  String get appTrackersNotChecked => 'This app has not been checked yet.';

  @override
  String get appTrackersUnreadable =>
      'ZT Privacy could not read this app\'s code.';

  @override
  String get kindAds => 'Advertising';

  @override
  String get kindAnalytics => 'Analytics';

  @override
  String get kindLocation => 'Location';

  @override
  String get kindProfiling => 'Profiling';

  @override
  String get kindIdentification => 'Identification';

  @override
  String get kindCrashReporting => 'Crash reporting';

  @override
  String get kindUnknown => 'Kind not stated';

  @override
  String get trackerAppsTitle => 'Apps that contain this code';

  @override
  String get trackerNoApps => 'No app on this list contains it now.';

  @override
  String get trackerReadMore => 'Read about it at Exodus Privacy';

  @override
  String get ruleTrackerCode => 'Tracker code with permissions';

  @override
  String findingTrackerCode(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$app contains code from $count trackers and holds sensitive permissions',
      one: '$app contains code from 1 tracker and holds sensitive permissions',
    );
    return '$_temp0';
  }

  @override
  String get whyTrackerCode =>
      'This app contains code made for advertising, analytics or the like, and it also holds a permission that tells it something about you, such as location, contacts, camera or microphone. Finding the code does not prove that it runs or what it sends. The two together are still worth a look: take away the permissions the app does not need, or look for an app without this code.';

  @override
  String get appIncomplete => 'Part of its code could not be read';

  @override
  String get appTrackersIncompleteNone =>
      'No tracker code was found in the part of this app that could be read. The rest could not be read, so it is not known whether the app is free of it.';

  @override
  String get appTrackersIncomplete =>
      'Part of this app\'s code could not be read, so there may be more.';

  @override
  String get changesTile => 'What changed';

  @override
  String changesTileNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new changes since you last looked',
      one: '1 new change since you last looked',
    );
    return '$_temp0';
  }

  @override
  String get changesTileNothingNew => 'Nothing new since you last looked';

  @override
  String get changesTileNone => 'Nothing has changed yet';

  @override
  String get changesIntro =>
      'Each time you open ZT Privacy it compares your apps with the last time. A new app that contains tracker code is listed here, and so is an update that brought tracker code or started asking for a sensitive permission, and strong access switched on for an app, such as an accessibility service or a sensitive permission it now holds. The list is kept on this phone only.';

  @override
  String get changesEmpty =>
      'Nothing has changed since ZT Privacy first looked at this phone.';

  @override
  String get changesNew => 'New';

  @override
  String changeNewApp(String app, String names) {
    return '$app was installed. It contains code from: $names';
  }

  @override
  String changeTrackersAdded(String app, String names) {
    return 'An update of $app added code from: $names';
  }

  @override
  String changeTrackersRemoved(String app, String names) {
    return 'An update of $app removed code from: $names';
  }

  @override
  String changePermissionsAdded(String app, String names) {
    return 'An update of $app started asking for: $names';
  }

  @override
  String changeAppGone(String app) {
    return '$app is no longer on this phone.';
  }

  @override
  String get breachTile => 'Breach watch';

  @override
  String get breachTileStart => 'See whether services you use were breached';

  @override
  String get breachTileNoServices => 'Pick the services you use';

  @override
  String breachTileOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count breaches to deal with',
      one: '1 breach to deal with',
    );
    return '$_temp0';
  }

  @override
  String breachTileClear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nothing to deal with in $count services',
      one: 'Nothing to deal with in 1 service',
    );
    return '$_temp0';
  }

  @override
  String get breachIntro =>
      'A breach is when a service loses its users\' data to someone who should not have it. Pick the services you use, and ZT Privacy tells you which of them were breached, what leaked and what to do about it.';

  @override
  String get breachStartExplain =>
      'For this, ZT Privacy downloads the public list of known breaches from Have I Been Pwned. It is the same list for everyone. Nothing about you or the services you pick is sent: the comparison happens on this phone.';

  @override
  String get breachDownload => 'Download the list';

  @override
  String get breachDownloading => 'Asking Have I Been Pwned…';

  @override
  String breachDownloadFailed(String reason) {
    return 'The list could not be downloaded ($reason). Check the connection and try again.';
  }

  @override
  String breachRefreshFailed(String reason, String date) {
    return 'Could not look for new breaches ($reason). This is the list of $date.';
  }

  @override
  String get breachRefresh => 'Look for new breaches';

  @override
  String get breachOpenTitle => 'To deal with';

  @override
  String get breachNoServices => 'You have not picked any services yet.';

  @override
  String get breachNothingOpen =>
      'Nothing to deal with: no known breach of your services is left open.';

  @override
  String breachLeaked(String what) {
    return 'Leaked: $what';
  }

  @override
  String get breachServicesTitle => 'Services you use';

  @override
  String breachServiceHandled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count known breaches, all dealt with',
      one: '1 known breach, dealt with',
    );
    return '$_temp0';
  }

  @override
  String get breachServiceNone => 'No known breach';

  @override
  String get breachAddServices => 'Add services';

  @override
  String get breachMoreTitle => 'Also here';

  @override
  String get passwordCheckTile => 'Check a password';

  @override
  String get passwordCheckTileSub =>
      'See whether a password shows up in known breaches';

  @override
  String breachCredit(int count, String date) {
    return 'Breach data: Have I Been Pwned, under the Creative Commons Attribution 4.0 licence. $count breaches, list of $date.';
  }

  @override
  String get breachSourceLink => 'Open haveibeenpwned.com';

  @override
  String get breachUpToDate => 'The list is up to date.';

  @override
  String get serviceBreachesTitle => 'Known breaches';

  @override
  String serviceNoBreaches(String name) {
    return 'No breach of $name is known. ZT Privacy looks for new breaches when you open it, once a day at most, and shows one here when it is added to the list.';
  }

  @override
  String get serviceHandleAll => 'I dealt with all of these';

  @override
  String get serviceRemove => 'Stop watching';

  @override
  String serviceRemoved(String name) {
    return '$name is no longer watched.';
  }

  @override
  String get breachStateOpen => 'To deal with';

  @override
  String get breachStateHandled => 'Dealt with';

  @override
  String breachHappened(String date) {
    return 'Happened: $date';
  }

  @override
  String breachAddedOn(String date) {
    return 'Known since: $date';
  }

  @override
  String breachAccounts(String count) {
    return 'Accounts in it: $count';
  }

  @override
  String get breachLeakedTitle => 'What leaked';

  @override
  String get breachUnverified =>
      'Nobody could confirm that this breach is real.';

  @override
  String get breachFabricated => 'Part of this data was made up.';

  @override
  String get breachAdviceTitle => 'What to do';

  @override
  String advicePassword(String service) {
    return 'Change your password at $service. If you used the same password anywhere else, change it there too.';
  }

  @override
  String adviceSecondStep(String service) {
    return 'Turn on a second step for signing in (two-factor) where $service offers it.';
  }

  @override
  String adviceEmail(String service) {
    return 'Expect more spam and fake emails that mention $service. Do not follow links in them.';
  }

  @override
  String get advicePhone =>
      'Expect scam calls and text messages. A caller who knows your details is not proof of who they are.';

  @override
  String get adviceMoney =>
      'Watch your bank and card statements. Ask your bank for a new card if anything looks wrong.';

  @override
  String get adviceQuestions =>
      'Change your security questions, here and wherever you gave the same answers.';

  @override
  String get adviceIdentity =>
      'Be careful with anyone who knows these details and says they are a company or an authority.';

  @override
  String adviceUnused(String service) {
    return 'If you no longer use $service, ask them to delete your account.';
  }

  @override
  String get breachAboutTitle => 'About this breach';

  @override
  String get breachEnglishOnly =>
      'The description comes from Have I Been Pwned, in English.';

  @override
  String get breachHandle => 'I dealt with this';

  @override
  String get breachUnhandle => 'Not dealt with yet';

  @override
  String get breachDisclosure => 'Open the service\'s own notice';

  @override
  String get breachSourceNote => 'Source: Have I Been Pwned';

  @override
  String get breachGone => 'This breach is no longer in the list.';

  @override
  String get pickerSearch => 'Search by name or site';

  @override
  String get pickerIntro =>
      'These are the services with a known breach. To watch a service that is not listed, type its site, for example example.com.';

  @override
  String pickerBreaches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count known breaches',
      one: '1 known breach',
    );
    return '$_temp0';
  }

  @override
  String get pickerWatching => 'Watching';

  @override
  String pickerCustom(String site) {
    return 'Watch $site';
  }

  @override
  String get pickerCustomSub =>
      'No known breach yet. You will see it here if one is added.';

  @override
  String get pickerNothing =>
      'No service with a known breach matches. Type a full site name, like example.com, to watch it anyway.';

  @override
  String pickerAdded(String name) {
    return '$name added.';
  }

  @override
  String get passwordIntro =>
      'Type a password to see whether it shows up in known breaches. A password that leaked once is among the first that anyone breaking into accounts will try.';

  @override
  String get passwordHow =>
      'The password does not leave this phone. ZT Privacy scrambles it here and sends only the first five characters of the scrambled form to Have I Been Pwned, which answers with about a thousand possible matches. The comparison happens on this phone, and nothing is kept.';

  @override
  String get passwordField => 'Password';

  @override
  String get passwordShow => 'Show the password';

  @override
  String get passwordHide => 'Hide the password';

  @override
  String get passwordCheck => 'Check';

  @override
  String passwordFound(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This password was seen $shown times in known breaches.',
      one: 'This password was seen once in known breaches.',
    );
    return '$_temp0';
  }

  @override
  String get passwordFoundAdvice =>
      'Do not use it. If you use it anywhere, change it there.';

  @override
  String get passwordNotFound => 'This password is not in the known breaches.';

  @override
  String get passwordNotFoundNote =>
      'That does not make it a strong password. Long, and different for every service, is what counts.';

  @override
  String passwordFailed(String reason) {
    return 'The check could not be done ($reason). Check the connection and try again.';
  }

  @override
  String get apkTile => 'Check an APK';

  @override
  String get apkTileSub => 'Before installing an app from outside a store';

  @override
  String get apkTitle => 'Check an APK';

  @override
  String get apkReading => 'Reading the file…';

  @override
  String get apkScanning => 'Looking for tracker code…';

  @override
  String get apkNotAnApp =>
      'This file is not an app Android can read. Only single .apk files can be checked, not bundles such as .apks or .xapk.';

  @override
  String get apkTooLarge => 'This file is too large to be an app.';

  @override
  String get apkNoPicker => 'This phone has no file picker to open.';

  @override
  String get apkUnreadable => 'The file could not be read.';

  @override
  String apkVersion(String version) {
    return 'Version $version';
  }

  @override
  String apkFile(String name, String size) {
    return 'File: $name, $size';
  }

  @override
  String get apkNotesTitle => 'What to know';

  @override
  String get apkDifferentKey =>
      'Signed with another key than the installed app';

  @override
  String apkDifferentKeyWhy(String app) {
    return 'Android will not install this file over the installed $app. It may not come from the same maker. Installing it would mean removing the installed app and its data first.';
  }

  @override
  String get apkKeyUnknown => 'The signing keys could not be compared';

  @override
  String get apkKeyUnknownWhy =>
      'Android did not give the signing key of the file or of the installed app.';

  @override
  String get apkOlder => 'Older than the installed version';

  @override
  String apkOlderWhy(String version) {
    return 'The installed version is $version. An older version can bring back problems fixed since, and installing it means removing the installed app and its data first.';
  }

  @override
  String apkBuiltFor(String version) {
    return 'Built for Android $version';
  }

  @override
  String get apkRefusedTargetWhy =>
      'New Android versions refuse to install apps built for Android 6 or older. An app this old also skips years of protections.';

  @override
  String get apkAskAccessibility => 'Can ask to be an accessibility service';

  @override
  String get apkAskNotifications => 'Can ask to read notifications';

  @override
  String get apkAskDeviceAdmin => 'Can ask to be a device admin';

  @override
  String get apkAskKeyboard => 'Can be used as a keyboard';

  @override
  String get apkAskVpn => 'Can run as a VPN';

  @override
  String get apkWhyKeyboard =>
      'A keyboard sees everything typed with it. Use one only from a maker you trust.';

  @override
  String get apkWhyVpn =>
      'A VPN app can see where all of the phone\'s internet traffic goes. Use one only from a maker you trust.';

  @override
  String get apkAccessNote =>
      'Android gives these only once they are switched on by hand in Settings.';

  @override
  String apkTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code from $count trackers',
      one: 'Code from 1 tracker',
    );
    return '$_temp0';
  }

  @override
  String get apkTrackersWhy =>
      'Kits from other companies are built into it. The list is below.';

  @override
  String get apkNewPermissions => 'Asks for more than the installed version';

  @override
  String apkNewPermissionsWhy(String names) {
    return 'New: $names';
  }

  @override
  String get apkNothingStandsOut =>
      'Nothing stands out. Still, install apps only from makers you trust.';

  @override
  String get apkInstalledTitle => 'The installed app';

  @override
  String get apkNotInstalled => 'Not installed on this phone.';

  @override
  String apkInstalledVersion(String version) {
    return 'Installed: version $version.';
  }

  @override
  String get apkIsNewer => 'This file is a newer version.';

  @override
  String get apkIsSame => 'This file is the same version.';

  @override
  String get apkIsOlder => 'This file is an older version.';

  @override
  String get apkSameKey =>
      'Signed with the same key as the installed app, so it comes from the same maker.';

  @override
  String get apkDifferentKeyShort =>
      'Signed with another key than the installed app.';

  @override
  String get apkKeyUnknownShort => 'The signing keys could not be compared.';

  @override
  String get apkNoNewPermissions =>
      'Asks for no permission the installed version does not.';

  @override
  String apkNewPermissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Asks for $count permissions the installed version does not.',
      one: 'Asks for 1 permission the installed version does not.',
    );
    return '$_temp0';
  }

  @override
  String get apkPermissionsTitle => 'Permissions it asks for';

  @override
  String get apkNoPermissions => 'It asks for no permissions.';

  @override
  String get apkNoNamedPermissions =>
      'None of the permissions ZT Privacy points out.';

  @override
  String apkAllPermissions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count by Android\'s names',
      one: '1 permission by Android\'s name',
    );
    return '$_temp0';
  }

  @override
  String get apkKeyTitle => 'Signing key';

  @override
  String get apkKeyWhy =>
      'Some makers publish this fingerprint so that it can be compared before installing.';

  @override
  String get apkKeyNotRead => 'Android did not give the file\'s signing key.';

  @override
  String get apkKeyCopy => 'Copy';

  @override
  String get apkKeyCopied => 'Fingerprint copied';

  @override
  String get apkPhoneOnly =>
      'The file was read on this phone only. Nothing was installed or sent, and the copy is deleted when this page closes.';

  @override
  String get apkHowToInstall =>
      'To install it, open the file from where it was saved.';

  @override
  String changeAccessTurnedOn(String app, String names) {
    return 'Access switched on for $app: $names';
  }

  @override
  String get accessKeyboard => 'keyboard';

  @override
  String get accessAlwaysOnVpn => 'always-on VPN';

  @override
  String get dailyCheckChannel => 'Daily check';

  @override
  String get dailyCheckTitle => 'Check every day';

  @override
  String get dailyCheckBody =>
      'Once a day, also while ZT Privacy is locked, your apps are compared with the last time, and a notification says how many changes there are, never which apps. For this, the list is sealed with a key kept on this phone instead of your account\'s key. It stays on this phone either way.';

  @override
  String get dailyCheckNoNotifications =>
      'Notifications are off for ZT Privacy, so the daily check fills in this list without telling.';

  @override
  String get dailyCheckAllowNotifications => 'Allow notifications';

  @override
  String get toolsTile => 'Tools';

  @override
  String get toolsTileSub => 'Photo check, link cleaner, tracker-blocking DNS';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get toolsIntro =>
      'Small tools that work on this phone only. Nothing you check here is sent anywhere.';

  @override
  String get photoTitle => 'Photo check';

  @override
  String get photoToolSub =>
      'See where and with what a photo was taken, and share it without that';

  @override
  String get photoTooLarge => 'This file is too large to be a photo.';

  @override
  String get photoUnreadable => 'This file could not be read as a photo.';

  @override
  String get photoReading => 'Reading the photo…';

  @override
  String get photoNothing =>
      'This photo carries no details about where, when or with what it was taken.';

  @override
  String photoTellsPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This photo tells where it was taken, and $count details in all',
      one: 'This photo tells where it was taken',
    );
    return '$_temp0';
  }

  @override
  String photoTells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This photo carries $count details',
      one: 'This photo carries 1 detail',
    );
    return '$_temp0';
  }

  @override
  String get photoClean => 'Make a copy without these details';

  @override
  String get photoCleanAnyway => 'Make a clean copy anyway';

  @override
  String get photoCleanFailed =>
      'The copy could not be made. The photo was left as it is.';

  @override
  String photoCleanMade(String name) {
    return 'Made $name.';
  }

  @override
  String photoCleanVerified(String name) {
    return '$name is ready, and none of these details are in it: the copy was read again to make sure.';
  }

  @override
  String photoCleanLeftover(String parts) {
    return 'The copy still has: $parts. Share it with care.';
  }

  @override
  String get photoRedrawn =>
      'This kind of photo cannot be cleaned part by part, so the copy is the picture drawn again as a JPEG.';

  @override
  String get photoTurned =>
      'This photo was stored turned on its side, so the copy is the picture drawn again the right way up as a PNG.';

  @override
  String get photoShare => 'Share the copy';

  @override
  String get photoSave => 'Save the copy';

  @override
  String get photoSaved => 'Saved.';

  @override
  String get photoSaveFailed => 'The copy could not be saved there.';

  @override
  String get photoShareFailed => 'The copy could not be shared.';

  @override
  String photoPhoneOnly(String size) {
    return 'The photo ($size) and its copy stay on this phone and are deleted when you leave this page. The original photo is not changed.';
  }

  @override
  String get photoKindLocation => 'Where';

  @override
  String get photoKindTime => 'When';

  @override
  String get photoKindDevice => 'With what';

  @override
  String get photoKindIdentity => 'Who';

  @override
  String get photoKindText => 'Words in the photo';

  @override
  String get photoKindHidden => 'Parts that can hold more';

  @override
  String get photoFieldLocation => 'Place (latitude, longitude)';

  @override
  String get photoFieldAltitude => 'Height above the sea';

  @override
  String get photoFieldGpsDate => 'Date of the location fix';

  @override
  String get photoFieldTaken => 'Taken';

  @override
  String get photoFieldChanged => 'Last changed';

  @override
  String get photoFieldOffset => 'Time zone';

  @override
  String get photoFieldMake => 'Made by';

  @override
  String get photoFieldModel => 'Phone or camera';

  @override
  String get photoFieldLensMake => 'Lens made by';

  @override
  String get photoFieldLensModel => 'Lens';

  @override
  String get photoFieldSoftware => 'App or software';

  @override
  String get photoFieldOwner => 'Camera owner';

  @override
  String get photoFieldArtist => 'Photographer';

  @override
  String get photoFieldCopyright => 'Copyright';

  @override
  String get photoFieldBodySerial => 'Camera serial number';

  @override
  String get photoFieldLensSerial => 'Lens serial number';

  @override
  String get photoFieldUniqueId => 'Photo id';

  @override
  String get photoFieldDescription => 'Caption';

  @override
  String get photoFieldComment => 'Comment';

  @override
  String get photoFieldMakerNote => 'Maker data';

  @override
  String get photoFieldXmp => 'XMP data';

  @override
  String get photoFieldFileComment => 'File comment';

  @override
  String get photoFieldAppended => 'Data after the picture';

  @override
  String get photoFieldPngText => 'Text parts';

  @override
  String get photoExplainMakerNote =>
      'Data in the maker\'s own form. It can hold the serial number, settings and more.';

  @override
  String get photoExplainXmp =>
      'Extra details written by apps: edits, ratings, sometimes names and places.';

  @override
  String get photoExplainFileComment => 'A note written into the file.';

  @override
  String get photoExplainAppended =>
      'More stored after the picture: the video of a motion photo, or a second picture. It can carry its own details.';

  @override
  String get photoExplainPngText =>
      'Text written into the file by the app that saved it.';

  @override
  String get linkTitle => 'Link cleaner';

  @override
  String get linkToolSub =>
      'Take the tracking parts out of a link before you share it';

  @override
  String get linkIntro =>
      'Sites and apps add parts to a link that tell who shared it and where it was clicked. Paste a link here, or share it to ZT Privacy from any app.';

  @override
  String get linkInputLabel => 'Link';

  @override
  String get linkPaste => 'Paste';

  @override
  String get linkNone => 'No web link in this text.';

  @override
  String get linkCleaned => 'Cleaned';

  @override
  String get linkAlreadyClean => 'No tracking parts known to ZT Privacy';

  @override
  String linkUnwrapped(String host) {
    return 'Taken out of a $host link, which counts the click before sending you on.';
  }

  @override
  String linkRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts taken out:',
      one: '1 part taken out:',
    );
    return '$_temp0';
  }

  @override
  String get linkCopy => 'Copy';

  @override
  String get linkShare => 'Share';

  @override
  String get linkCopied => 'Copied.';

  @override
  String get linkPhoneOnly =>
      'The link is cleaned on this phone. It is not opened or looked up, and only parts known to track are taken out, so it still opens the same page.';

  @override
  String get dnsTitle => 'Block trackers with Private DNS';

  @override
  String get dnsToolSub => 'A guide and a test, without using the VPN slot';

  @override
  String dnsToolBlocking(String name) {
    return 'In use: $name';
  }

  @override
  String dnsToolOwn(String host) {
    return 'In use: $host';
  }

  @override
  String get dnsStateOff =>
      'Private DNS is off: the network you are on can read which sites and services the phone looks up.';

  @override
  String get dnsStateAutomatic =>
      'Private DNS is on \"Automatic\": lookups are hidden when the network allows it, and nothing is blocked.';

  @override
  String dnsStateService(String name) {
    return 'Private DNS uses $name, which blocks trackers.';
  }

  @override
  String dnsStateHost(String host) {
    return 'Private DNS uses $host. Use the test below to see whether it blocks trackers.';
  }

  @override
  String get dnsVpnNote =>
      'A VPN is on. While it runs it may answer lookups itself; the test shows what the phone gets now.';

  @override
  String get dnsWhyTitle => 'Why';

  @override
  String get dnsWhy =>
      'Before an app sends anything to a tracker company, the phone looks up the company\'s server by name. A DNS service that blocks trackers answers \"no such server\", so the data has nowhere to go. Android has this built in as Private DNS: no app is needed, and the one VPN slot stays free for a real VPN. It blocks by name only, so a site may now and then miss an ad or a link that goes through a tracker; switching Private DNS back takes a moment.';

  @override
  String get dnsServicesTitle => 'Services that block trackers';

  @override
  String get dnsCopy => 'Copy the name';

  @override
  String dnsCopied(String host) {
    return 'Copied $host.';
  }

  @override
  String get dnsAboutAdguard => 'Blocks ads and trackers. Free, no account.';

  @override
  String get dnsAboutAdguardFamily =>
      'Also blocks adult sites and turns on safe search.';

  @override
  String get dnsAboutDns4eu =>
      'Blocks ads and trackers. Backed by the European Union, free, no account.';

  @override
  String get dnsServicesNote =>
      'The service you pick sees the names the phone looks up, as your internet provider does now. ZT Privacy has no tie to these services. Checked 6 December 2026.';

  @override
  String get dnsHowTitle => 'How to set it';

  @override
  String get dnsHow =>
      '1. Copy a name above.\n2. Open Network & internet below, then Private DNS.\n3. Pick \"Private DNS provider hostname\", paste the name and save.\n4. Come back here and run the test.';

  @override
  String get dnsOpenSettings => 'Open Network & internet';

  @override
  String get dnsTestTitle => 'Test';

  @override
  String get dnsTestIntro =>
      'Asks the phone\'s DNS for five tracker servers of different companies, and for zerotrust.bz to make sure the phone is online.';

  @override
  String get dnsTest => 'Test blocking';

  @override
  String get dnsTesting => 'Testing…';

  @override
  String dnsResultBlocks(int blocked, int total) {
    return 'Blocking works: $blocked of $total tracker servers were refused.';
  }

  @override
  String dnsResultPartly(int blocked, int total) {
    return 'Only $blocked of $total tracker servers were refused: this DNS blocks a few, not most.';
  }

  @override
  String get dnsResultNone =>
      'Nothing is blocked: every tracker server was found.';

  @override
  String get dnsResultOffline =>
      'The phone could not look up anything right now, so blocking cannot be told. Check the connection and try again.';

  @override
  String get dnsHostBlocked => 'Refused';

  @override
  String get dnsHostAnswered => 'Found';

  @override
  String get dnsHostTimeout => 'No answer in time';

  @override
  String get dnsTestCache =>
      'Just changed the setting? The phone remembers answers for a short while: wait a minute and test again.';

  @override
  String get dnsTestPrivacy =>
      'The test only looks up these names with the phone\'s own DNS. Nothing is fetched from them, and nothing else is sent.';

  @override
  String get accountTile => 'ZT account';

  @override
  String get accountTileSub =>
      'Where it\'s signed in, what the server keeps, what is shared';

  @override
  String accountLoadFailed(String error) {
    return 'The account server could not be reached: $error';
  }

  @override
  String accountEmail(String email) {
    return 'Account: $email';
  }

  @override
  String accountDeletion(String date) {
    return 'This account is set to be deleted on $date. It can still be kept, in Settings.';
  }

  @override
  String get accountAllGood => 'Nothing in the account needs a look.';

  @override
  String accountOldSignIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sign-ins haven\'t been used for 90 days',
      one: 'One sign-in hasn\'t been used for 90 days',
    );
    return '$_temp0';
  }

  @override
  String get accountOldSignInsText =>
      'Most likely an old phone or an app that was removed. Ending them does no harm: an app still in use asks to sign in again.';

  @override
  String get accountEndOld => 'End them';

  @override
  String accountAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people answered invites and wait to be let in',
      one: 'Someone answered an invite and waits to be let in',
    );
    return '$_temp0';
  }

  @override
  String get accountAnsweredText =>
      'Let them in, or cancel the invite, in the app it came from. Only someone expected should be let in.';

  @override
  String get accountRecovery => 'Is the recovery key kept somewhere safe?';

  @override
  String get accountRecoveryText =>
      'It\'s the only way back into the account if the password is forgotten. Nobody, not even Zero Trust, can reset the password and keep the data readable.';

  @override
  String get accountRecoveryKept => 'It\'s kept somewhere safe';

  @override
  String get accountRecoveryNew => 'Make a new one in Settings';

  @override
  String accountOpenInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invite links still work',
      one: 'One invite link still works',
    );
    return '$_temp0';
  }

  @override
  String get accountOpenInvitesText =>
      'Anyone who has the link can ask to join until it ends. One that is no longer needed can be cancelled in its app.';

  @override
  String accountSignInsTitle(int count) {
    return 'Signed in ($count)';
  }

  @override
  String get accountSignInsIntro =>
      'Each ZT app signs in on its own, so a phone shows once for every ZT app on it.';

  @override
  String get accountSignInUnknown => 'A ZT app (an older version)';

  @override
  String get accountSignInThis => 'This app on this phone';

  @override
  String accountSignInDates(String since, String used) {
    return 'Since $since, last used $used';
  }

  @override
  String accountSignInAddress(String address) {
    return 'From $address';
  }

  @override
  String get accountEnd => 'End this sign-in';

  @override
  String get accountEndTitle => 'End this sign-in?';

  @override
  String get accountEndText =>
      'That app is signed out within the hour and asks for the password next time. Nothing is deleted.';

  @override
  String get accountEndOldTitle => 'End the sign-ins not used for 90 days?';

  @override
  String get accountEndOthers => 'Sign out everywhere else';

  @override
  String get accountEndOthersTitle => 'Sign out everywhere else?';

  @override
  String get accountEndOthersText =>
      'Every other ZT app, on this phone and on others, is signed out within the hour and asks for the password next time. Nothing is deleted.';

  @override
  String get accountEndConfirm => 'End';

  @override
  String get accountEndOthersConfirm => 'Sign out';

  @override
  String get accountCancel => 'Cancel';

  @override
  String accountEnded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sign-ins ended.',
      one: 'One sign-in ended.',
    );
    return '$_temp0';
  }

  @override
  String get accountEndedOthers => 'Signed out everywhere else.';

  @override
  String accountEndFailed(String error) {
    return 'That didn\'t work: $error';
  }

  @override
  String get accountDataTitle => 'On the server';

  @override
  String accountDataIntro(String size) {
    return 'Sealed with the account\'s key on the phone before it leaves: the server keeps it but can\'t read it. In all, $size.';
  }

  @override
  String get accountDataNone => 'Nothing is kept on the server yet.';

  @override
  String accountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: 'One item',
    );
    return '$_temp0';
  }

  @override
  String accountFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: 'one file',
    );
    return '$_temp0';
  }

  @override
  String accountLastChange(String date) {
    return 'Last change $date';
  }

  @override
  String get accountSettings =>
      'Download the data, or delete the account, in Settings';

  @override
  String get accountShareTitle => 'Shared';

  @override
  String get accountShareNone => 'Nothing is shared.';

  @override
  String accountSpaceAdmin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Run by this account, $count people in it',
      one: 'Run by this account, nobody else in it yet',
    );
    return '$_temp0';
  }

  @override
  String accountSpaceMember(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people in it',
      one: 'Only this account in it',
    );
    return '$_temp0';
  }

  @override
  String accountInviteOpen(String date) {
    return 'Invite link, works until $date';
  }

  @override
  String get accountInviteAnswered => 'Invite answered, waiting to be let in';

  @override
  String accountLocation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The last place is shared with $count Family circles',
      one: 'The last place is shared with one Family circle',
    );
    return '$_temp0';
  }

  @override
  String accountLocationSent(String date) {
    return 'Last sent $date';
  }

  @override
  String get accountPublicTitle => 'Links anyone can open';

  @override
  String get accountPublicText =>
      'They need no ZT account. They end by themselves, or can be stopped in their app.';

  @override
  String accountTripLinks(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Family trip links, the last live until $date',
      one: 'One Family trip link, live until $date',
    );
    return '$_temp0';
  }

  @override
  String accountBookingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Calendar booking pages',
      one: 'One Calendar booking page',
    );
    return '$_temp0';
  }

  @override
  String accountPolls(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open meeting polls, the last until $date',
      one: 'One open meeting poll, until $date',
    );
    return '$_temp0';
  }

  @override
  String get accountPasswordTitle => 'Password';

  @override
  String get accountPrivacy =>
      'This page asks the account server only for the account\'s own records, as counts, sizes and dates. Nothing about the phone or its apps is sent.';

  @override
  String get historyTitle => 'Over time';

  @override
  String get historyEmpty =>
      'The score is noted each day the app is opened, on this phone only. The line starts from the second day.';

  @override
  String historyRange(String from, String to, int low, int high) {
    return '$from to $to: lowest $low, highest $high';
  }

  @override
  String get monthTile => 'This month';

  @override
  String get monthTileSub => 'What was fixed and what is new';

  @override
  String get monthNone =>
      'There\'s no earlier day to compare with yet. It shows from the second day the app is opened.';

  @override
  String monthScore(String date, int then, int now) {
    return 'Since $date the score went from $then to $now.';
  }

  @override
  String monthScoreSame(String date, int now) {
    return 'Since $date the score stayed at $now.';
  }

  @override
  String monthFixed(int count) {
    return 'Fixed or gone ($count)';
  }

  @override
  String get monthFixedNote =>
      'This includes findings marked as fine and apps that were removed.';

  @override
  String monthAdded(int count) {
    return 'New ($count)';
  }

  @override
  String get monthNothingChanged => 'No finding came or went.';

  @override
  String monthChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes noticed in the apps',
      one: 'One change noticed in the apps',
      zero: 'No changes noticed in the apps',
    );
    return '$_temp0';
  }

  @override
  String get monthPhoneOnly =>
      'Kept on this phone only, in the tracker scan\'s file. It is never put in the account.';

  @override
  String get checkupSetting => 'Monthly check-up reminder';

  @override
  String get checkupSettingSub =>
      'A notification once a month, from the daily check. It says only that it\'s time.';

  @override
  String get checkupNeedsDaily => 'Needs the daily check, under What changed.';

  @override
  String get checkupTitle => 'Monthly privacy check-up';

  @override
  String get checkupText =>
      'A few minutes: what changed this month, and what to fix next.';

  @override
  String widgetChecked(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Checked $dateString';
  }

  @override
  String get widgetHint =>
      'A home screen widget can show this score and how many things there are to look at, never which ones. Find it in the home screen\'s widget list.';

  @override
  String get altTitle => 'Friendlier apps';

  @override
  String get altToolSub =>
      'Other apps for the same jobs that send less about you';

  @override
  String get altIntro =>
      'Apps that do the same job as ones on this phone and send less about you. The list is inside the app and is matched on the phone: nothing is looked up or sent. Tapping one opens its website.';

  @override
  String get altNone =>
      'None of the apps this list knows are on this phone, or their alternatives are already here.';

  @override
  String altFor(String app) {
    return 'Instead of $app';
  }

  @override
  String get appAltTitle => 'Friendlier alternatives';

  @override
  String get altZt => 'Sealed on the phone before it syncs';

  @override
  String get altOpenSource => 'Open source';

  @override
  String get altNoAccount => 'No account needed';

  @override
  String get altNoAds => 'No ads';

  @override
  String get altEndToEnd => 'End-to-end encrypted';

  @override
  String get altOffline => 'Works without internet';

  @override
  String get deepTile => 'Camera, mic and location';

  @override
  String get deepTileSetup =>
      'Which app used them and when: a one-time step on a computer';

  @override
  String deepTileSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps used them in the last 7 days',
      one: '1 app used them in the last 7 days',
      zero: 'No app used them in the last 7 days',
    );
    return '$_temp0';
  }

  @override
  String get deepTitle => 'Camera, microphone and location';

  @override
  String get deepIntro =>
      'Android\'s own record of the last time each app used these, on screen or in the background. Read on this phone and never sent.';

  @override
  String get deepCamera => 'Camera';

  @override
  String get deepMicrophone => 'Microphone';

  @override
  String get deepLocation => 'Location';

  @override
  String get deepContacts => 'Contacts';

  @override
  String get deepNoneOfKind => 'No app used this.';

  @override
  String get deepNow => 'In use now';

  @override
  String deepLast(String time) {
    return 'Last used $time';
  }

  @override
  String deepRefused(String time) {
    return 'Android refused it $time';
  }

  @override
  String get deepWhy =>
      'Android keeps a record of which app last used the camera, microphone, location or contacts, and when. It lets an app read that record only after a one-time step on a computer.';

  @override
  String get deepStepsTitle => 'The step on a computer';

  @override
  String get deepStep1 =>
      'Install Android\'s platform tools (adb) on the computer.';

  @override
  String get deepStep2 =>
      'On the phone, switch on USB debugging under Developer options, and connect it to the computer with a cable.';

  @override
  String get deepStep3 => 'On the computer, run this once:';

  @override
  String get deepStep4 =>
      'Switch USB debugging off again. The step stays until the app is removed.';

  @override
  String get deepCopy => 'Copy';

  @override
  String get deepCopied => 'Copied.';

  @override
  String get deepCheck => 'Check again';

  @override
  String get deepGrantedNoRecord =>
      'The step was done, but Android gave no record on this phone.';

  @override
  String get deepNoComputerTitle => 'Without a computer';

  @override
  String get deepNoComputer =>
      'Android\'s own Privacy dashboard, under Privacy in Settings, shows the last 24 hours.';

  @override
  String get deepOpenPrivacy => 'Open privacy settings';

  @override
  String get closeTitle => 'Old accounts';

  @override
  String get closeToolSub =>
      'Close an account, or ask a service for a copy of your data or to delete it';

  @override
  String get closeIntro =>
      'Where and how to close an account, from JustDeleteMe\'s list inside the app, and letters that ask a service for your data or to delete it. Searched on the phone; nothing is looked up.';

  @override
  String get closeSearch => 'Search for a service';

  @override
  String get closeWatched => 'From Breach watch';

  @override
  String get closeWatchedNone => 'Services added in Breach watch show here.';

  @override
  String get closeNotListed => 'Not in the list';

  @override
  String get closeNoResults => 'No service by that name in the list.';

  @override
  String closeWriteTo(String service) {
    return 'Write a letter to $service';
  }

  @override
  String get closeCredit => 'Account list: JustDeleteMe, MIT licence.';

  @override
  String get closeEasy => 'Easy: a simple way to close it';

  @override
  String get closeMedium => 'Medium: some extra steps';

  @override
  String get closeHard => 'Hard: has to be asked for, often by email or phone';

  @override
  String get closeLimited => 'Limited: only some of it can be deleted';

  @override
  String get closeImpossible => 'Cannot be closed, says the list';

  @override
  String get closeUnknown => 'Not known how hard';

  @override
  String get closeNotes => 'How, from the list';

  @override
  String get closeNotesEnglish => 'The list\'s notes are in English.';

  @override
  String get closeOpenPage => 'Open the page for closing it';

  @override
  String get closeLetter => 'Write a letter';

  @override
  String letterTitle(String service) {
    return 'Letter to $service';
  }

  @override
  String get letterKindCopy => 'A copy of my data';

  @override
  String get letterKindDelete => 'Delete my account and data';

  @override
  String get letterLawGdpr => 'GDPR (Europe)';

  @override
  String get letterLawIsrael => 'Israeli law';

  @override
  String get letterLawNone => 'No law';

  @override
  String get letterLanguage => 'Letter in';

  @override
  String get letterEnglish => 'English';

  @override
  String get letterHebrew => 'Hebrew';

  @override
  String get letterName => 'Full name';

  @override
  String get letterAccount => 'Email or user name of that account';

  @override
  String get letterGdprNote =>
      'The GDPR covers services in Europe and any service that offers itself to people there. It gives one month to answer, which a service may stretch by two more months for a hard request.';

  @override
  String get letterIsraelNote =>
      'Israel\'s Protection of Privacy Law gives a right to inspect the information a database holds about you, and to have it taken out of direct mailing databases. Keep the date the letter was sent.';

  @override
  String get letterNotAdvice =>
      'A starting point, not legal advice. The letter is written on the phone; nothing is sent until you send it.';

  @override
  String get letterCopy => 'Copy';

  @override
  String get letterCopied => 'Letter copied.';

  @override
  String get letterShare => 'Share';

  @override
  String letterEmail(String address) {
    return 'Email $address';
  }

  @override
  String get accountAppsTitle => 'ZT apps on this phone';

  @override
  String get accountAppsIntro =>
      'How each ZT app locks on this phone. An app tells only this, and only to apps signed with the same key.';

  @override
  String get accountAppsNone => 'No other ZT apps on this phone.';

  @override
  String get protectLocksNow => 'Locks as soon as it leaves the screen';

  @override
  String protectLocksAfter(int minutes) {
    return 'Locks after $minutes min';
  }

  @override
  String get protectNeverLocks => 'Never locks on its own';

  @override
  String get protectStaysUnlocked => 'Stays unlocked even after closing';

  @override
  String get protectBiometric => 'Fingerprint unlock on';

  @override
  String get protectScreenshots => 'Screenshots allowed';

  @override
  String get protectLocal => 'Used without an account';

  @override
  String get protectNotOpened => 'Open it once to see how it locks';

  @override
  String get protectUpdate => 'Update it to see how it locks';

  @override
  String get protectOtherKey =>
      'A test build signed with another key, so it does not tell';

  @override
  String get protectNoAnswer => 'It did not answer';

  @override
  String get protectWeakHint =>
      'To lock it sooner or hide it from screenshots: open it, then Settings.';

  @override
  String get fixLaterButton => 'Fix later in ZT Tasks';

  @override
  String get fixLaterHint =>
      'ZT Tasks opens with this filled in, due in a week. Nothing is saved until Save there.';

  @override
  String get fixLaterNotes =>
      'From ZT Privacy: open this finding there to go straight to the setting.';

  @override
  String get tasksNotOpened => 'ZT Tasks didn\'t open.';

  @override
  String get letterRemindButton => 'Remind me in ZT Tasks';

  @override
  String get letterRemindHintGdpr =>
      'For after sending: a task to check for the answer, due one month from today.';

  @override
  String get letterRemindHintOther =>
      'For after sending: a task to check for the answer, due in 30 days.';

  @override
  String letterReminderTitle(String service) {
    return 'Check $service\'s answer';
  }

  @override
  String letterReminderNotesCopy(String service) {
    return 'A request for a copy of my data was sent to $service. If no answer has come, write again.';
  }

  @override
  String letterReminderNotesDelete(String service) {
    return 'A request to delete my data was sent to $service. If it hasn\'t been done, write again.';
  }
}
