import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../rules/checklist.dart';
import '../rules/finding.dart';
import '../rules/rules.dart';
import '../scan/tracker_list.dart';
import '../tools/photo.dart';
import '../trackers/changes.dart';

/// A permission the app shows by a plain name.
class WatchedPermission {
  const WatchedPermission(this.permissions, this.icon, this.name);

  /// One line on screen can stand for a few Android permissions.
  final List<String> permissions;
  final IconData icon;
  final String Function(AppL10n l) name;
}

/// The ordinary permissions shown under "By permission" and on an app's
/// page, in the order shown.
final watchedPermissions = <WatchedPermission>[
  WatchedPermission(
    const ['android.permission.ACCESS_BACKGROUND_LOCATION'],
    Icons.share_location_outlined,
    (l) => l.permLocationAlways,
  ),
  WatchedPermission(
    const ['android.permission.ACCESS_FINE_LOCATION'],
    Icons.location_on_outlined,
    (l) => l.permLocationPrecise,
  ),
  WatchedPermission(
    const ['android.permission.ACCESS_COARSE_LOCATION'],
    Icons.location_searching,
    (l) => l.permLocationApprox,
  ),
  WatchedPermission(
    const ['android.permission.CAMERA'],
    Icons.photo_camera_outlined,
    (l) => l.permCamera,
  ),
  WatchedPermission(
    const ['android.permission.RECORD_AUDIO'],
    Icons.mic_none,
    (l) => l.permMicrophone,
  ),
  WatchedPermission(
    const ['android.permission.READ_CONTACTS'],
    Icons.contacts_outlined,
    (l) => l.permContacts,
  ),
  WatchedPermission(
    const ['android.permission.READ_CALENDAR'],
    Icons.event_outlined,
    (l) => l.permCalendar,
  ),
  WatchedPermission(
    const ['android.permission.READ_SMS', 'android.permission.RECEIVE_SMS'],
    Icons.sms_outlined,
    (l) => l.permSms,
  ),
  WatchedPermission(
    const ['android.permission.READ_CALL_LOG'],
    Icons.call_outlined,
    (l) => l.permCallLog,
  ),
  WatchedPermission(
    const ['android.permission.READ_PHONE_STATE'],
    Icons.sim_card_outlined,
    (l) => l.permPhoneState,
  ),
  WatchedPermission(
    const [
      'android.permission.READ_MEDIA_IMAGES',
      'android.permission.READ_MEDIA_VIDEO',
    ],
    Icons.photo_library_outlined,
    (l) => l.permPhotos,
  ),
  WatchedPermission(
    const ['android.permission.READ_EXTERNAL_STORAGE'],
    Icons.folder_outlined,
    (l) => l.permFilesOld,
  ),
  WatchedPermission(
    const [
      'android.permission.BLUETOOTH_CONNECT',
      'android.permission.BLUETOOTH_SCAN',
      'android.permission.NEARBY_WIFI_DEVICES',
    ],
    Icons.devices_other_outlined,
    (l) => l.permNearby,
  ),
  WatchedPermission(
    const ['android.permission.BODY_SENSORS'],
    Icons.monitor_heart_outlined,
    (l) => l.permBodySensors,
  ),
  WatchedPermission(
    const ['android.permission.ACTIVITY_RECOGNITION'],
    Icons.directions_walk,
    (l) => l.permActivity,
  ),
  WatchedPermission(
    const ['android.permission.POST_NOTIFICATIONS'],
    Icons.notifications_none,
    (l) => l.permNotifications,
  ),
];

/// A special access shown under "By permission" and on an app's page. Each
/// is also a kind of finding, which gives it its name and its explanation.
class WatchedAccess {
  const WatchedAccess(this.rule, {this.list, this.permission});

  final Rule rule;

  /// One of Android's lists ([PhoneSnapshot.listed]), or
  final String? list;

  /// a special permission ([PhoneSnapshot.holdsSpecial]).
  final String? permission;
}

const watchedAccess = [
  WatchedAccess(Rule.accessibility, list: 'accessibilityServices'),
  WatchedAccess(Rule.deviceAdmin, list: 'deviceAdmins'),
  WatchedAccess(Rule.notificationAccess, list: 'notificationListeners'),
  WatchedAccess(Rule.allFiles, permission: allFilesPermission),
  WatchedAccess(Rule.overlay, permission: overlayPermission),
  WatchedAccess(Rule.installsApps, permission: installAppsPermission),
  WatchedAccess(Rule.usageAccess, permission: usageAccessPermission),
];

