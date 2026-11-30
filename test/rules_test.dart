import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/phone/phone_snapshot.dart';
import 'package:zerotrust_privacy/probe/device_probe.dart';
import 'package:zerotrust_privacy/rules/checklist.dart';
import 'package:zerotrust_privacy/rules/finding.dart';
import 'package:zerotrust_privacy/rules/rules.dart';
import 'package:zerotrust_privacy/rules/score.dart';
import 'package:zerotrust_privacy/trackers/tracker_results.dart';

import 'support/fake_phone.dart';

final now = DateTime.utc(2026, 11, 27, 12);
int daysAgo(int days) =>
    now.subtract(Duration(days: days)).millisecondsSinceEpoch;

/// A user's app installed a year ago and updated a month ago.
InstalledApp userApp(
  String package, {
  Map<String, bool> permissions = const {},
  int targetSdk = 35,
  int? lastUpdate,
  int? firstInstall,
  bool enabled = true,
  bool system = false,
  int uid = 10100,
  bool? hasIcon = true,
}) => InstalledApp(
  hasIcon: hasIcon,
  package: package,
  label: 'Label of $package',
  system: system,
  enabled: enabled,
  uid: uid,
  targetSdk: targetSdk,
  firstInstall: firstInstall ?? daysAgo(365),
  lastUpdate: lastUpdate ?? daysAgo(30),
  installer: 'org.example.store',
  sourceDir: '/data/app/$package/base.apk',
  splitDirs: const [],
  requested: permissions.keys.toList(),
  granted: permissions.values.toList(),
  internetGranted: true,
  otherSensorsGranted: true,
);

/// A phone with nothing to point out, unless told otherwise.
PhoneSnapshot phone({
  List<InstalledApp> apps = const [],
  Map<String, String?> facts = const {},
  Set<String> refused = const {},
  Map<String, List<String>> lists = const {},
  Map<String, Set<String>> special = const {},
  UsageReport? usage,
}) {
  final all = <String, String?>{
    'lock.deviceSecure': 'true',
    'encryption.status': 'active, per user',
    'build.securityPatch': '2026-11-01',
    'global.adb_enabled': '0',
    'global.adb_wifi_enabled': '0',
    'global.development_settings_enabled': '0',
    'secure.lock_screen_show_notifications': '1',
    'secure.lock_screen_allow_private_notifications': '0',
    'global.wifi_scan_always_enabled': '0',
    'global.ble_scan_always_enabled': null,
    'network.privateDnsActive': 'false',
    'network.vpnActive': 'false',
    ...facts,
  };
  return PhoneSnapshot(
    takenAt: now,
    apps: apps,
    facts: {
      for (final entry in all.entries)
        entry.key: refused.contains(entry.key)
            ? ProbeValue(id: entry.key, ok: false, error: 'SecurityException')
            : ProbeValue(id: entry.key, ok: true, value: entry.value),
    },
    accessLists: {
      for (final entry in lists.entries)
        entry.key: AccessList(ok: true, items: entry.value),
    },
    specialAccess: special,
    usage: usage,
  );
}

List<String> ids(PhoneSnapshot phone) => [
  for (final finding in findFindings(phone)) finding.id,
];

