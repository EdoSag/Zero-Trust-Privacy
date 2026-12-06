import 'package:zero_trust_core/zero_trust_core.dart';

import '../phone/phone_snapshot.dart';
import '../probe/device_probe.dart';

/// What an alternative is known for. Each is a plain fact about the app,
/// shown as a short line under its name.
enum AlternativeTrait {
  /// A ZT app: sealed on the phone before it syncs.
  zt,
  openSource,
  noAccount,
  noAds,
  endToEnd,

  /// Works without the internet (most of these never ask for it).
  offline,
}

/// An app that does the same job as another one with less about the person
/// leaving the phone. From a short list inside the app: nothing is looked
/// up.
class Alternative {
  const Alternative({
    required this.name,
    required this.package,
    required this.url,
    required this.traits,
  });

  /// A ZT app, by its suite id.
  factory Alternative.zt(ZtSuiteApp app) => Alternative(
    name: 'ZT ${app.name}',
    package: app.androidPackage,
    url: app.installUrl,
    traits: const [
      AlternativeTrait.zt,
      AlternativeTrait.openSource,
      AlternativeTrait.noAds,
    ],
  );

  final String name;
  final String package;

  /// Its own website, where it can be read about and installed.
  final Uri url;
  final List<AlternativeTrait> traits;

  bool get isZt => traits.contains(AlternativeTrait.zt);
}

/// One installed app and what could take its place.
class AppAlternatives {
  const AppAlternatives(this.app, this.alternatives);

  final InstalledApp app;
  final List<Alternative> alternatives;
}

const _open = AlternativeTrait.openSource;
const _noAccount = AlternativeTrait.noAccount;
const _noAds = AlternativeTrait.noAds;
const _e2e = AlternativeTrait.endToEnd;
const _offline = AlternativeTrait.offline;

Alternative _other(
  String name,
  String package,
  String url,
  List<AlternativeTrait> traits,
) => Alternative(
  name: name,
  package: package,
  url: Uri.parse(url),
  traits: traits,
);

final _firefox = _other(
  'Firefox',
  'org.mozilla.firefox',
  'https://www.mozilla.org/firefox/',
  const [_open],
);
final _organicMaps = _other(
  'Organic Maps',
  'app.organicmaps',
  'https://organicmaps.app',
  const [_open, _noAccount, _noAds, _offline],
);
final _osmAnd = _other('OsmAnd', 'net.osmand', 'https://osmand.net', const [
  _open,
  _noAccount,
  _offline,
]);
final _signal = _other(
  'Signal',
  'org.thoughtcrime.securesms',
  'https://signal.org',
  const [_open, _e2e, _noAds],
);
final _protonMail = _other(
  'Proton Mail',
  'ch.protonmail.android',
  'https://proton.me/mail',
  const [_open, _noAds],
);
final _thunderbird = _other(
  'Thunderbird',
  'net.thunderbird.android',
  'https://www.thunderbird.net/mobile/',
  const [_open, _noAds],
);
final _joplin = _other(
  'Joplin',
  'net.cozic.joplin',
  'https://joplinapp.org',
  const [_open, _noAds],
);
final _tasksOrg = _other('Tasks.org', 'org.tasks', 'https://tasks.org', const [
  _open,
  _noAccount,
]);
final _fossifyCalendar = _other(
  'Fossify Calendar',
  'org.fossify.calendar',
  'https://www.fossify.org',
  const [_open, _noAccount, _noAds, _offline],
);
final _fossifyContacts = _other(
  'Fossify Contacts',
  'org.fossify.contacts',
  'https://www.fossify.org',
  const [_open, _noAccount, _noAds, _offline],
);
final _fossifyGallery = _other(
  'Fossify Gallery',
  'org.fossify.gallery',
  'https://www.fossify.org',
  const [_open, _noAccount, _noAds, _offline],
);
final _florisBoard = _other(
  'FlorisBoard',
  'dev.patrickgold.florisboard',
  'https://florisboard.org',
  const [_open, _noAds, _offline],
);
final _heliBoard = _other(
  'HeliBoard',
  'helium314.keyboard',
  'https://github.com/Helium314/HeliBoard',
  const [_open, _noAds, _offline],
);
final _aegis = _other(
  'Aegis',
  'com.beemdevelopment.aegis',
  'https://getaegis.app',
  const [_open, _noAccount, _noAds, _offline],
);
final _jitsi = _other(
  'Jitsi Meet',
  'org.jitsi.meet',
  'https://jitsi.org/meet',
  const [_open, _noAccount],
);