/// The plain names of Android permissions, each name once, in the order
/// the app shows them everywhere else. Two permissions can share a name.
List<String> permissionNames(AppL10n l, Iterable<String> permissions) {
  final asked = permissions.toSet();
  return [
    for (final access in watchedAccess)
      if (asked.contains(access.permission)) access.rule.kind(l),
    for (final permission in watchedPermissions)
      if (permission.permissions.any(asked.contains)) permission.name(l),
  ];
}

/// What [ChangeKind.accessTurnedOn] lists, by plain names, in the order
/// the app shows access everywhere else: Android's lists first, then the
/// special accesses and the permissions.
List<String> accessNames(AppL10n l, Iterable<String> tokens) {
  final given = tokens.toSet();
  return [
    for (final list in AccessChange.lists)
      if (given.contains(list))
        switch (list) {
          AccessChange.accessibility => l.hiddenAccessibility,
          AccessChange.deviceAdmin => l.hiddenDeviceAdmin,
          AccessChange.notificationAccess => l.hiddenNotificationAccess,
          _ => l.accessKeyboard,
        },
    if (given.contains(AccessChange.alwaysOnVpn)) l.accessAlwaysOnVpn,
    ...permissionNames(l, given),
  ];
}

extension RuleTexts on Rule {
  /// The kind of finding, for a heading or a line of the score.
  String kind(AppL10n l) => switch (this) {
    Rule.noScreenLock => l.ruleNoScreenLock,
    Rule.oldSecurityPatch => l.ruleOldSecurityPatch,
    Rule.usbDebugging => l.ruleUsbDebugging,
    Rule.wirelessDebugging => l.ruleWirelessDebugging,
    Rule.developerOptions => l.ruleDeveloperOptions,
    Rule.lockScreenContent => l.ruleLockScreenContent,
    Rule.wifiScanning => l.ruleWifiScanning,
    Rule.bluetoothScanning => l.ruleBluetoothScanning,
    Rule.accessibility => l.ruleAccessibility,
    Rule.deviceAdmin => l.ruleDeviceAdmin,
    Rule.notificationAccess => l.ruleNotificationAccess,
    Rule.hiddenApp => l.ruleHiddenApp,
    Rule.backgroundLocation => l.ruleBackgroundLocation,
    Rule.sms => l.ruleSms,
    Rule.callLog => l.ruleCallLog,
    Rule.allFiles => l.ruleAllFiles,
    Rule.overlay => l.ruleOverlay,
    Rule.installsApps => l.ruleInstallsApps,
    Rule.usageAccess => l.ruleUsageAccess,
    Rule.trackerCode => l.ruleTrackerCode,
    Rule.quietData => l.ruleQuietData,
    Rule.oldTarget => l.ruleOldTarget,
    Rule.notUpdated => l.ruleNotUpdated,
    Rule.unused => l.ruleUnused,
  };

  /// Why it matters and what to do, in a few plain sentences.
  String why(AppL10n l) => switch (this) {
    Rule.noScreenLock => l.whyNoScreenLock,
    Rule.oldSecurityPatch => l.whyOldSecurityPatch,
    Rule.usbDebugging => l.whyUsbDebugging,
    Rule.wirelessDebugging => l.whyWirelessDebugging,
    Rule.developerOptions => l.whyDeveloperOptions,
    Rule.lockScreenContent => l.whyLockScreenContent,
    Rule.wifiScanning => l.whyWifiScanning,
    Rule.bluetoothScanning => l.whyBluetoothScanning,
    Rule.accessibility => l.whyAccessibility,
    Rule.deviceAdmin => l.whyDeviceAdmin,
    Rule.notificationAccess => l.whyNotificationAccess,
    Rule.hiddenApp => l.whyHiddenApp,
    Rule.backgroundLocation => l.whyBackgroundLocation,
    Rule.sms => l.whySms,
    Rule.callLog => l.whyCallLog,
    Rule.allFiles => l.whyAllFiles,
    Rule.overlay => l.whyOverlay,
    Rule.installsApps => l.whyInstallsApps,
    Rule.usageAccess => l.whyUsageAccess,
    Rule.trackerCode => l.whyTrackerCode,
    Rule.quietData => l.whyQuietData,
    Rule.oldTarget => l.whyOldTarget,
    Rule.notUpdated => l.whyNotUpdated,
    Rule.unused => l.whyUnused,
  };

