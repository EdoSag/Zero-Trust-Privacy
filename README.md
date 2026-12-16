# Zero-Trust Privacy

A privacy dashboard for the [Zero-Trust apps](https://zerotrust.bz). On the
phone it is called **ZT Privacy**; in stores and on release pages,
**Zero-Trust Privacy**.

It will show, on one screen, how private the phone and the accounts are and
what to fix first: which apps hold which permissions, which apps carry tracker
code, whether an account was part of a breach, the state of the Zero-Trust
account, and a checklist of device settings. Every check runs on the phone.
The list of installed apps never leaves it.

## Where it stands

The first part of the dashboard is here:

- **Privacy score**, 0 to 100, with every point listed. Each thing found takes
  points off, up to a limit for its kind, so that twenty unused apps cannot
  drown a missing screen lock. A finding you mark "I'm fine with this" stops
  counting.
- **Fix next**: the findings that cost the most, each with a plain explanation
  and a button that opens the Android screen where it is changed. Back in the
  app, the phone is read again and the score follows.
- **Apps and permissions**, both ways round: which apps hold a permission or a
  special access (accessibility, device admin, notification access, all files,
  display over other apps, installing apps, usage access), and what one app
  holds, who installed it and when it was last used.
- **Device checklist**: what the phone says about itself (screen lock, security
  update, debugging, lock screen, scanning, Private DNS, VPN), then the
  settings Android keeps from apps, to look at and tick off by hand. On
  GrapheneOS that part has a section of its own.

- **Trackers**: which apps contain code from known advertising, analytics
  and similar kits. The app reads the class names inside each installed app,
  on the phone, and compares them with
  [Exodus Privacy](https://exodus-privacy.eu.org/)'s list, which ships inside
  the app. Nothing is looked up online. Apps are read in the background, one
  at a time, and only again after they are updated. The lists go both ways
  round: what one app contains, and which apps contain one tracker. The
  wording is "contains code from": finding the code does not prove that it
  runs, and code with scrambled names cannot be seen. It costs points only
  where the app also holds a permission that tells it something about you,
  and never for code that only reports crashes.

- **What changed**: each time the app opens it compares the apps with the
  last time. A newly installed app that contains tracker code is listed, and
  so is an update that brought tracker code, dropped some, or started asking
  for a sensitive permission. The first look at a phone is the starting
  point, not a change, and a newer tracker list is never told as a change in
  an app. The dashboard counts what is new since the list was last opened.
  It also tells when access is switched on for an app with no update at
  all: a new accessibility service, device admin, notification access,
  keyboard or always-on VPN, special access such as drawing over other
  apps, or a sensitive permission newly allowed. A permission Android takes
  back and gives again (allowed only this time, or while in use) is told
  once. A list Android does not give at one look changes nothing, and
  access Android had never answered about starts at its first answer.

- **Daily check** (switch on the What changed page, off until switched on):
  once a day, also while the app is locked, Android runs the same
  comparison in the background (the core's background jobs on Android's
  JobScheduler, `DailyCheck.kt` and `dailyCheck` in `lib/main.dart`) and
  posts one notification that says how many changes are new, never which
  apps. To run while locked, the results
  are then sealed with a key kept in this phone's keystore instead of the
  account's key; switching the check off moves them back. They stay on the
  phone either way. While the app is open with its results, the check waits
  an hour, so the two never write the same file at once.

- **Breach watch**: pick the services you use, and the app says which of
  them were breached, when, what leaked and what to do about it. Each breach
  stays on the list until you mark "I dealt with this". The list of known
  breaches comes from [Have I Been Pwned](https://haveibeenpwned.com/); the
  comparison with your services happens on the phone. A site that is in no
  breach yet can be watched too. **Check a password** says whether a
  password shows up in known breaches without the password leaving the
  phone.

- **Apps with no icon, and apps that move data unopened**: an app that
  cannot be opened from the app list and still holds strong access (an
  accessibility service, device admin, notification access, location,
  microphone, camera, text messages or the call log) is pointed out, in
  plain words and with no verdict: many such apps are parts of other apps.
  With Usage access on, so is an app that was not opened for 90 days and
  still sent and received data in that time (1 MB or more), with the
  amount. Android says how much, never what or to whom. An app's page
  shows both facts.

- **Check an APK before installing it**: share an APK file to ZT Privacy,
  or pick one from its dashboard. Without installing it, the app shows who
  signed it (the key's SHA-256 fingerprint, to compare with the one its
  maker publishes), the strong access it can ask for (accessibility,
  notification access, device admin, keyboard, VPN), its permissions and
  the tracker code in it. When the same app is installed, it also says
  whether the file comes from the same signing key, whether it is older,
  and which permissions are new. The file is copied into the app's own
  folder to be read and deleted when the page closes; nothing is sent.

- **Tools** (a door on the dashboard):
  - *Photo check*: share a photo to ZT Privacy, or pick one. It shows what
    the photo carries (where it was taken, when, the phone and lens, names
    and serial numbers, and parts that can hold more, such as the video of
    a motion photo) and makes a copy without any of it, to share or save.
    JPEG, PNG and WebP are cleaned part by part without touching the
    picture (only which way is up is kept); HEIC and AVIF are drawn again as
    a JPEG. The copy is read again to make sure nothing is left. The photo
    and the copy are kept in the app's own folder and deleted when the page
    closes; the original is not changed.
  - *Link cleaner*: share a link (or paste one) and the tracking parts come
    out: `utm_` parts, click ids such as `fbclid` and `gclid`, share ids on
    YouTube, Spotify, Instagram and others, Amazon's `ref=` path, and
    Google, Facebook and other redirect wrappers. Only parts known to track
    are taken out, so the link still opens the same page. The link is never
    opened or looked up.
  - *Block trackers with Private DNS*: how Android's Private DNS can block
    tracker servers without taking the VPN slot, three free services
    (AdGuard DNS, AdGuard DNS Family, DNS4EU), and a test that looks up five
    tracker servers and `zerotrust.bz` with the phone's own DNS to show
    whether blocking works.
  - *Friendlier apps*: for apps on the phone that a short list inside the
    app knows (browsers, maps, chats, email, notes, keyboards and others),
    apps that do the same job and send less about you, ZT apps first, with
    what each is known for (open source, no account, no ads, end-to-end
    encrypted, works without internet). Also on each app's page. Matched on
    the phone; a tap opens the alternative's website.
  - *Old accounts*: where and how to close an account, from the
    [JustDeleteMe](https://github.com/jdm-contrib/jdm) list (MIT licence,
    about 2,700 sites, inside the app, so a search never leaves the phone).
    Services in Breach watch come first. Each site shows how hard closing
    is, its notes and a link to its page. For any service, the app writes a
    request letter: a copy of my data or deletion, under the GDPR or the
    Israeli Privacy Protection Law, in English or Hebrew. The letter is
    made on the phone and sent only by the person, by email, share or copy.

- **Camera, mic and location** (deep mode, a door on the dashboard): from
  Android's own record, the last time each app used the camera,
  microphone, location or contacts, whether it is using one now, and when
  Android refused one. Android lets an app read that record only after a
  one-time step on a computer (`adb shell pm grant
  dev.sagron.zerotrustprivacy android.permission.GET_APP_OPS_STATS`); the
  page walks through it and, without a computer, opens Android's privacy
  settings, whose Privacy dashboard shows the last 24 hours. Each app's
  page shows its own lines.

- **ZT account** (a door on the dashboard): where the account is signed in
  (each ZT app signs in on its own; an app that says what it is shows by
  name, "This app on this phone" is marked), with ending one sign-in,
  ending the ones not used for 90 days, or signing out everywhere else;
  how much each app keeps on the server (sealed, so only sizes and dates);
  the shared spaces the account is in and how many people are in each, its
  open invite links, Family circles holding its place, and the links
  anyone can open (Family trip links, Calendar booking pages and polls).
  Findings on top: a pending deletion, old sign-ins, answered invites
  waiting to be let in, the recovery key not yet marked as kept, and open
  invite links. Needs the Core migration `20261206090000_account_overview`.
  Then the other ZT apps on this phone and how each locks: how soon, never,
  or staying unlocked after closing, fingerprint unlock, screenshots
  allowed, without an account. An app answers this only to apps signed with
  the same key, through Core's status hook (Core after 1.3.0); an older
  app shows "Update it to see how it locks".

- **ZT Tasks** (when it is on the phone): "Fix later in ZT Tasks" on a
  finding, and "Remind me in ZT Tasks" on a request letter, open ZT Tasks'
  editor filled in (a text share sent only to ZT Tasks, with the day as
  `bz.zerotrust.extra.DUE`; needs ZT Tasks 0.15.0). A finding is due in a
  week; a letter one month after it is written under the GDPR, 30 days
  otherwise. Nothing is saved until Save in ZT Tasks, where the task is
  kept like any other task (encrypted, synced).

- **Score over time** (on the score page): a line of the score, one point a
  day the app was opened, and a monthly report: the score now and about a
  month ago, what was fixed and what came up since. A check-up reminder
  (needs the daily check) sends one notification a month that only says
  it's time for a look.

- **Home screen widget**: the score and how many things there are to look
  at, with the day it was checked, in the app's language. Never which
  ones or which apps. Tapping it opens the app. It is updated when the app
  is opened; signing out sets it back to "open the app".

- **For other ZT apps on this phone**: the same score and how many things
  are open (never which, never an app), with when it was worked out, at
  `content://dev.sagron.zerotrustprivacy.summary/summary` as key/value rows
  (`score`, `open`, `checked_at` in ms, `summary` = 1). Answered only to
  apps signed with the same key (`PrivacySummary.kt`); kept on the phone,
  cleared at sign-out. ZT Quests' privacy quest and ZT Family's circle read
  it.

Still to come: a check of an email address against breaches, and each ZT
app's own lock and status on this phone.

### What leaves the phone

The app signs in to the shared Zero-Trust account, like the other apps. The
only thing it stores there is one small item per phone: the findings you said
you are fine with and the checks you ticked. It is encrypted on the phone
before it is stored or sent, so the server cannot read it.

The services you watch in Breach watch, and the breaches you marked as dealt
with, are stored the same way: one sealed item per service, so that they
follow the account to its other phones. The part of an item the server can
read is a random id; the service's name is inside the sealed part.

What the app reads about the phone (the list of apps, their permissions, the
settings, when apps were used, and in deep mode when they used the camera,
microphone, location or contacts) is read fresh each time the app opens, kept in
memory only, and never sent anywhere.

When it signs in, the app tells the account server its name, version and
system (`ZT Privacy/0.19.0 (android)`, nothing about the phone itself), so
the ZT account page can name it in the list of sign-ins. That page asks the
server only for the account's own records, as counts, sizes and dates.
How the other ZT apps lock is asked of them on the phone (`SuiteStatus.kt`),
read fresh each time and never kept or sent.

The DNS test of the Tools page, only when you press "Test blocking", looks
up five tracker server names and `zerotrust.bz` with the phone's own DNS
(the Private DNS service, when one is set). Nothing is fetched from them.

What the tracker scan found is kept between two openings of the app, so that
hundreds of apps are not read again each time. With it are kept the list of
what changed (the newest 200), and which sensitive permissions each app asked
for at the last look, which is what the next look is compared with. All of it
is in one file in the app's own folder on the phone, sealed with a key made
from the account's key, and it is not part of the account: it is never
synced, not even encrypted. Another account on the same phone starts with an
empty file.

The score line is kept in the same file: one point a day (the date, the
score and how many things are open) for up to 400 days, and, for the
monthly report, which findings were open on the recent days and on the
first day of each older month. Like the rest of the file it stays on the
phone.

While a home screen widget is placed, the app keeps the widget's few words
(the score, how many things to look at, the day) in Android's own storage
for the app, so the home screen can draw them. They are removed when the
last widget is removed.

### Breach watch and Have I Been Pwned

Breach watch asks [Have I Been Pwned](https://haveibeenpwned.com/) three
things, none of which needs a key or says who is asking:

- The public list of known breaches (`/api/v3/breaches`). It is the same
  list for everyone. Which services you watch is never sent: the list is
  held against them on the phone. Nothing is fetched before you press
  "Download the list" for the first time.
- The breach added last (`/api/v3/latestBreach`), when the app is opened and
  the last look was more than a day ago. Only when that one is new is the
  whole list fetched again, and once a week in any case, because entries are
  sometimes corrected.
- For "Check a password": the first five characters of the password's SHA-1
  hash (`api.pwnedpasswords.com/range/`), with padding switched on. The
  service answers with every hash ending it knows for those five characters
  and the comparison happens on the phone. Neither the password nor its hash
  is sent or kept.

Each request says only which app it comes from
(`ZeroTrustPrivacy/<version>`). The list is kept as a plain file in the
app's own folder: it is public data. The breach data is under the
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/)
licence, and the app names and links Have I Been Pwned wherever it shows it.
The descriptions of breaches are shown as Have I Been Pwned wrote them, in
English.

### The tracker list

`assets/trackers/exodus_trackers.json` is made from the Exodus Privacy
tracker database, which is under the Open Database License (ODbL 1.0). See
`assets/trackers/NOTICE.md` for the credit, what was changed, and where the
copy came from. To take a newer list, save
`https://reports.exodus-privacy.eu.org/api/trackers` to a file and run
`dart run tool/build_tracker_list.dart <file> <date>`. The app itself never
calls Exodus Privacy's servers; the only link to them is a button on a
tracker's page that opens their description of it in the browser.

The build fails if the app's own list of Android permissions grows beyond the
ones written down in `.github/workflows/android-apk.yml`.

### The phone test

Under Settings there is a **Phone test**. It answers what Android, and
GrapheneOS in particular, lets an ordinary app read without root, and is how a
new Android version or another phone gets checked. Six steps on one screen:

1. **Read the phone.** Installed apps with their permissions, who holds
   special access, and the settings a privacy check looks at.
2. **Usage access** (optional). When each app was last used.
3. **Deep mode** (optional, needs a computer). Whether a one-time command from
   a computer unlocks the history of which app used the camera, microphone or
   location.
4. **Tracker scan.** Reads the class names inside each installed app, on the
   phone, and looks for the trackers of the Exodus Privacy list. The point of
   this step is the time a full scan takes.
5. **Android's own screens.** Which system screens the app is allowed to open.
6. **Send the results.** A summary with counts only, no app names, to share
   or copy. A full report with one line per app can be saved to Downloads.

## Install

Android: get the latest signed APK from this repository's
[Releases](https://github.com/EdoSag/Zero-Trust-Privacy/releases/latest),
or from [zerotrust.bz/install](https://zerotrust.bz/install/#privacy),
which also shows each file's SHA-256, the signing fingerprint and an
Obtainium link. GitHub Releases are the main way the apps are published.

Every Zero-Trust app is signed with the same key, and Android only installs an
update signed with it.

## Layout

| Path | What is there |
|---|---|
| `android/app/src/main/kotlin/` | The Android side: `DeviceProbe.kt` reads the phone, `AppOpsReader.kt` is deep mode, `MainActivity.kt` opens system screens, `SuiteStatus.kt` asks the other ZT apps how they lock. |
| `lib/probe/` | The Dart side of the same calls. |
| `lib/phone/` | One reading of the phone, and the trips to Android's settings and back. |
| `lib/rules/` | What counts as a finding, the score, and the device checklist. No screens, no Android: plain rules with tests. |
| `lib/choices/` | "I'm fine with this" and the ticked checks, kept encrypted in the account. |
| `lib/ui/` | The screens. |
| `lib/app/` | Sign-in and lock, on the shared Zero-Trust core (which also starts the app and handles the links in account emails). |
| `lib/scan/` | Reading an app's code for tracker names: the zip and DEX readers, the tracker list, the background reader. |
| `lib/breaches/` | Breach watch: the list of breaches and how it is kept up to date, the questions to Have I Been Pwned, the watched services (encrypted in the account), the password check. |
| `lib/account/` | The ZT account page's records: sign-ins, what the server keeps and shares, and the findings. |
| `lib/tools/` | Photo check, link cleaner and the DNS test (`PhotoTools.kt` and `DnsTest.kt` on the Android side). |
| `lib/alternatives/` | The list of friendlier apps and what each is known for. |
| `lib/accounts/` | Old accounts: the list of where to close them, and the data request letters. |
| `lib/deep/` | Deep mode: Android's record of camera, microphone, location and contacts use. |
| `lib/tasks/` | Handing a finding or a letter reminder to ZT Tasks (`TasksHandoff.kt` on the Android side). |
| `lib/history/` | The score line and the monthly report. |
| `lib/widget/` | What the home screen widget shows (`ScoreWidget.kt` on the Android side). |
| `lib/trackers/` | Which apps to read and when, what changed since the last look, and the file both are kept in on the phone. |
| `lib/report/` | The phone test's reports. |
| `assets/trackers/`, `tool/` | The tracker list, its licence notice, and the tool that makes it. |
| `assets/accounts/` | The JustDeleteMe list of where to close accounts and its licence notice (made by `tool/build_account_list.dart`). |
| `lib/l10n/` | English and Hebrew. |

## Building

Flutter 3.47.9.

The app reads the address of the Zero-Trust account service from a `.env`
file, which is not committed. The build on GitHub writes it; for a local build
copy the two public values from `.github/workflows/android-apk.yml`.

```
flutter pub get
flutter analyze
flutter test test/
flutter build apk --release --target-platform android-arm64
```

Every pull request builds an APK you can download from its checks page. A
push to `main` publishes a signed APK as a GitHub release.

Before the build, the suite's release checks run (`dart run zt_release_checks
--app privacy`, from Zero-Trust-Core): keys, sync, sign-in, app setup and the
database rules. After it, the build reads its own APK for tracker code with
the same list and rules the app uses on other apps
(`dart run zt_release_checks:zt_tracker_check <apk>`), and fails if it finds
any. The APK's permissions are checked against a fixed list in the same
step that builds it.

## Branches and releases

Work happens on `Dev`: pull requests target `Dev`, never `main`, and get a
test build. A release is one `Dev` → `main` pull request. What a push to
`main` builds and publishes is described under Building above.

## Support and security

- Help centre: [zerotrust.bz/help](https://zerotrust.bz/help/). Questions and
  account deletion: support@zerotrust.bz.
- Security problems: please report them privately to cyber@zerotrust.bz. What
  the encryption does and doesn't protect against is on
  [zerotrust.bz/security](https://zerotrust.bz/security/).
- [Privacy policy](https://zerotrust.bz/privacy/) and
  [terms](https://zerotrust.bz/terms/).

## Support the project

The Zero-Trust apps are free and open source, built by one developer. If they're
useful to you, you can sponsor the work on
[GitHub Sponsors](https://github.com/sponsors/EdoSag), once or every month.
Sponsoring is a thank-you, not a purchase: it doesn't unlock features or change
your account. More on [zerotrust.bz/support](https://zerotrust.bz/support/#sponsor).

## License

Copyright (C) 2026 Edo Sagron (https://zerotrust.bz)

Zero-Trust is open source under the [GNU Affero General Public License v3.0](LICENSE)
(AGPL-3.0-only), the same licence Signal uses.

- You may use, study, change and share the code, including in your own projects.
- If you share a changed version, or run it for other people over a network, you must
  publish your full source code under the same licence.
- This program comes with no warranty; see the licence for details.

Third-party libraries keep their own licences; the app lists them under
Settings > Open-source licences.

### Name and logo

The AGPL covers the code, not the brand. "Zero-Trust", "ZT", the app names and icons are
reserved. If you publish a fork, give it a different name and icon so nobody mistakes it
for an official Zero-Trust app.

### Servers

The official apps use the Zero-Trust servers. A fork must use its own backend (for
example its own Supabase project) and must not connect to the official servers.

### Contributing

Pull requests are welcome. By sending one you agree that your contribution is licensed
under the AGPL-3.0 and that the copyright holder may also license it under other terms,
including commercially. This keeps the project able to offer paid plans and other licences.