/// Groups of apps that do one job, and what could take their place. ZT
/// apps first.
final List<(List<String>, List<Object>)> _groups = [
  // Browsers.
  (
    [
      'com.android.chrome',
      'com.microsoft.emmx',
      'com.opera.browser',
      'com.sec.android.app.sbrowser',
    ],
    [ZtSuite.browser, _firefox],
  ),
  // Maps.
  (['com.google.android.apps.maps', 'com.waze'], [_organicMaps, _osmAnd]),
  // Chats.
  (
    [
      'com.whatsapp',
      'com.facebook.orca',
      'com.viber.voip',
      'org.telegram.messenger',
    ],
    [ZtSuite.messages, _signal],
  ),
  // Email.
  (
    [
      'com.google.android.gm',
      'com.microsoft.office.outlook',
      'com.yahoo.mobile.client.android.mail',
    ],
    [ZtSuite.mail, _protonMail, _thunderbird],
  ),
  // Notes.
  (
    [
      'com.google.android.keep',
      'com.evernote',
      'com.microsoft.office.onenote',
      'com.samsung.android.app.notes',
    ],
    [ZtSuite.notes, _joplin],
  ),
  // Tasks.
  (
    ['com.google.android.apps.tasks', 'com.microsoft.todos', 'com.todoist'],
    [ZtSuite.tasks, _tasksOrg],
  ),
  // Calendars.
  (
    ['com.google.android.calendar', 'com.samsung.android.calendar'],
    [ZtSuite.calendar, _fossifyCalendar],
  ),
  // Contacts.
  (
    ['com.google.android.contacts', 'com.samsung.android.app.contacts'],
    [ZtSuite.contacts, _fossifyContacts],
  ),
  // Calls and caller id.
  (
    ['com.google.android.dialer', 'com.truecaller'],
    [ZtSuite.phone, ZtSuite.contacts],
  ),
  // Photos.
  (
    ['com.google.android.apps.photos', 'com.sec.android.gallery3d'],
    [ZtSuite.gallery, _fossifyGallery],
  ),
  // Keyboards.
  (
    [
      'com.google.android.inputmethod.latin',
      'com.touchtype.swiftkey',
      'com.samsung.android.honeyboard',
    ],
    [ZtSuite.keyboard, _florisBoard, _heliBoard],
  ),
  // Sign-in codes.
  (
    [
      'com.google.android.apps.authenticator2',
      'com.azure.authenticator',
      'com.authy.authy',
    ],
    [ZtSuite.authenticator, _aegis],
  ),
  // Fitness.
  (
    [
      'com.google.android.apps.fitness',
      'com.sec.android.app.shealth',
      'com.fitbit.FitbitMobile',
      'com.strava',
    ],
    [ZtSuite.fitness],
  ),
  // Family location.
  (['com.life360.android.safetymapd'], [ZtSuite.family]),
  // Video calls.
  (['us.zoom.videomeetings'], [_jitsi]),
  // Assistants.
  (
    ['com.google.android.apps.googleassistant', 'com.google.android.apps.bard'],
    [ZtSuite.assist],
  ),
];

/// What could take [package]'s place, leaving out what is already on the
/// phone and ZT apps that are not out yet.
List<Alternative> alternativesFor(String package, Set<String> installed) {
  for (final (packages, options) in _groups) {
    if (!packages.contains(package)) continue;
    return [
      for (final option in options)
        if (option is ZtSuiteApp && option.available)
          Alternative.zt(option)
        else if (option is Alternative)
          option,
    ].where((a) => !installed.contains(a.package)).toList();
  }
  return const [];
}

/// The apps on [phone] that have an alternative, by name.
List<AppAlternatives> phoneAlternatives(PhoneSnapshot phone) {
  final installed = {for (final app in phone.apps) app.package};
  final found = [
    for (final app in phone.apps)
      if (alternativesFor(app.package, installed) case final list
          when list.isNotEmpty)
        AppAlternatives(app, list),
  ];
  found.sort(
    (a, b) => a.app.label.toLowerCase().compareTo(b.app.label.toLowerCase()),
  );
  return found;
}