  IconData get icon => switch (this) {
    Rule.noScreenLock => Icons.lock_open_outlined,
    Rule.oldSecurityPatch => Icons.system_update_outlined,
    Rule.usbDebugging => Icons.usb,
    Rule.wirelessDebugging => Icons.wifi_tethering,
    Rule.developerOptions => Icons.developer_mode_outlined,
    Rule.lockScreenContent => Icons.screen_lock_portrait_outlined,
    Rule.wifiScanning => Icons.wifi_find_outlined,
    Rule.bluetoothScanning => Icons.bluetooth_searching,
    Rule.accessibility => Icons.accessibility_new,
    Rule.deviceAdmin => Icons.admin_panel_settings_outlined,
    Rule.notificationAccess => Icons.notifications_active_outlined,
    Rule.hiddenApp => Icons.visibility_off_outlined,
    Rule.backgroundLocation => Icons.share_location_outlined,
    Rule.sms => Icons.sms_outlined,
    Rule.callLog => Icons.call_outlined,
    Rule.allFiles => Icons.folder_open_outlined,
    Rule.overlay => Icons.layers_outlined,
    Rule.installsApps => Icons.install_mobile_outlined,
    Rule.usageAccess => Icons.query_stats,
    Rule.trackerCode => Icons.radar,
    Rule.quietData => Icons.swap_vert,
    Rule.oldTarget => Icons.history,
    Rule.notUpdated => Icons.update_disabled_outlined,
    Rule.unused => Icons.bedtime_outlined,
  };

  /// The system screen where it is changed. App rules without a list of
  /// their own open the app's page in Settings.
  String get screen => switch (this) {
    Rule.noScreenLock => Screens.security,
    Rule.oldSecurityPatch => Screens.systemUpdate,
    Rule.usbDebugging ||
    Rule.wirelessDebugging ||
    Rule.developerOptions => Screens.developer,
    Rule.lockScreenContent => Screens.notifications,
    Rule.wifiScanning || Rule.bluetoothScanning => Screens.location,
    Rule.accessibility => Screens.accessibility,
    Rule.notificationAccess => Screens.notificationAccess,
    Rule.allFiles => Screens.allFiles,
    Rule.installsApps => Screens.installApps,
    Rule.overlay => Screens.overlay,
    Rule.usageAccess => Screens.usageAccess,
    Rule.deviceAdmin ||
    Rule.hiddenApp ||
    Rule.quietData ||
    Rule.backgroundLocation ||
    Rule.sms ||
    Rule.callLog ||
    Rule.trackerCode ||
    Rule.oldTarget ||
    Rule.notUpdated ||
    Rule.unused => Screens.appDetails,
  };

  /// Whether [screen] opens on one app's own switch when given the app.
  bool get screenTakesApp => switch (this) {
    Rule.allFiles || Rule.installsApps || Rule.overlay => true,
    _ => screen == Screens.appDetails,
  };
}

extension FindingTexts on Finding {
  /// One line that says what was found.
  String title(AppL10n l) {
    final app = label ?? package ?? '';
    return switch (rule) {
      Rule.noScreenLock => l.findingNoScreenLock,
      Rule.oldSecurityPatch => l.findingOldSecurityPatch(detail ?? '?'),
      Rule.usbDebugging => l.findingUsbDebugging,
      Rule.wirelessDebugging => l.findingWirelessDebugging,
      Rule.developerOptions => l.findingDeveloperOptions,
      Rule.lockScreenContent => l.findingLockScreenContent,
      Rule.wifiScanning => l.findingWifiScanning,
      Rule.bluetoothScanning => l.findingBluetoothScanning,
      Rule.accessibility => l.findingAccessibility(app),
      Rule.deviceAdmin => l.findingDeviceAdmin(app),
      Rule.notificationAccess => l.findingNotificationAccess(app),
      Rule.hiddenApp => l.findingHiddenApp(
        app,
        StrongAccess.of(detail).map((access) => access.shortName(l)).join(', '),
      ),
      Rule.backgroundLocation => l.findingBackgroundLocation(app),
      Rule.sms => l.findingSms(app),
      Rule.callLog => l.findingCallLog(app),
      Rule.allFiles => l.findingAllFiles(app),
      Rule.overlay => l.findingOverlay(app),
      Rule.installsApps => l.findingInstallsApps(app),
      Rule.usageAccess => l.findingUsageAccess(app),
      Rule.trackerCode => l.findingTrackerCode(
        app,
        int.tryParse(detail ?? '') ?? 1,
      ),
      Rule.quietData => _quietDataTitle(l, app, detail ?? ''),
      Rule.oldTarget => l.findingOldTarget(app, detail ?? '?'),
      Rule.notUpdated => l.findingNotUpdated(
        app,
        (int.tryParse(detail ?? '') ?? 730) ~/ 365,
      ),
      Rule.unused => l.findingUnused(app),
    };
  }
}