void main() {
  group('the phone', () {
    test('a well kept phone has nothing to point out and scores 100', () {
      final clean = phone(apps: [userApp('com.notes')]);
      expect(findFindings(clean), isEmpty);
      expect(PrivacyReport(phone: clean, accepted: const {}).score, 100);
    });

    test('no screen lock', () {
      expect(ids(phone(facts: {'lock.deviceSecure': 'false'})), [
        'noScreenLock',
      ]);
    });

    test('a security update older than 90 days, with its date', () {
      expect(ids(phone(facts: {'build.securityPatch': '2026-08-29'})), isEmpty);
      final old = findFindings(
        phone(facts: {'build.securityPatch': '2026-08-28'}),
      );
      expect(old.single.rule, Rule.oldSecurityPatch);
      expect(old.single.detail, '2026-08-28');
      // A date Android did not give is not held against the phone.
      expect(ids(phone(facts: {'build.securityPatch': null})), isEmpty);
      expect(ids(phone(facts: {'build.securityPatch': 'unknown'})), isEmpty);
    });

    test('debugging: each kind is said once, developer options only alone', () {
      // What Edo's Pixel showed on 2026-11-27.
      expect(
        ids(
          phone(
            facts: {
              'global.adb_enabled': '0',
              'global.adb_wifi_enabled': '1',
              'global.development_settings_enabled': '1',
            },
          ),
        ),
        ['wirelessDebugging'],
      );
      expect(
        ids(
          phone(
            facts: {
              'global.adb_enabled': '1',
              'global.adb_wifi_enabled': '1',
              'global.development_settings_enabled': '1',
            },
          ),
        ),
        ['usbDebugging', 'wirelessDebugging'],
      );
      expect(ids(phone(facts: {'global.development_settings_enabled': '1'})), [
        'developerOptions',
      ]);
    });

    test('message text on the lock screen', () {
      expect(
        ids(
          phone(facts: {'secure.lock_screen_allow_private_notifications': '1'}),
        ),
        ['lockScreenContent'],
      );
      // Nothing is shown on the lock screen at all: nothing to hide.
      expect(
        ids(
          phone(
            facts: {
              'secure.lock_screen_allow_private_notifications': '1',
              'secure.lock_screen_show_notifications': '0',
            },
          ),
        ),
        isEmpty,
      );
    });

    test('scanning while Wi-Fi or Bluetooth is off', () {
      expect(
        ids(
          phone(
            facts: {
              'global.wifi_scan_always_enabled': '1',
              'global.ble_scan_always_enabled': '1',
            },
          ),
        ),
        ['wifiScanning', 'bluetoothScanning'],
      );
    });

    test('a setting Android refuses is never a finding', () {
      expect(
        ids(
          phone(
            facts: {
              'lock.deviceSecure': 'false',
              'global.adb_enabled': '1',
              'global.adb_wifi_enabled': '1',
            },
            refused: {
              'lock.deviceSecure',
              'global.adb_enabled',
              'global.adb_wifi_enabled',
            },
          ),
        ),
        isEmpty,
      );
    });
  });

  group('apps', () {
    test('holders of accessibility, device admin and notification access', () {
      final found = ids(
        phone(
          apps: [
            userApp('com.reader'),
            userApp('com.guard'),
            userApp('com.watch'),
            userApp('com.system.talkback', system: true),
          ],
          lists: {
            'accessibilityServices': [
              'com.reader/.Service',
              'com.system.talkback/.Service',
            ],
            'deviceAdmins': ['com.guard/.Admin'],
            'notificationListeners': ['com.watch/com.watch.Listener'],
          },
        ),
      );
      // The system's own services are not the user's to judge.
      expect(found, [
        'accessibility:com.reader',
        'deviceAdmin:com.guard',
        'notificationAccess:com.watch',
      ]);
    });

    test('location all the time, text messages and the call log', () {
      final found = ids(
        phone(
          apps: [
            userApp('com.maps', permissions: {fineLocation: true}),
            userApp(
              'com.weather',
              permissions: {fineLocation: true, backgroundLocation: true},
            ),
            userApp(
              'com.asks.only',
              permissions: {
                backgroundLocation: false,
                'android.permission.READ_SMS': false,
              },
            ),
            userApp(
              'com.bank',
              permissions: {'android.permission.RECEIVE_SMS': true},
            ),
            userApp(
              'com.messages',
              permissions: {'android.permission.READ_SMS': true},
            ),
            userApp(
              'com.caller.id',
              permissions: {'android.permission.READ_CALL_LOG': true},
            ),
            userApp(
              'com.dialer',
              permissions: {'android.permission.READ_CALL_LOG': true},
            ),
          ],
          lists: {
            'defaultSms': ['com.messages'],
            'defaultDialer': ['com.dialer'],
          },
        ),
      );
      // The apps chosen for messages and calls need what they hold.
      expect(found, [
        'backgroundLocation:com.weather',
        'sms:com.bank',
        'callLog:com.caller.id',
      ]);
    });

    test('special access counts only when it is really held', () {
      final found = ids(
        phone(
          apps: [
            userApp('com.files', permissions: {allFilesPermission: false}),
            userApp('com.bubble', permissions: {overlayPermission: false}),
            userApp('com.store', permissions: {installAppsPermission: false}),
            userApp('com.stats', permissions: {usageAccessPermission: false}),
            userApp('com.asks', permissions: {allFilesPermission: false}),
          ],
          special: {
            allFilesPermission: {'com.files'},
            overlayPermission: {'com.bubble'},
            installAppsPermission: {'com.store'},
            usageAccessPermission: {'com.stats'},
          },
        ),
      );
      expect(found, [
        'allFiles:com.files',
        'overlay:com.bubble',
        'installsApps:com.store',
        'usageAccess:com.stats',
      ]);
    });

    test('built for an old Android, and not updated for two years', () {
      final found = findFindings(
        phone(
          apps: [
            userApp('com.old', targetSdk: 28),
            userApp('com.edge', targetSdk: 30),
            userApp('com.stale', lastUpdate: daysAgo(731)),
            userApp('com.fresh', lastUpdate: daysAgo(729)),
          ],
        ),
      );
      expect(found.map((f) => f.id), [
        'oldTarget:com.old',
        'notUpdated:com.stale',
      ]);
      expect(found.first.detail, '9');
      expect(found.last.detail, '731');
    });

    test(
      'unused for 90 days counts only with usage access and a permission',
      () {
        final apps = [
          userApp('com.forgotten', permissions: {camera: true}),
          userApp('com.recent', permissions: {camera: true}),
          userApp('com.harmless'),
          userApp(
            'com.new',
            permissions: {camera: true},
            firstInstall: daysAgo(10),
          ),
          userApp('com.keys', permissions: {camera: true}),
          userApp('com.never.listed', permissions: {fineLocation: true}),
        ];
        final usage = UsageReport(
          granted: true,
          apps: [
            AppUsage(
              package: 'com.forgotten',
              lastUsed: daysAgo(91),
              foregroundMs: 1,
            ),
            AppUsage(
              package: 'com.recent',
              lastUsed: daysAgo(89),
              foregroundMs: 1,
            ),
            AppUsage(
              package: 'com.harmless',
              lastUsed: daysAgo(300),
              foregroundMs: 1,
            ),
          ],
        );
        final lists = {
          'keyboards': ['com.keys/.Ime'],
        };
        expect(ids(phone(apps: apps, lists: lists, usage: usage)), [
          'unused:com.forgotten',
          // No record in 90 days is "not used in 90 days".
          'unused:com.never.listed',
        ]);
        // Without usage access nothing is known, so nothing is said.
        expect(ids(phone(apps: apps, lists: lists)), isEmpty);
        expect(
          ids(
            phone(
              apps: apps,
              lists: lists,
              usage: const UsageReport(granted: false),
            ),
          ),
          isEmpty,
        );
        // Usage access is on but Android refused the history: that is "not
        // known", never "nothing was used".
        final refusedHistory = phone(
          apps: apps,
          lists: lists,
          usage: const UsageReport(
            granted: true,
            appsError: 'IllegalStateException: no stats',
          ),
        );
        expect(ids(refusedHistory), isEmpty);
        expect(refusedHistory.lastUsed('com.forgotten'), isNull);
      },
    );

    test('an app with no icon is pointed out only with strong access', () {
      const microphone = 'android.permission.RECORD_AUDIO';
      const coarse = 'android.permission.ACCESS_COARSE_LOCATION';
      const sms = 'android.permission.RECEIVE_SMS';
      const callLog = 'android.permission.READ_CALL_LOG';
      final found = findFindings(
        phone(
          apps: [
            // No icon, and a lot of access.
            userApp(
              'com.helper',
              hasIcon: false,
              permissions: {
                callLog: true,
                sms: true,
                camera: true,
                microphone: true,
                coarse: true,
              },
            ),
            userApp('com.watcher', hasIcon: false),
            // No icon and nothing strong: a part of another app.
            userApp(
              'com.plugin',
              hasIcon: false,
              permissions: {internet: true},
            ),
            // Asked for the microphone and was not given it.
            userApp(
              'com.asked',
              hasIcon: false,
              permissions: {microphone: false},
            ),
            // With an icon the same access is an ordinary app.
            userApp('com.recorder', permissions: {microphone: true}),
            // Android did not say whether it has an icon: nothing is said.
            userApp(
              'com.unknown',
              hasIcon: null,
              permissions: {microphone: true},
            ),
            userApp(
              'com.system',
              hasIcon: false,
              system: true,
              permissions: {microphone: true},
            ),
            userApp(
              'com.off',
              hasIcon: false,
              enabled: false,
              permissions: {microphone: true},
            ),
          ],
          lists: {
            'accessibilityServices': ['com.watcher/.Service'],
            'deviceAdmins': ['com.watcher/.Admin'],
            'notificationListeners': ['com.watcher/.Listener'],
          },
        ),
      );
      final hidden = [
        for (final finding in found)
          if (finding.rule == Rule.hiddenApp) finding,
      ];
      expect(
        {for (final finding in hidden) finding.package: finding.detail},
        {
          'com.helper': 'location,microphone,camera,sms,callLog',
          'com.watcher': 'accessibility,deviceAdmin,notificationAccess',
        },
      );
      expect(StrongAccess.of(hidden.first.detail), [
        StrongAccess.location,
        StrongAccess.microphone,
        StrongAccess.camera,
        StrongAccess.sms,
        StrongAccess.callLog,
      ]);
      expect(StrongAccess.of(null), isEmpty);
      expect(StrongAccess.of('camera,later-kind'), [StrongAccess.camera]);
      // Costs 5 each and 10 at most, on top of what the access itself costs.
      expect(Rule.hiddenApp.points, 5);
      expect(Rule.hiddenApp.cap, 10);
    });

    group('an app not opened for 90 days that still moved data', () {
      const megabyte = 1000 * 1000;
      UsageReport usage({
        Map<int, int> wifi = const {},
        Map<int, int> mobile = const {},
        bool wifiOk = true,
        bool mobileOk = true,
        List<AppUsage> apps = const [],
      }) => UsageReport(
        granted: true,
        apps: apps,
        wifi: DataUse(ok: wifiOk, bytesByUid: wifi),
        mobile: DataUse(ok: mobileOk, bytesByUid: mobile),
      );
      List<String> quiet(PhoneSnapshot phone) => [
        for (final finding in findFindings(phone))
          if (finding.rule == Rule.quietData)
            '${finding.package}=${finding.detail}',
      ];

      test('is pointed out with the amount, Wi-Fi and mobile together', () {
        final apps = [
          userApp('com.quiet', uid: 10201),
          userApp('com.small', uid: 10202),
          userApp('com.silent', uid: 10203),
          userApp('com.opened', uid: 10204),
          userApp('com.new', uid: 10205, firstInstall: daysAgo(10)),
          userApp('com.old.visit', uid: 10206),
        ];
        final found = quiet(
          phone(
            apps: apps,
            usage: usage(
              wifi: {
                10201: 3 * megabyte,
                10202: megabyte - 1,
                10204: 50 * megabyte,
                10205: 50 * megabyte,
                10206: megabyte ~/ 2,
              },
              mobile: {10201: 400 * 1000, 10206: megabyte ~/ 2},
              apps: [
                AppUsage(
                  package: 'com.opened',
                  lastUsed: daysAgo(89),
                  foregroundMs: 1,
                ),
                AppUsage(
                  package: 'com.old.visit',
                  lastUsed: daysAgo(91),
                  foregroundMs: 1,
                ),
              ],
            ),
          ),
        );
        expect(found, ['com.old.visit=1000000', 'com.quiet=3400000']);
        expect(Rule.quietData.points, 2);
        expect(Rule.quietData.cap, 6);
      });

      test('says nothing where the amount or the last use is not known', () {
        final apps = [userApp('com.quiet', uid: 10201)];
        final data = {10201: 5 * megabyte};
        // No usage access.
        expect(quiet(phone(apps: apps)), isEmpty);
        expect(
          quiet(phone(apps: apps, usage: const UsageReport(granted: false))),
          isEmpty,
        );
        // Usage access is on but Android gave no data counts.
        expect(
          quiet(
            phone(apps: apps, usage: usage(wifiOk: false, mobileOk: false)),
          ),
          isEmpty,
        );
        // Or no history of use.
        expect(
          quiet(
            phone(
              apps: apps,
              usage: UsageReport(
                granted: true,
                appsError: 'IllegalStateException: no stats',
                wifi: DataUse(ok: true, bytesByUid: data),
              ),
            ),
          ),
          isEmpty,
        );
        // One of the two counts is enough to speak of what it shows, as a
        // floor: the plus says "at least".
        final mobileOnly = phone(
          apps: apps,
          usage: usage(mobile: data, wifiOk: false),
        );
        expect(quiet(mobileOnly), ['com.quiet=5000000+']);
        expect(mobileOnly.dataCountComplete, isFalse);
        expect(mobileOnly.dataUsed(apps.single), 5 * megabyte);
        // Nothing in the one count Android gave is not "no data".
        final wifiOnly = phone(apps: apps, usage: usage(mobileOk: false));
        expect(quiet(wifiOnly), isEmpty);
        expect(wifiOnly.dataCountComplete, isFalse);
        expect(
          phone(
            apps: apps,
            usage: usage(wifi: data),
          ).dataCountComplete,
          isTrue,
        );
      });

      test('leaves out apps that work unopened, and shared accounts', () {
        final apps = [
          userApp('com.keys', uid: 10201),
          userApp('com.tunnel', uid: 10202),
          userApp('com.reader', uid: 10203),
          // Two apps that Android counts as one.
          userApp('com.half.one', uid: 10204),
          userApp('com.half.two', uid: 10204),
          userApp('com.system', uid: 10205, system: true),
          userApp('com.quiet', uid: 10206),
        ];
        final snapshot = phone(
          apps: apps,
          lists: {
            'keyboards': ['com.keys/.Ime'],
            'vpnApps': ['com.tunnel'],
            'accessibilityServices': ['com.reader/.Service'],
          },
          usage: usage(
            wifi: {
              for (var uid = 10201; uid <= 10206; uid++) uid: 9 * megabyte,
            },
          ),
        );
        expect(quiet(snapshot), ['com.quiet=9000000']);
        expect(snapshot.dataUsed(apps[3]), isNull);
        expect(snapshot.dataUsed(apps[0]), 9 * megabyte);
        // An app Android counted nothing for moved nothing.
        expect(phone(apps: apps, usage: usage()).dataUsed(apps.last), 0);
      });

      test('an unused app with permissions gets both lines', () {
        final found = ids(
          phone(
            apps: [
              userApp('com.forgotten', uid: 10201, permissions: {camera: true}),
            ],
            usage: usage(wifi: {10201: 2 * megabyte}),
          ),
        );
        expect(found, ['quietData:com.forgotten', 'unused:com.forgotten']);
      });
    });

    test(
      'switched-off apps, system apps and ZT Privacy itself are left out',
      () {
        final found = ids(
          phone(
            apps: [
              userApp(
                'com.off',
                permissions: {backgroundLocation: true},
                enabled: false,
              ),
              userApp(
                'com.system.maps',
                permissions: {backgroundLocation: true},
                system: true,
              ),
              userApp(
                DeepModeReport.ownPackage,
                permissions: {usageAccessPermission: false},
              ),
            ],
            special: {
              usageAccessPermission: {DeepModeReport.ownPackage},
            },
          ),
        );
        expect(found, isEmpty);
      },
    );
  });

  group('tracker code', () {
    final maps = userApp('com.maps', permissions: {fineLocation: true});
    final notes = userApp('com.notes', permissions: {camera: true});
    final game = userApp('com.game');
    final asked = userApp('com.asked', permissions: {camera: false});

    /// Scan results: tracker ids by package, found in the app as it is.
    TrackerResults found(
      Map<InstalledApp, List<int>> apps, {
      Set<String> unreadable = const {},
    }) => TrackerResults(
      list: someTrackers(),
      apps: {
        for (final entry in apps.entries)
          entry.key.package: AppTrackers(
            lastUpdate: entry.key.lastUpdate,
            trackerIds: entry.value,
            unreadable: unreadable.contains(entry.key.package),
          ),
      },
    );

    List<Finding> about(PhoneSnapshot phone, TrackerResults trackers) =>
        findFindings(phone, trackers: trackers);

    test('counts where the app also holds a sensitive permission', () {
      final all = phone(apps: [maps, notes, game, asked]);
      final findings = about(
        all,
        found({
          maps: [adNetwork.id, appStats.id],
          // Holds nothing that tells it about its user.
          game: [adNetwork.id, mysteryKit.id],
          // Asked for the camera and did not get it.
          asked: [adNetwork.id],
          notes: [],
        }),
      );
      expect(findings.map((f) => f.id), ['trackerCode:com.maps']);
      expect(findings.single.detail, '2');
      expect(findings.single.label, 'Label of com.maps');
    });

    test('code that only reports crashes is not held against an app', () {
      final all = phone(apps: [maps, notes]);
      final findings = about(
        all,
        found({
          maps: [crashCatcher.id],
          notes: [crashCatcher.id, mysteryKit.id],
        }),
      );
      // Notes: the kit of no stated kind counts, the crash reporter not.
      expect(findings.map((f) => f.id), ['trackerCode:com.notes']);
      expect(findings.single.detail, '1');
    });

    test('nothing is said before an app was read, or when it could not '
        'be', () {
      final all = phone(apps: [maps, notes]);
      expect(findFindings(all), isEmpty);
      expect(about(all, found({})), isEmpty);
      expect(
        about(
          all,
          found(
            {
              maps: [adNetwork.id],
            },
            unreadable: {'com.maps'},
          ),
        ),
        isEmpty,
      );
    });

    test('results for an older version of the app do not count', () {
      final updated = userApp(
        'com.maps',
        permissions: {fineLocation: true},
        lastUpdate: maps.lastUpdate + 1,
      );
      final results = found({
        maps: [adNetwork.id],
      });
      expect(about(phone(apps: [updated]), results), isEmpty);
      expect(results.scanOf(updated), isNull);
      expect(results.of(updated), isNull);
    });

    test('the trackers of an app come by name; unknown numbers are left '
        'out', () {
      final results = found({
        maps: [appStats.id, 999, adNetwork.id],
      });
      expect(results.of(maps)!.map((t) => t.name), ['Ad Network', 'App Stats']);
    });

    test('two points an app, eight at most, and none once accepted', () {
      final apps = [
        for (var i = 0; i < 6; i++)
          userApp('com.app$i', permissions: {camera: true}),
      ];
      final results = found({
        for (final app in apps) app: [adNetwork.id],
      });
      final all = phone(apps: apps);
      expect(
        PrivacyReport(phone: all, accepted: const {}, trackers: results).score,
        92,
      );
      final report = PrivacyReport(
        phone: all,
        accepted: {
          for (final app in apps.skip(1)) 'trackerCode:${app.package}',
        },
        trackers: results,
      );
      expect(report.score, 98);
      expect(report.findings.length, 6);
    });

    test('system apps and switched-off apps are not counted', () {
      final system = userApp(
        'android.thing',
        permissions: {camera: true},
        system: true,
      );
      final off = userApp(
        'com.off',
        permissions: {camera: true},
        enabled: false,
      );
      final results = found({
        system: [adNetwork.id],
        off: [adNetwork.id],
      });
      expect(about(phone(apps: [system, off]), results), isEmpty);
    });
  });

  group('the score', () {
    test('each finding costs its points, up to the cap of its kind', () {
      final report = PrivacyReport(
        phone: phone(
          facts: {'global.adb_wifi_enabled': '1'},
          apps: [
            for (var i = 0; i < 5; i++)
              userApp('com.loc$i', permissions: {backgroundLocation: true}),
            userApp('com.reader'),
          ],
          lists: {
            'accessibilityServices': ['com.reader/.Service'],
          },
        ),
        accepted: const {},
      );
      // Wireless debugging 6, accessibility 6, location 5 x 4 capped at 12.
      expect(report.score, 100 - 6 - 6 - 12);
      expect(
        [
          for (final line in report.lines)
            (line.rule, line.open, line.deducted),
        ],
        [
          (Rule.wirelessDebugging, 1, 6),
          (Rule.accessibility, 1, 6),
          (Rule.backgroundLocation, 5, 12),
        ],
      );
    });

    test('a finding the user is fine with costs nothing and stays listed', () {
      final phoneNow = phone(
        facts: {'global.adb_wifi_enabled': '1'},
        apps: [
          userApp('com.weather', permissions: {backgroundLocation: true}),
        ],
      );
      final report = PrivacyReport(
        phone: phoneNow,
        accepted: {'backgroundLocation:com.weather', 'gone:com.removed'},
      );
      expect(report.score, 94);
      expect(report.open.map((f) => f.id), ['wirelessDebugging']);
      expect(report.accepted.map((f) => f.id), [
        'backgroundLocation:com.weather',
      ]);
      final line = report.lines.last;
      expect(
        (line.rule, line.open, line.accepted, line.deducted),
        (Rule.backgroundLocation, 0, 1, 0),
      );
    });

    test('the score never goes below zero', () {
      final report = PrivacyReport(
        phone: phone(
          facts: {
            'lock.deviceSecure': 'false',
            'build.securityPatch': '2024-01-01',
            'global.adb_enabled': '1',
            'global.adb_wifi_enabled': '1',
            'secure.lock_screen_allow_private_notifications': '1',
            'global.wifi_scan_always_enabled': '1',
          },
          apps: [
            for (var i = 0; i < 4; i++)
              userApp(
                'com.bad$i',
                targetSdk: 26,
                lastUpdate: daysAgo(900),
                permissions: {
                  backgroundLocation: true,
                  'android.permission.READ_SMS': true,
                  'android.permission.READ_CALL_LOG': true,
                },
              ),
          ],
          lists: {
            'accessibilityServices': [
              for (var i = 0; i < 4; i++) 'com.bad$i/.A',
            ],
            'deviceAdmins': [for (var i = 0; i < 4; i++) 'com.bad$i/.D'],
            'notificationListeners': [
              for (var i = 0; i < 4; i++) 'com.bad$i/.N',
            ],
          },
          special: {
            allFilesPermission: {for (var i = 0; i < 4; i++) 'com.bad$i'},
            overlayPermission: {for (var i = 0; i < 4; i++) 'com.bad$i'},
            installAppsPermission: {for (var i = 0; i < 4; i++) 'com.bad$i'},
            usageAccessPermission: {for (var i = 0; i < 4; i++) 'com.bad$i'},
          },
        ),
        accepted: const {},
      );
      expect(report.score, 0);
    });

    test('fix next: the heaviest first, and one app is named once', () {
      final report = PrivacyReport(
        phone: phone(
          facts: {'global.adb_wifi_enabled': '1'},
          apps: [
            userApp(
              'com.reader',
              permissions: {backgroundLocation: true},
              targetSdk: 28,
            ),
            userApp('com.weather', permissions: {backgroundLocation: true}),
            userApp('com.old', targetSdk: 28),
            userApp('com.older', targetSdk: 27),
          ],
          lists: {
            'accessibilityServices': ['com.reader/.Service'],
          },
        ),
        accepted: const {},
      );
      expect(report.fixNext().map((f) => f.id), [
        'wirelessDebugging',
        'accessibility:com.reader',
        'backgroundLocation:com.weather',
        'oldTarget:com.old',
      ]);
      expect(report.fixNext(2), hasLength(2));
      expect(report.forApp('com.reader').map((f) => f.rule), [
        Rule.accessibility,
        Rule.backgroundLocation,
        Rule.oldTarget,
      ]);
    });
  });

  group('reading the phone', () {
    test('special access: allowed, or left to the granted flag', () {
      expect(effectiveSpecialAccess(mode: 'allowed', grantedFlag: false), true);
      expect(
        effectiveSpecialAccess(mode: 'foreground', grantedFlag: false),
        true,
      );
      expect(effectiveSpecialAccess(mode: 'default', grantedFlag: true), true);
      expect(
        effectiveSpecialAccess(mode: 'default', grantedFlag: false),
        false,
      );
      expect(effectiveSpecialAccess(mode: 'errored', grantedFlag: true), false);
      expect(effectiveSpecialAccess(mode: 'ignored', grantedFlag: true), false);
      expect(
        effectiveSpecialAccess(
          mode: 'SecurityException: no',
          grantedFlag: true,
        ),
        false,
      );
    });

    test('a snapshot is put together from every part', () async {
      final probe = FakeProbe()
        ..mode = (query) => query.package == 'com.maps' ? 'allowed' : 'default';
      final snapshot = await readPhone(probe, now: () => now);
      expect(snapshot.takenAt, now);
      expect(snapshot.apps, hasLength(4));
      expect(snapshot.userApps.map((a) => a.package), [
        'com.maps',
        'com.camera',
        'com.notes',
      ]);
      expect(snapshot.fact('build.model'), 'Test Phone');
      expect(snapshot.flag('global.adb_enabled'), false);
      // Refused by Android: no value, and no guess.
      expect(snapshot.fact('secure.always_on_vpn_app'), isNull);
      expect(snapshot.listed('accessibilityServices'), {'com.reader'});
      expect(snapshot.listed('keyboards'), {'com.keys', 'com.other'});
      // com.maps asked and Android says allowed; android.system asked, the
      // answer is "default" and its granted flag is set.
      expect(snapshot.specialAccess[overlayPermission], {
        'com.maps',
        'android.system',
      });
      expect(snapshot.holdsSpecial(overlayPermission, 'com.maps'), isTrue);
      expect(snapshot.holdsSpecial(overlayPermission, 'com.notes'), isFalse);
      expect(snapshot.usageGranted, isFalse);
      expect(snapshot.lastUsed('com.maps'), isNull);
      expect(snapshot.errors, isEmpty);
    });

    test('one part failing leaves the rest; no app list is an error', () async {
      final broken = _BrokenParts();
      final snapshot = await readPhone(broken, now: () => now);
      expect(snapshot.apps, hasLength(4));
      expect(snapshot.facts, isEmpty);
      expect(snapshot.accessLists, isEmpty);
      expect(snapshot.usage, isNull);
      expect(snapshot.errors.keys, ['device', 'specialAccess', 'usage']);
      expect(findFindings(snapshot), isA<List<Finding>>());

      await expectLater(
        readPhone(FakeProbe()..appsFailure = StateError('no list')),
        throwsStateError,
      );
    });
  });

  group('the device checklist', () {
    Map<CheckId, DeviceCheck> checks(PhoneSnapshot phone) => {
      for (final check in deviceChecks(phone)) check.id: check,
    };

    test('a well kept phone: every line read is good or for information', () {
      final all = checks(phone());
      expect(all[CheckId.screenLock]!.state, CheckState.good);
      expect(all[CheckId.encryption]!.state, CheckState.good);
      expect(all[CheckId.encryption]!.value, 'active, per user');
      expect(all[CheckId.securityPatch]!.state, CheckState.good);
      expect(all[CheckId.securityPatch]!.value, '2026-11-01');
      expect(all[CheckId.usbDebugging]!.state, CheckState.good);
      expect(all[CheckId.wirelessDebugging]!.state, CheckState.good);
      expect(all[CheckId.developerOptions]!.state, CheckState.good);
      expect(all[CheckId.lockScreenContent]!.state, CheckState.good);
      expect(all[CheckId.wifiScanning]!.state, CheckState.good);
      // Empty until first switched on: read, and off.
      expect(all[CheckId.bluetoothScanning]!.state, CheckState.good);
      expect(all[CheckId.privateDns]!.state, CheckState.info);
      expect(all[CheckId.privateDns]!.value, 'off');
      expect(all[CheckId.vpn]!.value, 'off');
      // Not on this Android version.
      expect(all.containsKey(CheckId.advancedProtection), isFalse);
      expect(all.values.where((c) => c.state == CheckState.attention), isEmpty);
    });

    test('lines that need attention carry the finding they raise', () {
      final all = checks(
        phone(
          facts: {
            'lock.deviceSecure': 'false',
            'build.securityPatch': '2026-01-01',
            'global.adb_wifi_enabled': '1',
            'global.development_settings_enabled': '1',
            'secure.lock_screen_allow_private_notifications': '1',
            'network.vpnActive': 'true',
            'global.private_dns_mode': 'hostname',
            'global.private_dns_specifier': 'dns.example.net',
            'advancedProtection.enabled': 'false',
          },
        ),
      );
      expect(all[CheckId.screenLock]!.rule, Rule.noScreenLock);
      expect(all[CheckId.securityPatch]!.state, CheckState.attention);
      expect(all[CheckId.securityPatch]!.rule, Rule.oldSecurityPatch);
      expect(all[CheckId.wirelessDebugging]!.rule, Rule.wirelessDebugging);
      // Developer options are on because of debugging: shown, not counted.
      expect(all[CheckId.developerOptions]!.state, CheckState.info);
      expect(all[CheckId.developerOptions]!.rule, isNull);
      expect(all[CheckId.lockScreenContent]!.rule, Rule.lockScreenContent);
      expect(all[CheckId.vpn]!.value, 'on');
      expect(all[CheckId.privateDns]!.value, 'dns.example.net');
      expect(all[CheckId.advancedProtection]!.value, 'off');

      // Every line that needs attention matches a finding, and the reverse.
      final snapshot = phone(
        facts: {
          'lock.deviceSecure': 'false',
          'global.adb_enabled': '1',
          'global.wifi_scan_always_enabled': '1',
        },
      );
      expect(
        {
          for (final check in deviceChecks(snapshot))
            if (check.state == CheckState.attention) check.rule,
        },
        {for (final finding in findFindings(snapshot)) finding.rule},
      );
    });

    test('what Android refuses is shown as unknown, never as good', () {
      final all = checks(
        phone(
          refused: {
            'lock.deviceSecure',
            'global.adb_enabled',
            'secure.lock_screen_allow_private_notifications',
            'build.securityPatch',
            'encryption.status',
            'network.vpnActive',
          },
        ),
      );
      for (final id in [
        CheckId.screenLock,
        CheckId.usbDebugging,
        CheckId.lockScreenContent,
        CheckId.securityPatch,
        CheckId.encryption,
        CheckId.vpn,
      ]) {
        expect(all[id]!.state, CheckState.unknown, reason: id.name);
      }
    });

    test('the manual lines follow the kind of phone', () {
      final stock = checks(phone());
      expect(stock[CheckId.alwaysOnVpn]!.state, CheckState.manual);
      expect(stock[CheckId.advertisingId]!.state, CheckState.manual);
      expect(stock.containsKey(CheckId.autoReboot), isFalse);
      expect(stock.containsKey(CheckId.duressPin), isFalse);

      final graphene = checks(
        phone(
          facts: {
            'grapheneos.otherSensorsPermission':
                'android.permission.OTHER_SENSORS',
          },
        ),
      );
      expect(graphene.containsKey(CheckId.advertisingId), isFalse);
      for (final id in [
        CheckId.alwaysOnVpn,
        CheckId.autoReboot,
        CheckId.usbPort,
        CheckId.wifiAutoOff,
        CheckId.bluetoothAutoOff,
        CheckId.pinScrambling,
        CheckId.duressPin,
        CheckId.networkSensors,
      ]) {
        expect(graphene[id]!.state, CheckState.manual, reason: id.name);
      }
      // Read lines first, then the ones to look at, in the order written.
      final order = deviceChecks(phone()).map((c) => c.id.manual).toList();
      expect(order, [...order]..sort((a, b) => a == b ? 0 : (a ? 1 : -1)));
    });
  });

  test('Android versions by target level', () {
    expect(androidVersionOf(28), '9');
    expect(androidVersionOf(29), '10');
    expect(androidVersionOf(32), '12L');
    expect(androidVersionOf(33), '13');
    expect(androidVersionOf(37), '17');
    expect(androidVersionOf(0), '?');
  });
}

/// A phone where everything but the app list fails.
class _BrokenParts extends FakeProbe {
  @override
  Future<List<ProbeValue>> device() async => throw StateError('device');

  @override
  Future<Map<String, AccessList>> specialAccess() async =>
      throw StateError('lists');

  @override
  Future<UsageReport> usage() async => throw StateError('usage');
}