/// "… sent and received 3.4 MB", or "at least 3.4 MB" where the amount
/// carries a plus: Android gave only the Wi-Fi or only the mobile count.
String _quietDataTitle(AppL10n l, String app, String detail) {
  final atLeast = detail.endsWith('+');
  final bytes =
      int.tryParse(atLeast ? detail.substring(0, detail.length - 1) : detail) ??
      0;
  return atLeast
      ? l.findingQuietDataAtLeast(app, dataText(bytes))
      : l.findingQuietData(app, dataText(bytes));
}

extension StrongAccessTexts on StrongAccess {
  /// The access by a short name, for the middle of a sentence.
  String shortName(AppL10n l) => switch (this) {
    StrongAccess.accessibility => l.hiddenAccessibility,
    StrongAccess.deviceAdmin => l.hiddenDeviceAdmin,
    StrongAccess.notificationAccess => l.hiddenNotificationAccess,
    StrongAccess.location => l.hiddenLocation,
    StrongAccess.microphone => l.hiddenMicrophone,
    StrongAccess.camera => l.hiddenCamera,
    StrongAccess.sms => l.hiddenSms,
    StrongAccess.callLog => l.hiddenCallLog,
  };
}

/// An amount of data in the unit that fits it: "640 KB", "3.4 MB",
/// "120 MB", "2.1 GB". Written the same way in both languages, and marked
/// to read left to right inside a Hebrew sentence.
String dataText(int bytes) {
  // One place after the point below ten ("3.4 MB"), none from ten up.
  String amount(double value, String unit) {
    final tenths = (value * 10).round();
    return tenths < 100
        ? '${tenths ~/ 10}.${tenths % 10} $unit'
        : '${value.round()} $unit';
  }

  final text = bytes < 1000
      ? '$bytes B'
      : bytes < 999500
      ? '${(bytes / 1000).round()} KB'
      : bytes < 999500000
      ? amount(bytes / 1e6, 'MB')
      : amount(bytes / 1e9, 'GB');
  return '\u2066$text\u2069';
}

extension CheckTexts on CheckId {
  String title(AppL10n l) => switch (this) {
    CheckId.screenLock => l.checkScreenLock,
    CheckId.encryption => l.checkEncryption,
    CheckId.securityPatch => l.checkSecurityPatch,
    CheckId.usbDebugging => l.checkUsbDebugging,
    CheckId.wirelessDebugging => l.checkWirelessDebugging,
    CheckId.developerOptions => l.checkDeveloperOptions,
    CheckId.lockScreenContent => l.checkLockScreenContent,
    CheckId.wifiScanning => l.checkWifiScanning,
    CheckId.bluetoothScanning => l.checkBluetoothScanning,
    CheckId.privateDns => l.checkPrivateDns,
    CheckId.vpn => l.checkVpn,
    CheckId.advancedProtection => l.checkAdvancedProtection,
    CheckId.alwaysOnVpn => l.checkAlwaysOnVpn,
    CheckId.advertisingId => l.checkAdvertisingId,
    CheckId.autoReboot => l.checkAutoReboot,
    CheckId.usbPort => l.checkUsbPort,
    CheckId.wifiAutoOff => l.checkWifiAutoOff,
    CheckId.bluetoothAutoOff => l.checkBluetoothAutoOff,
    CheckId.pinScrambling => l.checkPinScrambling,
    CheckId.duressPin => l.checkDuressPin,
    CheckId.networkSensors => l.checkNetworkSensors,
  };

  /// The finding that explains this line, for the lines that can raise one.
  Rule? get rule => switch (this) {
    CheckId.screenLock => Rule.noScreenLock,
    CheckId.securityPatch => Rule.oldSecurityPatch,
    CheckId.usbDebugging => Rule.usbDebugging,
    CheckId.wirelessDebugging => Rule.wirelessDebugging,
    CheckId.developerOptions => Rule.developerOptions,
    CheckId.lockScreenContent => Rule.lockScreenContent,
    CheckId.wifiScanning => Rule.wifiScanning,
    CheckId.bluetoothScanning => Rule.bluetoothScanning,
    _ => null,
  };

  /// Why the line is on the list.
  String why(AppL10n l) => switch (this) {
    CheckId.encryption => l.checkWhyEncryption,
    CheckId.privateDns => l.checkWhyPrivateDns,
    CheckId.vpn => l.checkWhyVpn,
    CheckId.advancedProtection => l.checkWhyAdvancedProtection,
    CheckId.alwaysOnVpn => l.checkWhyAlwaysOnVpn,
    CheckId.advertisingId => l.checkWhyAdvertisingId,
    CheckId.autoReboot => l.checkWhyAutoReboot,
    CheckId.usbPort => l.checkWhyUsbPort,
    CheckId.wifiAutoOff => l.checkWhyWifiAutoOff,
    CheckId.bluetoothAutoOff => l.checkWhyBluetoothAutoOff,
    CheckId.pinScrambling => l.checkWhyPinScrambling,
    CheckId.duressPin => l.checkWhyDuressPin,
    CheckId.networkSensors => l.checkWhyNetworkSensors,
    _ => rule!.why(l),
  };
}

extension TrackerKindTexts on TrackerKind {
  String name(AppL10n l) => switch (this) {
    TrackerKind.ads => l.kindAds,
    TrackerKind.analytics => l.kindAnalytics,
    TrackerKind.location => l.kindLocation,
    TrackerKind.profiling => l.kindProfiling,
    TrackerKind.identification => l.kindIdentification,
    TrackerKind.crashReporting => l.kindCrashReporting,
  };
}

extension TrackerTexts on Tracker {
  /// What the tracker is for, as Exodus Privacy files it: "Advertising,
  /// Analytics". Many entries of the list carry no kind at all.
  String kindsText(AppL10n l) => kinds.isEmpty
      ? l.kindUnknown
      : [
          for (final kind in TrackerKind.values)
            if (kinds.contains(kind)) kind.name(l),
        ].join(', ');
}

/// A day, written the same way in both languages (2026-11-27).
String dayText(int millisecondsSinceEpoch) {
  final date = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// The heading over one kind of photo detail.
String photoKindTitle(AppL10n l, PhotoDetailKind kind) => switch (kind) {
  PhotoDetailKind.location => l.photoKindLocation,
  PhotoDetailKind.time => l.photoKindTime,
  PhotoDetailKind.device => l.photoKindDevice,
  PhotoDetailKind.identity => l.photoKindIdentity,
  PhotoDetailKind.text => l.photoKindText,
  PhotoDetailKind.hidden => l.photoKindHidden,
};

/// The name of one photo detail.
String photoFieldTitle(AppL10n l, PhotoField field) => switch (field) {
  PhotoField.location => l.photoFieldLocation,
  PhotoField.altitude => l.photoFieldAltitude,
  PhotoField.gpsDate => l.photoFieldGpsDate,
  PhotoField.taken => l.photoFieldTaken,
  PhotoField.changed => l.photoFieldChanged,
  PhotoField.offset => l.photoFieldOffset,
  PhotoField.make => l.photoFieldMake,
  PhotoField.model => l.photoFieldModel,
  PhotoField.lensMake => l.photoFieldLensMake,
  PhotoField.lensModel => l.photoFieldLensModel,
  PhotoField.software => l.photoFieldSoftware,
  PhotoField.owner => l.photoFieldOwner,
  PhotoField.artist => l.photoFieldArtist,
  PhotoField.copyright => l.photoFieldCopyright,
  PhotoField.bodySerial => l.photoFieldBodySerial,
  PhotoField.lensSerial => l.photoFieldLensSerial,
  PhotoField.uniqueId => l.photoFieldUniqueId,
  PhotoField.description => l.photoFieldDescription,
  PhotoField.comment => l.photoFieldComment,
  PhotoField.makerNote => l.photoFieldMakerNote,
  PhotoField.xmp => l.photoFieldXmp,
  PhotoField.fileComment => l.photoFieldFileComment,
  PhotoField.appended => l.photoFieldAppended,
  PhotoField.pngText => l.photoFieldPngText,
};

/// What a part whose content is not shown can hold.
String photoFieldExplain(AppL10n l, PhotoField field) => switch (field) {
  PhotoField.makerNote => l.photoExplainMakerNote,
  PhotoField.xmp => l.photoExplainXmp,
  PhotoField.fileComment => l.photoExplainFileComment,
  PhotoField.appended => l.photoExplainAppended,
  PhotoField.pngText => l.photoExplainPngText,
  _ => '',
};
