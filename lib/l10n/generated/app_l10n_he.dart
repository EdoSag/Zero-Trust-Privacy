// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppL10nHe extends AppL10n {
  AppL10nHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'ZT Privacy';

  @override
  String get phoneTestTitle => 'בדיקת טלפון';

  @override
  String buildLabel(String build) {
    return 'גרסת בנייה $build';
  }

  @override
  String get intro =>
      'הבדיקה הזו בודקת מה הטלפון הזה מאפשר ל-ZT Privacy לקרוא. מה שנקרא נשאר בטלפון, אלא אם משתפים אותו בעצמך. יש להריץ את השלבים ואז לשלוח את הסיכום.';

  @override
  String get stepReadTitle => '1. קריאת הטלפון';

  @override
  String get stepReadBody =>
      'מציג את האפליקציות המותקנות וההרשאות שלהן, למי יש גישה מיוחדת, ואת ההגדרות שבדיקת פרטיות מסתכלת עליהן.';

  @override
  String get readButton => 'קריאת הטלפון';

  @override
  String get readAgainButton => 'קריאה חוזרת';

  @override
  String get reading => 'קורא…';

  @override
  String appsLine(int total, int user) {
    return '$total אפליקציות, $user מהן שלך';
  }

  @override
  String settingsLine(int ok, int total) {
    return 'הגדרות שנקראו: $ok מתוך $total';
  }

  @override
  String accessListsLine(int ok, int total) {
    return 'רשימות גישה מיוחדת שנקראו: $ok מתוך $total';
  }

  @override
  String networkOffLine(int count) {
    return 'אפליקציות שהרשת כבויה אצלן: $count';
  }

  @override
  String stepFailed(String error) {
    return 'השלב נכשל: $error';
  }

  @override
  String get stepUsageTitle => '2. גישה לנתוני שימוש (לא חובה)';

  @override
  String get stepUsageBody =>
      'מראה מתי כל אפליקציה הייתה בשימוש לאחרונה וכמה נתונים העבירה. מפעילים את ZT Privacy ברשימה וחוזרים לכאן.';

  @override
  String usageOn(int count) {
    return 'הגישה לנתוני שימוש פועלת. אפליקציות עם זמן שימוש אחרון: $count';
  }

  @override
  String get usageOff => 'הגישה לנתוני שימוש כבויה.';

  @override
  String get openUsageAccess => 'פתיחת גישה לנתוני שימוש';

  @override
  String get checkAgain => 'בדיקה חוזרת';

  @override
  String get stepDeepTitle => '3. מצב עמוק (לא חובה, דורש מחשב)';

  @override
  String get stepDeepBody =>
      'אנדרואיד מסתיר איזו אפליקציה השתמשה במצלמה, במיקרופון או במיקום. מחשב יכול לפתוח את זה פעם אחת. מחברים את הטלפון עם ניפוי באגים ב-USB פועל, מריצים את הפקודה הזו, ואז מכבים שוב את ניפוי הבאגים.';

  @override
  String get copyCommand => 'העתקת הפקודה';

  @override
  String get copied => 'הועתק';

  @override
  String get deepNotGranted => 'עדיין לא נפתח.';

  @override
  String deepGrantedWorks(int count) {
    return 'נפתח, ואפשר לקרוא את ההיסטוריה: $count שורות.';
  }

  @override
  String get deepGrantedBlocked =>
      'נפתח, אבל אנדרואיד עדיין סירב לתת את ההיסטוריה. הפרטים נמצאים בסיכום.';

  @override
  String get stepScanTitle => '4. סריקת רכיבי מעקב';

  @override
  String get stepScanBody =>
      'קורא את שמות המחלקות בתוך כל אחת מהאפליקציות שלך ומחפש ערכות מעקב ופרסום מוכרות. כך נמדד כמה זמן לוקחת סריקה מלאה.';

  @override
  String get scanNeedsApps => 'קודם יש לקרוא את הטלפון.';

  @override
  String get startScan => 'התחלת הסריקה';

  @override
  String get stopScan => 'עצירה';

  @override
  String scanProgress(int done, int total, String seconds) {
    return '$done מתוך $total אפליקציות, $seconds שניות';
  }

  @override
  String scanDone(int done, String seconds, int withKits) {
    return 'הסתיים: $done אפליקציות ב-$seconds שניות. ב-$withKits מהן יש לפחות ערכה אחת.';
  }

  @override
  String scanErrors(int count) {
    return 'אפליקציות שלא ניתן היה לקרוא: $count';
  }

  @override
  String get stepScreensTitle => '5. המסכים של אנדרואיד';

  @override
  String get stepScreensBody =>
      'בודק אילו מסכי מערכת ZT Privacy רשאית לפתוח עבורך. מקישים על כל אחד וחוזרים לכאן.';

  @override
  String get screenPrivacyDashboard => 'מרכז הבקרה לפרטיות';

  @override
  String get screenPermissionManager => 'מנהל ההרשאות';

  @override
  String get screenPrivacy => 'הגדרות פרטיות';

  @override
  String get screenAppDetails => 'ההגדרות של האפליקציה הזו';

  @override
  String get screenOpened => 'נפתח';

  @override
  String get screenRefused => 'נדחה';

  @override
  String get stepSendTitle => '6. שליחת התוצאות';

  @override
  String get stepSendBody =>
      'הסיכום מכיל מספרים בלבד ואינו מציין שם של אף אפליקציה. הדוח המלא מוסיף שורה לכל אחת מהאפליקציות שלך, ולכן כדאי לשתף אותו רק אם זה נוח לך.';

  @override
  String get shareSummary => 'שיתוף הסיכום';

  @override
  String get copySummary => 'העתקת הסיכום';

  @override
  String get saveFull => 'שמירת הדוח המלא בתיקיית ההורדות';

  @override
  String savedFull(String name) {
    return 'נשמר בתיקיית ההורדות בשם $name';
  }

  @override
  String actionFailed(String error) {
    return 'זה לא הצליח: $error';
  }

  @override
  String stepsMissing(String steps) {
    return 'עדיין לא הורץ: שלב $steps. הסיכום מועיל יותר איתם.';
  }

  @override
  String get nothingYet => 'אין עדיין מה לשלוח. קודם יש להריץ את שלב 1.';

  @override
  String get settingsTooltip => 'הגדרות';

  @override
  String get refreshTooltip => 'קריאה מחדש של הטלפון';

  @override
  String get scoreTitle => 'ציון פרטיות';

  @override
  String get scoreOutOf => 'מתוך 100';

  @override
  String get scoreAllGood => 'אין מה לתקן. הכול מסודר.';

  @override
  String scoreToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דברים לבדיקה',
      one: 'דבר אחד לבדיקה',
    );
    return '$_temp0';
  }

  @override
  String get scoreExplain => 'איך הציון מחושב';

  @override
  String get phoneOnlyNote =>
      'מה ש-ZT Privacy קורא על הטלפון הזה נשאר בטלפון הזה.';

  @override
  String get fixNext => 'מה לתקן קודם';

  @override
  String get allFindings => 'כל מה שכדאי לבדוק';

  @override
  String seeAll(int count) {
    return 'הצגת כל ה-$count';
  }

  @override
  String get appsTile => 'אפליקציות והרשאות';

  @override
  String appsTileSub(int apps, int findings) {
    return '$apps אפליקציות, $findings לבדיקה';
  }

  @override
  String get checklistTile => 'רשימת בדיקה למכשיר';

  @override
  String checklistTileSub(int attention, int manual) {
    return '$attention לתיקון, $manual לבדיקה עצמית';
  }

  @override
  String get usageCardTitle => 'לראות באילו אפליקציות כבר אין שימוש';

  @override
  String get usageCardBody =>
      'אחרי הפעלת \"גישה לנתוני שימוש\" עבור ZT Privacy, האפליקציה תצביע על אפליקציות שלא נפתחו 90 יום ועדיין מחזיקות הרשאות או עדיין שולחות ומקבלות נתונים. המידע נשאר בטלפון.';

  @override
  String get usageCardButton => 'פתיחת גישה לנתוני שימוש';

  @override
  String readFailed(String error) {
    return 'לא ניתן היה לקרוא את הטלפון: $error';
  }

  @override
  String get tryAgain => 'ניסיון נוסף';

  @override
  String partsFailed(String parts) {
    return 'חלק מהנתונים לא נקראו ולכן אינם מוצגים: $parts';
  }

  @override
  String get openSetting => 'פתיחת ההגדרה';

  @override
  String get openAppSettings => 'פתיחת הגדרות האפליקציה';

  @override
  String openFailed(String error) {
    return 'המסך לא נפתח: $error';
  }

  @override
  String get acceptButton => 'זה בסדר מבחינתי';

  @override
  String get unacceptButton => 'לספור שוב';

  @override
  String findingCosts(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'מוריד $points נקודות מהציון',
      one: 'מוריד נקודה אחת מהציון',
    );
    return '$_temp0';
  }

  @override
  String get findingAccepted => 'סימנת שזה בסדר, ולכן זה לא נספר.';

  @override
  String saveFailed(String error) {
    return 'לא ניתן היה לשמור: $error';
  }

  @override
  String get scoreIntro =>
      'הציון מתחיל ב-100. כל ממצא מוריד נקודות, עד תקרה לכל סוג. דברים שסימנת כבסדר לא מורידים דבר.';

  @override
  String scoreLine(int open, int points) {
    return '$open נמצאו, $points פחות';
  }

  @override
  String scoreLineAccepted(int count) {
    return '$count שסימנת כבסדר';
  }

  @override
  String get scoreNoLines => 'לא נמצא דבר, ולכן לא ירד דבר.';

  @override
  String get tabByPermission => 'לפי הרשאה';

  @override
  String get tabByApp => 'לפי אפליקציה';

  @override
  String get searchApps => 'חיפוש אפליקציות';

  @override
  String get showSystem => 'הצגת אפליקציות מערכת';

  @override
  String get sectionPermissions => 'הרשאות';

  @override
  String get sectionSpecial => 'גישה מיוחדת';

  @override
  String heldBy(int holding, int asking) {
    return 'מוחזקת על ידי $holding, התבקשה על ידי $asking';
  }

  @override
  String heldByOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count אפליקציות',
      one: 'אפליקציה אחת',
      zero: 'אף אפליקציה',
    );
    return '$_temp0';
  }

  @override
  String get noAppHolds => 'אף אפליקציה שלך לא מחזיקה בזה.';

  @override
  String get noAppsMatch => 'אין אפליקציה מתאימה.';

  @override
  String appToLookAt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count לבדיקה',
      one: 'אחד לבדיקה',
    );
    return '$_temp0';
  }

  @override
  String get appSystem => 'חלק מהמערכת';

  @override
  String appInstalledFrom(String installer) {
    return 'הותקנה על ידי $installer';
  }

  @override
  String get appInstalledFromUnknown => 'אנדרואיד לא מציין מי התקין אותה';

  @override
  String appBuiltFor(String version) {
    return 'נבנתה עבור אנדרואיד $version';
  }

  @override
  String appInstalledOn(String date) {
    return 'הותקנה ב-$date';
  }

  @override
  String appUpdatedOn(String date) {
    return 'עודכנה לאחרונה ב-$date';
  }

  @override
  String appLastUsed(String date) {
    return 'שימוש אחרון ב-$date';
  }

  @override
  String get appNotUsed => 'לא הייתה בשימוש ב-90 הימים האחרונים';

  @override
  String get appHoldsTitle => 'מה היא מחזיקה';

  @override
  String get appHoldsNothing => 'אף אחת מההרשאות ש-ZT Privacy עוקבת אחריהן.';

  @override
  String get appFindingsTitle => 'לבדיקה';

  @override
  String get appNoFindings => 'אין על מה להצביע.';

  @override
  String get checksRead => 'נקרא מהטלפון';

  @override
  String get checksManual => 'לבדיקה עצמית';

  @override
  String get checksManualHint =>
      'אנדרואיד לא מאפשר לאפליקציה לקרוא את אלה. יש לפתוח את ההגדרה, לבדוק ולסמן.';

  @override
  String get checksGraphene => 'GrapheneOS';

  @override
  String get stateUnknown => 'אנדרואיד לא מציין';

  @override
  String get valueOn => 'פועל';

  @override
  String get valueOff => 'כבוי';

  @override
  String get stateGood => 'תקין';

  @override
  String get stateAttention => 'כדאי לשנות';

  @override
  String get markChecked => 'בדקתי את זה';

  @override
  String get settingsPhoneTest => 'בדיקת טלפון';

  @override
  String get settingsPhoneTestHint =>
      'מה אנדרואיד מאפשר ל-ZT Privacy לקרוא בטלפון הזה';

  @override
  String get permLocationPrecise => 'מיקום מדויק';

  @override
  String get permLocationApprox => 'מיקום משוער';

  @override
  String get permLocationAlways => 'מיקום כל הזמן';

  @override
  String get permCamera => 'מצלמה';

  @override
  String get permMicrophone => 'מיקרופון';

  @override
  String get permContacts => 'אנשי קשר';

  @override
  String get permCalendar => 'יומן';

  @override
  String get permSms => 'הודעות טקסט';

  @override
  String get permCallLog => 'יומן שיחות';

  @override
  String get permPhoneState => 'מספר הטלפון ומצב השיחה';

  @override
  String get permPhotos => 'תמונות וסרטונים';

  @override
  String get permFilesOld => 'קבצים (בשיטה הישנה)';

  @override
  String get permNearby => 'מכשירים בקרבת מקום';

  @override
  String get permBodySensors => 'חיישני גוף';

  @override
  String get permActivity => 'פעילות גופנית';

  @override
  String get permNotifications => 'התראות';

  @override
  String get ruleNoScreenLock => 'נעילת מסך';

  @override
  String get findingNoScreenLock => 'בטלפון אין נעילת מסך';

  @override
  String get whyNoScreenLock =>
      'כל מי שמרים את הטלפון יכול לפתוח את כל מה שבו. כדאי להגדיר קוד או סיסמה.';

  @override
  String get ruleOldSecurityPatch => 'עדכוני אבטחה';

  @override
  String findingOldSecurityPatch(String date) {
    return 'עדכון האבטחה האחרון: $date';
  }

  @override
  String get whyOldSecurityPatch =>
      'עדכוני אבטחה סוגרים פרצות שכבר ידועות. יותר מ-90 יום בלי עדכון זה הרבה זמן. כדאי לבדוק אם יש עדכון מערכת. אם לא מוצע עדכון, ייתכן שהטלפון כבר לא מקבל עדכונים.';

  @override
  String get ruleUsbDebugging => 'ניפוי באגים ב-USB';

  @override
  String get findingUsbDebugging => 'ניפוי באגים ב-USB פועל';

  @override
  String get whyUsbDebugging =>
      'כשניפוי באגים ב-USB פועל, מחשב שהטלפון מחובר אליו יכול לקרוא ולשנות כמעט הכול, אחרי אישור שלך. כדאי לכבות כשלא משתמשים בזה.';

  @override
  String get ruleWirelessDebugging => 'ניפוי באגים אלחוטי';

  @override
  String get findingWirelessDebugging => 'ניפוי באגים אלחוטי פועל';

  @override
  String get whyWirelessDebugging =>
      'כשניפוי באגים אלחוטי פועל, מחשב מותאם באותה רשת Wi-Fi יכול לקרוא ולשנות כמעט הכול בטלפון. כדאי לכבות כשלא משתמשים בזה.';

  @override
  String get ruleDeveloperOptions => 'אפשרויות למפתחים';

  @override
  String get findingDeveloperOptions => 'אפשרויות למפתחים פועלות';

  @override
  String get whyDeveloperOptions =>
      'אפשרויות למפתחים כוללות מתגים שמחלישים את הגנות הטלפון. אם אין בהן שימוש, כדאי לכבות.';

  @override
  String get ruleLockScreenContent => 'הודעות במסך הנעילה';

  @override
  String get findingLockScreenContent => 'תוכן ההודעות מוצג במסך הנעילה';

  @override
  String get whyLockScreenContent =>
      'כל מי שרואה את הטלפון הנעול יכול לקרוא הודעות וקודי כניסה ברגע שהם מגיעים. כדאי לבחור להסתיר תוכן רגיש במסך הנעילה.';

  @override
  String get ruleWifiScanning => 'סריקת Wi-Fi';

  @override
  String get findingWifiScanning => 'סריקת Wi-Fi ממשיכה גם כש-Wi-Fi כבוי';

  @override
  String get whyWifiScanning =>
      'אפליקציות ושירותים יכולים לחפש רשתות Wi-Fi גם כש-Wi-Fi כבוי, ואפשר להסיק מזה איפה נמצאים.';

  @override
  String get ruleBluetoothScanning => 'סריקת Bluetooth';

  @override
  String get findingBluetoothScanning =>
      'סריקת Bluetooth ממשיכה גם כש-Bluetooth כבוי';

  @override
  String get whyBluetoothScanning =>
      'אפליקציות ושירותים יכולים לחפש מכשירי Bluetooth גם כש-Bluetooth כבוי, ואפשר להסיק מזה איפה נמצאים.';

  @override
  String get ruleAccessibility => 'שירותי נגישות';

  @override
  String findingAccessibility(String app) {
    return '$app יכולה לקרוא את המסך ולשלוט בו';
  }

  @override
  String get whyAccessibility =>
      'שירות נגישות יכול לקרוא כל מה שעל המסך, כולל סיסמאות והודעות, וללחוץ במקומך. כדאי להשאיר רק לאפליקציות שסומכים עליהן לגמרי, כמו מנהל סיסמאות או קורא מסך שבשימוש.';

  @override
  String get ruleDeviceAdmin => 'אפליקציות לניהול המכשיר';

  @override
  String findingDeviceAdmin(String app) {
    return '$app מנהלת את המכשיר';
  }

  @override
  String get whyDeviceAdmin =>
      'אפליקציה לניהול המכשיר יכולה לשנות את כללי נעילת המסך, לנעול את הטלפון או למחוק אותו, וקשה יותר להסיר אותה. כדאי להשאיר רק לאפליקציה שנבחרה לתפקיד הזה.';

  @override
  String get ruleNotificationAccess => 'גישה להתראות';

  @override
  String findingNotificationAccess(String app) {
    return '$app יכולה לקרוא את כל ההתראות';
  }

  @override
  String get whyNotificationAccess =>
      'האפליקציה יכולה לקרוא כל התראה, כולל הודעות וקודי כניסה, ולסגור אותן. כדאי להשאיר רק לאפליקציות שצריכות את זה, כמו שעון או חיבור לרכב.';

  @override
  String get ruleBackgroundLocation => 'מיקום כל הזמן';

  @override
  String findingBackgroundLocation(String app) {
    return '$app יכולה לראות את המיקום שלך כל הזמן';
  }

  @override
  String get whyBackgroundLocation =>
      'האפליקציה יכולה לראות איפה נמצאים גם כשלא משתמשים בה. רוב האפליקציות עובדות גם עם \"רק בזמן השימוש באפליקציה\".';

  @override
  String get ruleSms => 'הודעות טקסט';

  @override
  String findingSms(String app) {
    return '$app יכולה לקרוא את הודעות הטקסט שלך';
  }

  @override
  String get whySms =>
      'הודעות טקסט כוללות לעיתים קרובות קודי כניסה. רק אפליקציית ההודעות צריכה לקרוא אותן.';

  @override
  String get ruleCallLog => 'יומן שיחות';

  @override
  String findingCallLog(String app) {
    return '$app יכולה לקרוא את יומן השיחות שלך';
  }

  @override
  String get whyCallLog =>
      'יומן השיחות מראה עם מי מדברים ומתי. רק אפליקציית הטלפון צריכה אותו.';

  @override
  String get ruleAllFiles => 'גישה לכל הקבצים';

  @override
  String findingAllFiles(String app) {
    return '$app יכולה לקרוא את כל הקבצים שלך';
  }

  @override
  String get whyAllFiles =>
      'האפליקציה יכולה לקרוא ולשנות כל קובץ באחסון המשותף: תמונות, הורדות, מסמכים. מנהל קבצים צריך את זה; רוב האפליקציות לא.';

  @override
  String get ruleOverlay => 'תצוגה מעל אפליקציות אחרות';

  @override
  String findingOverlay(String app) {
    return '$app יכולה להציג מעל אפליקציות אחרות';
  }

  @override
  String get whyOverlay =>
      'האפליקציה יכולה להציג תוכן מעל אפליקציות אחרות. אפשר לנצל את זה כדי להסתיר את מה שרואים או כדי לגרום ללחיצה בטעות.';

  @override
  String get ruleInstallsApps => 'התקנת אפליקציות אחרות';

  @override
  String findingInstallsApps(String app) {
    return '$app יכולה להתקין אפליקציות אחרות';
  }

  @override
  String get whyInstallsApps =>
      'האפליקציה יכולה לבקש להתקין אפליקציות אחרות מחוץ לחנות האפליקציות. כדאי להשאיר רק לחנות או לדפדפן שמהם מתקינים.';

  @override
  String get ruleUsageAccess => 'גישה לנתוני שימוש';

  @override
  String findingUsageAccess(String app) {
    return '$app יכולה לראות באילו אפליקציות יש שימוש';
  }

  @override
  String get whyUsageAccess =>
      'האפליקציה יכולה לראות באילו אפליקציות משתמשים, מתי ולכמה זמן.';

  @override
  String get ruleOldTarget => 'נבנו עבור אנדרואיד ישן';

  @override
  String findingOldTarget(String app, String version) {
    return '$app נבנתה עבור אנדרואיד $version';
  }

  @override
  String get whyOldTarget =>
      'אפליקציות שנבנו עבור אנדרואיד 10 ומטה מדלגות על הגנות שנוספו מאז, כמו הגבלות על קריאת קבצים והסרה אוטומטית של הרשאות שאינן בשימוש.';

  @override
  String get ruleNotUpdated => 'לא עודכנו שנתיים';

  @override
  String findingNotUpdated(String app, int years) {
    return '$app לא עודכנה יותר מ-$years שנים';
  }

  @override
  String get whyNotUpdated =>
      'אפליקציה שלא עודכנה שנתיים כנראה כבר לא מתוחזקת, ולכן בעיות ידועות בה נשארות פתוחות.';

  @override
  String get ruleUnused => 'אפליקציות ללא שימוש עם הרשאות';

  @override
  String findingUnused(String app) {
    return '$app לא הייתה בשימוש 90 יום';
  }

  @override
  String get whyUnused =>
      'האפליקציה לא נפתחה 90 יום, והיא עדיין מחזיקה הרשאות. כדאי להסיר אותה או לבטל את ההרשאות.';

  @override
  String get ruleHiddenApp => 'אפליקציות בלי סמל עם גישה רחבה';

  @override
  String findingHiddenApp(String app, String access) {
    return 'ל-$app אין סמל שפותח אותה, והיא מחזיקה: $access';
  }

  @override
  String get whyHiddenApp =>
      'אי אפשר לפתוח את האפליקציה הזאת מרשימת האפליקציות, ולכן קל לשכוח שהיא בטלפון, והיא מחזיקה גישה שמלמדת אותה הרבה על מי שמשתמש בטלפון. לחלק מהאפליקציות יש לזה סיבה טובה: חלק מאפליקציה אחרת, או שירות שהוגדר בכוונה. אם לא ברור מה היא או מי התקין אותה, כדאי לפתוח אותה בהגדרות, ואז להסיר אותה או לבטל את הגישה. אפליקציה שכיבתה את הסמל של עצמה עדיין יכולה להופיע ברשימת האפליקציות, אבל הסמל הזה פותח את ההגדרות ולא את האפליקציה.';

  @override
  String get hiddenAccessibility => 'שירות נגישות';

  @override
  String get hiddenDeviceAdmin => 'ניהול המכשיר';

  @override
  String get hiddenNotificationAccess => 'גישה להתראות';

  @override
  String get hiddenLocation => 'מיקום';

  @override
  String get hiddenMicrophone => 'מיקרופון';

  @override
  String get hiddenCamera => 'מצלמה';

  @override
  String get hiddenSms => 'הודעות טקסט';

  @override
  String get hiddenCallLog => 'יומן שיחות';

  @override
  String get ruleQuietData => 'אפליקציות שלא נפתחו ועדיין משתמשות בנתונים';

  @override
  String findingQuietData(String app, String amount) {
    return '$app לא נפתחה 90 יום, ובכל זאת שלחה וקיבלה $amount';
  }

  @override
  String findingQuietDataAtLeast(String app, String amount) {
    return '$app לא נפתחה 90 יום, ובכל זאת שלחה וקיבלה לפחות $amount';
  }

  @override
  String get whyQuietData =>
      'האפליקציה לא נפתחה 90 יום, ובכל זאת בזמן הזה היא שלחה או קיבלה נתונים ב-Wi-Fi או בנתונים סלולריים. Android לא אומר מה נשלח ולאן. יש אפליקציות שעובדות בלי שפותחים אותן, כמו ווידג\'ט, גיבוי או אפליקציה שמסנכרנת שעון. אם היא כבר לא בשימוש, כדאי להסיר אותה. אם רוצים להשאיר אותה, בדף שלה בהגדרות רואים את השימוש שלה בנתונים ואפשר לכבות שם נתונים ברקע.';

  @override
  String get appNoIcon => 'אין לה סמל משלה ברשימת האפליקציות';

  @override
  String appDataUsed(String amount) {
    return 'שלחה וקיבלה $amount ב-90 הימים האחרונים';
  }

  @override
  String appDataUsedAtLeast(String amount) {
    return 'שלחה וקיבלה לפחות $amount ב-90 הימים האחרונים. Android נתן רק חלק מהספירה.';
  }

  @override
  String get appNoDataUsed => 'Android לא ספר לה נתונים ב-90 הימים האחרונים';

  @override
  String get checkScreenLock => 'נעילת מסך';

  @override
  String get checkEncryption => 'הצפנת האחסון';

  @override
  String get checkWhyEncryption =>
      'כל מה ששמור בטלפון מוצפן, ונפתח רק עם נעילת המסך שלך.';

  @override
  String get checkSecurityPatch => 'עדכון אבטחה';

  @override
  String get checkUsbDebugging => 'ניפוי באגים ב-USB';

  @override
  String get checkWirelessDebugging => 'ניפוי באגים אלחוטי';

  @override
  String get checkDeveloperOptions => 'אפשרויות למפתחים';

  @override
  String get checkLockScreenContent => 'תוכן הודעות במסך הנעילה';

  @override
  String get checkWifiScanning => 'סריקת Wi-Fi כש-Wi-Fi כבוי';

  @override
  String get checkBluetoothScanning => 'סריקת Bluetooth כש-Bluetooth כבוי';

  @override
  String get checkPrivateDns => 'DNS פרטי';

  @override
  String get checkWhyPrivateDns =>
      'DNS פרטי מסתיר מהרשת שאליה מחוברים את שמות האתרים שמחפשים, ויכול לחסום עוקבים אם בוחרים שירות מסנן.';

  @override
  String get checkVpn => 'VPN';

  @override
  String get checkWhyVpn =>
      'VPN מסתיר מהרשת שאליה מחוברים את מה שעושים, ומהאתרים את הכתובת שלך. האמון עובר לספק ה-VPN.';

  @override
  String get checkAdvancedProtection => 'הגנה מתקדמת';

  @override
  String get checkWhyAdvancedProtection =>
      'ההגנה המתקדמת של אנדרואיד מפעילה בבת אחת את ההגנות החזקות ביותר. כדאי למי שנמצא בסיכון גבוה.';

  @override
  String get checkAlwaysOnVpn => 'VPN פועל תמיד, בלי חיבורים מחוצה לו';

  @override
  String get checkWhyAlwaysOnVpn =>
      'עם \"VPN בחיבור תמידי\" ו\"חסימת חיבורים ללא VPN\", שום דבר לא יוצא מהטלפון מחוץ ל-VPN, גם לא לרגע בזמן התחברות מחדש. אנדרואיד לא מאפשר לאפליקציות לקרוא את ההגדרה הזו.';

  @override
  String get checkAdvertisingId => 'מזהה הפרסום נמחק';

  @override
  String get checkWhyAdvertisingId =>
      'מזהה הפרסום מאפשר לאפליקציות לקשר בין מה שעושים בהן. אפשר למחוק אותו בהגדרות, פרטיות, מודעות.';

  @override
  String get checkAutoReboot => 'הפעלה מחדש אוטומטית';

  @override
  String get checkWhyAutoReboot =>
      'GrapheneOS יכולה להפעיל מחדש את הטלפון כשלא נפתח זמן מה, וכך הנתונים חוזרים להיות מוצפנים במלואם. נמצא בהגדרות, אבטחה ופרטיות, Exploit protection.';

  @override
  String get checkUsbPort => 'שקע USB-C סגור כשהטלפון נעול';

  @override
  String get checkWhyUsbPort =>
      'GrapheneOS יכולה לדחות חיבורי USB חדשים כשהטלפון נעול. נמצא בהגדרות, אבטחה ופרטיות, Exploit protection.';

  @override
  String get checkWifiAutoOff => 'Wi-Fi נכבה מעצמו כשאין חיבור';

  @override
  String get checkWhyWifiAutoOff =>
      'GrapheneOS יכולה לכבות את ה-Wi-Fi אחרי זמן מה בלי חיבור. נמצא בהגדרות, רשת ואינטרנט, אינטרנט, העדפות רשת.';

  @override
  String get checkBluetoothAutoOff => 'Bluetooth נכבה מעצמו כשאין חיבור';

  @override
  String get checkWhyBluetoothAutoOff =>
      'GrapheneOS יכולה לכבות את ה-Bluetooth אחרי זמן מה בלי חיבור. נמצא בהגדרות, מכשירים מחוברים, העדפות חיבור, Bluetooth.';

  @override
  String get checkPinScrambling => 'מקלדת קוד מעורבבת';

  @override
  String get checkWhyPinScrambling =>
      'מקלדת שבה הספרות מסודרות אחרת בכל פעם מונעת ללמוד את הקוד לפי מיקום הלחיצות. נמצא בהגדרות, אבטחה ופרטיות, ביטול נעילת המכשיר.';

  @override
  String get checkDuressPin => 'קוד מצוקה';

  @override
  String get checkWhyDuressPin =>
      'קוד שני שמוחק את הטלפון כשמקלידים אותו. נמצא בהגדרות, אבטחה ופרטיות, ביטול נעילת המכשיר.';

  @override
  String get checkNetworkSensors => 'הרשאות רשת וחיישנים נבדקו';

  @override
  String get checkWhyNetworkSensors =>
      'ב-GrapheneOS לכל אפליקציה יש הרשאת רשת והרשאת חיישנים שאפשר לכבות. כדאי לעבור על האפליקציות ולבטל אותן היכן שאין בהן צורך.';

  @override
  String findingCostsEach(int points, int cap) {
    return 'כל אחד מוריד $points מהציון, וכל הממצאים מהסוג הזה יחד $cap לכל היותר.';
  }

  @override
  String get acceptedHeading => 'סימנת שאלה בסדר';

  @override
  String get nothingToLookAt => 'אין כאן מה לבדוק.';

  @override
  String get aboutThisApp => 'על האפליקציה הזו';

  @override
  String get readingPhone => 'קורא את הטלפון…';

  @override
  String get lastUsedNeedsAccess =>
      'יש להפעיל גישה לנתוני שימוש כדי לראות מתי הייתה בשימוש לאחרונה';

  @override
  String get lastUsedUnknown => 'אנדרואיד לא מסר מתי הייתה בשימוש לאחרונה';

  @override
  String get holdersTitle => 'אפליקציות שמחזיקות בזה';

  @override
  String get trackersTile => 'רכיבי מעקב';

  @override
  String get trackersTileWaiting => 'מתכונן…';

  @override
  String trackersScanning(int done, int total) {
    return 'בודק אפליקציות: $done מתוך $total';
  }

  @override
  String trackersTileSub(int count, int apps) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מתוך $apps האפליקציות שלך מכילות קוד מעקב',
      one: 'אפליקציה אחת מתוך $apps מכילה קוד מעקב',
      zero: 'לא נמצא קוד מעקב ב-$apps האפליקציות שלך',
    );
    return '$_temp0';
  }

  @override
  String get trackersIntro =>
      'רכיב מעקב הוא קוד שנועד לאסוף מידע עליך או על אופן השימוש שלך באפליקציה. ZT Privacy קורא את שמות הקוד שבתוך כל אפליקציה בטלפון הזה ומשווה אותם לרשימת רכיבי המעקב המוכרים של Exodus Privacy. שום דבר לא נשלח לשום מקום: הרשימה נמצאת בתוך האפליקציה.';

  @override
  String get trackersCaveat =>
      'הבדיקה מראה שהקוד נמצא באפליקציה. היא לא מוכיחה שהקוד פועל, או מה הוא שולח. קוד ששמותיו עורבלו אינו נראה.';

  @override
  String trackersCredit(int count, String date) {
    return 'רשימת רכיבי המעקב: Exodus Privacy, ברישיון Open Database License (ODbL 1.0). $count רכיבי מעקב, הרשומה החדשה ביותר $date.';
  }

  @override
  String get tabByTracker => 'לפי רכיב מעקב';

  @override
  String appTrackerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'קוד של $count רכיבי מעקב',
      one: 'קוד של רכיב מעקב אחד',
    );
    return '$_temp0';
  }

  @override
  String get appNoTrackers => 'לא נמצא קוד מעקב';

  @override
  String get appNotChecked => 'עדיין לא נבדקה';

  @override
  String get appUnreadable => 'לא ניתן היה לקרוא את הקוד שלה';

  @override
  String get noTrackersAnywhere => 'לא נמצא קוד מעקב באפליקציות האלה.';

  @override
  String get noTrackersYet => 'עד עכשיו לא נמצא קוד מעקב.';

  @override
  String trackerInApps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ב-$count אפליקציות',
      one: 'באפליקציה אחת',
    );
    return '$_temp0';
  }

  @override
  String get appTrackersTitle => 'קוד מעקב';

  @override
  String get appTrackersFound => 'מכילה קוד של:';

  @override
  String get appTrackersNone =>
      'לא נמצא באפליקציה הזו קוד של רכיבי מעקב מוכרים.';

  @override
  String get appTrackersNotChecked => 'האפליקציה הזו עדיין לא נבדקה.';

  @override
  String get appTrackersUnreadable =>
      'ZT Privacy לא הצליח לקרוא את הקוד של האפליקציה הזו.';

  @override
  String get kindAds => 'פרסום';

  @override
  String get kindAnalytics => 'ניתוח שימוש';

  @override
  String get kindLocation => 'מיקום';

  @override
  String get kindProfiling => 'בניית פרופיל';

  @override
  String get kindIdentification => 'זיהוי';

  @override
  String get kindCrashReporting => 'דיווח על קריסות';

  @override
  String get kindUnknown => 'הסוג לא צוין';

  @override
  String get trackerAppsTitle => 'אפליקציות שמכילות את הקוד הזה';

  @override
  String get trackerNoApps => 'אף אפליקציה ברשימה לא מכילה אותו כרגע.';

  @override
  String get trackerReadMore => 'לקרוא עליו באתר Exodus Privacy';

  @override
  String get ruleTrackerCode => 'קוד מעקב עם הרשאות';

  @override
  String findingTrackerCode(String app, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$app מכילה קוד של $count רכיבי מעקב ומחזיקה בהרשאות רגישות',
      one: '$app מכילה קוד של רכיב מעקב אחד ומחזיקה בהרשאות רגישות',
    );
    return '$_temp0';
  }

  @override
  String get whyTrackerCode =>
      'האפליקציה הזו מכילה קוד שנועד לפרסום, לניתוח שימוש וכדומה, והיא גם מחזיקה בהרשאה שמלמדת אותה משהו עליך, כמו מיקום, אנשי קשר, מצלמה או מיקרופון. מציאת הקוד לא מוכיחה שהוא פועל או מה הוא שולח. ובכל זאת השילוב שווה בדיקה: אפשר לבטל הרשאות שהאפליקציה לא צריכה, או לחפש אפליקציה בלי הקוד הזה.';

  @override
  String get appIncomplete => 'חלק מהקוד שלה לא נקרא';

  @override
  String get appTrackersIncompleteNone =>
      'לא נמצא קוד מעקב בחלק של האפליקציה שניתן היה לקרוא. את השאר לא ניתן היה לקרוא, ולכן לא ידוע אם האפליקציה נקייה ממנו.';

  @override
  String get appTrackersIncomplete =>
      'חלק מהקוד של האפליקציה לא נקרא, ולכן ייתכן שיש עוד.';

  @override
  String get changesTile => 'מה השתנה';

  @override
  String changesTileNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שינויים חדשים מאז שהסתכלת',
      one: 'שינוי חדש אחד מאז שהסתכלת',
    );
    return '$_temp0';
  }

  @override
  String get changesTileNothingNew => 'אין חדש מאז שהסתכלת';

  @override
  String get changesTileNone => 'עדיין לא השתנה דבר';

  @override
  String get changesIntro =>
      'בכל פתיחה של ZT Privacy האפליקציות שלך מושוות לפעם הקודמת. אפליקציה חדשה שמכילה קוד מעקב מופיעה כאן, וגם עדכון שהוסיף קוד מעקב או התחיל לבקש הרשאה רגישה, וגם גישה חזקה שהופעלה לאפליקציה, כמו שירות נגישות או הרשאה רגישה שניתנה לה. הרשימה נשמרת בטלפון הזה בלבד.';

  @override
  String get changesEmpty =>
      'לא השתנה דבר מאז ש-ZT Privacy הסתכל על הטלפון הזה בפעם הראשונה.';

  @override
  String get changesNew => 'חדש';

  @override
  String changeNewApp(String app, String names) {
    return '$app הותקנה. היא מכילה קוד של: $names';
  }

  @override
  String changeTrackersAdded(String app, String names) {
    return 'עדכון של $app הוסיף קוד של: $names';
  }

  @override
  String changeTrackersRemoved(String app, String names) {
    return 'עדכון של $app הסיר קוד של: $names';
  }

  @override
  String changePermissionsAdded(String app, String names) {
    return 'עדכון של $app התחיל לבקש: $names';
  }

  @override
  String changeAppGone(String app) {
    return '$app כבר לא בטלפון הזה.';
  }

  @override
  String get breachTile => 'מעקב דליפות';

  @override
  String get breachTileStart => 'לבדוק אם שירותים שבשימושך נפרצו';

  @override
  String get breachTileNoServices => 'לבחור את השירותים שבשימושך';

  @override
  String breachTileOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דליפות לטיפול',
      one: 'דליפה אחת לטיפול',
    );
    return '$_temp0';
  }

  @override
  String breachTileClear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'אין מה לטפל ב-$count שירותים',
      one: 'אין מה לטפל בשירות אחד',
    );
    return '$_temp0';
  }

  @override
  String get breachIntro =>
      'דליפה היא מצב שבו מידע של משתמשי שירות מגיע למי שלא אמור לקבל אותו. בחירת השירותים שבשימושך מאפשרת ל-ZT Privacy לומר אילו מהם נפרצו, מה דלף ומה כדאי לעשות.';

  @override
  String get breachStartExplain =>
      'לשם כך ZT Privacy מוריד את הרשימה הציבורית של דליפות ידועות מ-Have I Been Pwned. זו אותה רשימה לכולם. שום דבר עליך או על השירותים שבחרת לא נשלח: ההשוואה נעשית בטלפון הזה.';

  @override
  String get breachDownload => 'הורדת הרשימה';

  @override
  String get breachDownloading => 'פונה ל-Have I Been Pwned…';

  @override
  String breachDownloadFailed(String reason) {
    return 'לא ניתן היה להוריד את הרשימה ($reason). כדאי לבדוק את החיבור ולנסות שוב.';
  }

  @override
  String breachRefreshFailed(String reason, String date) {
    return 'לא ניתן היה לחפש דליפות חדשות ($reason). זו הרשימה מתאריך $date.';
  }

  @override
  String get breachRefresh => 'חיפוש דליפות חדשות';

  @override
  String get breachOpenTitle => 'לטיפול';

  @override
  String get breachNoServices => 'עדיין לא נבחרו שירותים.';

  @override
  String get breachNothingOpen =>
      'אין מה לטפל: לא נשארה דליפה ידועה פתוחה בשירותים שלך.';

  @override
  String breachLeaked(String what) {
    return 'דלף: $what';
  }

  @override
  String get breachServicesTitle => 'שירותים שבשימושך';

  @override
  String breachServiceHandled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דליפות ידועות, כולן טופלו',
      one: 'דליפה ידועה אחת, טופלה',
    );
    return '$_temp0';
  }

  @override
  String get breachServiceNone => 'אין דליפה ידועה';

  @override
  String get breachAddServices => 'הוספת שירותים';

  @override
  String get breachMoreTitle => 'עוד כאן';

  @override
  String get passwordCheckTile => 'בדיקת סיסמה';

  @override
  String get passwordCheckTileSub => 'לבדוק אם סיסמה מופיעה בדליפות ידועות';

  @override
  String breachCredit(int count, String date) {
    return 'נתוני הדליפות: Have I Been Pwned, ברישיון Creative Commons Attribution 4.0. $count דליפות, רשימה מתאריך $date.';
  }

  @override
  String get breachSourceLink => 'פתיחת haveibeenpwned.com';

  @override
  String get breachUpToDate => 'הרשימה מעודכנת.';

  @override
  String get serviceBreachesTitle => 'דליפות ידועות';

  @override
  String serviceNoBreaches(String name) {
    return 'לא ידועה דליפה של $name. ZT Privacy מחפש דליפות חדשות כשפותחים אותו, לכל היותר פעם ביום, ומציג כאן דליפה כשהיא מתווספת לרשימה.';
  }

  @override
  String get serviceHandleAll => 'טיפלתי בכולן';

  @override
  String get serviceRemove => 'הפסקת המעקב';

  @override
  String serviceRemoved(String name) {
    return '$name כבר לא במעקב.';
  }

  @override
  String get breachStateOpen => 'לטיפול';

  @override
  String get breachStateHandled => 'טופלה';

  @override
  String breachHappened(String date) {
    return 'קרתה: $date';
  }

  @override
  String breachAddedOn(String date) {
    return 'ידועה מאז: $date';
  }

  @override
  String breachAccounts(String count) {
    return 'חשבונות בדליפה: $count';
  }

  @override
  String get breachLeakedTitle => 'מה דלף';

  @override
  String get breachUnverified => 'אף אחד לא הצליח לאשר שהדליפה הזאת אמיתית.';

  @override
  String get breachFabricated => 'חלק מהמידע הזה מפוברק.';

  @override
  String get breachAdviceTitle => 'מה לעשות';

  @override
  String advicePassword(String service) {
    return 'כדאי להחליף את הסיסמה ב-$service. אם אותה סיסמה שימשה אותך במקום אחר, כדאי להחליף אותה גם שם.';
  }

  @override
  String adviceSecondStep(String service) {
    return 'כדאי להפעיל שלב נוסף בכניסה (אימות דו-שלבי) אם $service מציע זאת.';
  }

  @override
  String adviceEmail(String service) {
    return 'צפויים יותר דואר זבל והודעות מזויפות שמזכירות את $service. לא כדאי ללחוץ על קישורים בהן.';
  }

  @override
  String get advicePhone =>
      'צפויות שיחות והודעות הונאה. מי שמתקשר ויודע את הפרטים שלך עדיין לא הוכיח מי הוא.';

  @override
  String get adviceMoney =>
      'כדאי לעקוב אחרי פירוט החשבון והכרטיס. אם משהו נראה לא תקין, כדאי לבקש מהבנק כרטיס חדש.';

  @override
  String get adviceQuestions =>
      'כדאי להחליף את שאלות האבטחה, כאן ובכל מקום שבו ניתנו אותן תשובות.';

  @override
  String get adviceIdentity =>
      'כדאי להיזהר ממי שיודע את הפרטים האלה ומציג את עצמו כחברה או כרשות.';

  @override
  String adviceUnused(String service) {
    return 'אם $service כבר לא בשימושך, אפשר לבקש מהם למחוק את החשבון.';
  }

  @override
  String get breachAboutTitle => 'על הדליפה הזאת';

  @override
  String get breachEnglishOnly => 'התיאור מגיע מ-Have I Been Pwned, באנגלית.';

  @override
  String get breachHandle => 'טיפלתי בזה';

  @override
  String get breachUnhandle => 'עדיין לא טופל';

  @override
  String get breachDisclosure => 'פתיחת ההודעה של השירות עצמו';

  @override
  String get breachSourceNote => 'מקור: Have I Been Pwned';

  @override
  String get breachGone => 'הדליפה הזאת כבר לא ברשימה.';

  @override
  String get pickerSearch => 'חיפוש לפי שם או אתר';

  @override
  String get pickerIntro =>
      'אלה השירותים שיש להם דליפה ידועה. כדי לעקוב אחרי שירות שלא מופיע כאן, אפשר להקליד את כתובת האתר שלו, למשל example.com.';

  @override
  String pickerBreaches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דליפות ידועות',
      one: 'דליפה ידועה אחת',
    );
    return '$_temp0';
  }

  @override
  String get pickerWatching => 'במעקב';

  @override
  String pickerCustom(String site) {
    return 'מעקב אחרי $site';
  }

  @override
  String get pickerCustomSub =>
      'אין עדיין דליפה ידועה. אם תתווסף אחת, היא תופיע כאן.';

  @override
  String get pickerNothing =>
      'אין שירות עם דליפה ידועה שמתאים לחיפוש. אפשר להקליד כתובת אתר מלאה, כמו example.com, כדי לעקוב אחריו בכל זאת.';

  @override
  String pickerAdded(String name) {
    return '$name נוסף.';
  }

  @override
  String get passwordIntro =>
      'אפשר להקליד סיסמה כדי לראות אם היא מופיעה בדליפות ידועות. סיסמה שדלפה פעם היא מהראשונות שינסה מי שפורץ לחשבונות.';

  @override
  String get passwordHow =>
      'הסיסמה לא יוצאת מהטלפון הזה. ZT Privacy מערבל אותה כאן ושולח ל-Have I Been Pwned רק את חמשת התווים הראשונים של הצורה המעורבלת, ומקבל בחזרה כאלף התאמות אפשריות. ההשוואה נעשית בטלפון הזה, ושום דבר לא נשמר.';

  @override
  String get passwordField => 'סיסמה';

  @override
  String get passwordShow => 'הצגת הסיסמה';

  @override
  String get passwordHide => 'הסתרת הסיסמה';

  @override
  String get passwordCheck => 'בדיקה';

  @override
  String passwordFound(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'הסיסמה הזאת נראתה $shown פעמים בדליפות ידועות.',
      one: 'הסיסמה הזאת נראתה פעם אחת בדליפות ידועות.',
    );
    return '$_temp0';
  }

  @override
  String get passwordFoundAdvice =>
      'לא כדאי להשתמש בה. אם היא בשימוש במקום כלשהו, כדאי להחליף אותה שם.';

  @override
  String get passwordNotFound => 'הסיסמה הזאת לא נמצאת בדליפות הידועות.';

  @override
  String get passwordNotFoundNote =>
      'זה עדיין לא אומר שהיא חזקה. מה שחשוב: ארוכה, ושונה בכל שירות.';

  @override
  String passwordFailed(String reason) {
    return 'לא ניתן היה לבצע את הבדיקה ($reason). כדאי לבדוק את החיבור ולנסות שוב.';
  }

  @override
  String get apkTile => 'בדיקת APK';

  @override
  String get apkTileSub => 'לפני התקנת אפליקציה שלא מחנות';

  @override
  String get apkTitle => 'בדיקת APK';

  @override
  String get apkReading => 'קורא את הקובץ…';

  @override
  String get apkScanning => 'מחפש קוד של רכיבי מעקב…';

  @override
  String get apkNotAnApp =>
      'הקובץ הזה אינו אפליקציה שאנדרואיד יכול לקרוא. אפשר לבדוק רק קובצי APK בודדים, לא חבילות כמו APKS או XAPK.';

  @override
  String get apkTooLarge => 'הקובץ גדול מכדי להיות אפליקציה.';

  @override
  String get apkNoPicker => 'בטלפון הזה אין בוחר קבצים לפתיחה.';

  @override
  String get apkUnreadable => 'לא ניתן היה לקרוא את הקובץ.';

  @override
  String apkVersion(String version) {
    return 'גרסה $version';
  }

  @override
  String apkFile(String name, String size) {
    return 'קובץ: $name, $size';
  }

  @override
  String get apkNotesTitle => 'מה כדאי לדעת';

  @override
  String get apkDifferentKey => 'חתום במפתח אחר מזה של האפליקציה המותקנת';

  @override
  String apkDifferentKeyWhy(String app) {
    return 'אנדרואיד לא יתקין את הקובץ הזה מעל $app המותקנת. ייתכן שהוא לא מאותו יוצר. כדי להתקין אותו צריך קודם להסיר את האפליקציה המותקנת ואת הנתונים שלה.';
  }

  @override
  String get apkKeyUnknown => 'לא ניתן היה להשוות את מפתחות החתימה';

  @override
  String get apkKeyUnknownWhy =>
      'אנדרואיד לא מסר את מפתח החתימה של הקובץ או של האפליקציה המותקנת.';

  @override
  String get apkOlder => 'ישן יותר מהגרסה המותקנת';

  @override
  String apkOlderWhy(String version) {
    return 'הגרסה המותקנת היא $version. גרסה ישנה יותר עלולה להחזיר בעיות שתוקנו מאז, וכדי להתקין אותה צריך קודם להסיר את האפליקציה המותקנת ואת הנתונים שלה.';
  }

  @override
  String apkBuiltFor(String version) {
    return 'נבנתה עבור אנדרואיד $version';
  }

  @override
  String get apkRefusedTargetWhy =>
      'גרסאות אנדרואיד חדשות מסרבות להתקין אפליקציות שנבנו עבור אנדרואיד 6 או ישן יותר. אפליקציה ישנה כל כך גם מדלגת על שנים של הגנות.';

  @override
  String get apkAskAccessibility => 'יכולה לבקש להיות שירות נגישות';

  @override
  String get apkAskNotifications => 'יכולה לבקש לקרוא התראות';

  @override
  String get apkAskDeviceAdmin => 'יכולה לבקש לנהל את המכשיר';

  @override
  String get apkAskKeyboard => 'יכולה לשמש כמקלדת';

  @override
  String get apkAskVpn => 'יכולה לפעול כ-VPN';

  @override
  String get apkWhyKeyboard =>
      'מקלדת רואה כל מה שמוקלד בה. כדאי להשתמש רק במקלדת של יוצר אמין.';

  @override
  String get apkWhyVpn =>
      'אפליקציית VPN יכולה לראות לאן הולכת כל תעבורת האינטרנט של הטלפון. כדאי להשתמש רק ב-VPN של יוצר אמין.';

  @override
  String get apkAccessNote =>
      'אנדרואיד נותן גישות כאלה רק אחרי הפעלה ידנית בהגדרות.';

  @override
  String apkTrackers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'קוד של $count רכיבי מעקב',
      one: 'קוד של רכיב מעקב אחד',
    );
    return '$_temp0';
  }

  @override
  String get apkTrackersWhy =>
      'ערכות של חברות אחרות בנויות בתוכה. הרשימה למטה.';

  @override
  String get apkNewPermissions => 'מבקשת יותר מהגרסה המותקנת';

  @override
  String apkNewPermissionsWhy(String names) {
    return 'חדש: $names';
  }

  @override
  String get apkNothingStandsOut =>
      'שום דבר לא בולט. ובכל זאת, כדאי להתקין אפליקציות רק מיוצרים אמינים.';

  @override
  String get apkInstalledTitle => 'האפליקציה המותקנת';

  @override
  String get apkNotInstalled => 'לא מותקנת בטלפון הזה.';

  @override
  String apkInstalledVersion(String version) {
    return 'מותקנת: גרסה $version.';
  }

  @override
  String get apkIsNewer => 'הקובץ הוא גרסה חדשה יותר.';

  @override
  String get apkIsSame => 'הקובץ הוא אותה גרסה.';

  @override
  String get apkIsOlder => 'הקובץ הוא גרסה ישנה יותר.';

  @override
  String get apkSameKey =>
      'חתום באותו מפתח כמו האפליקציה המותקנת, כלומר מאותו יוצר.';

  @override
  String get apkDifferentKeyShort => 'חתום במפתח אחר מזה של האפליקציה המותקנת.';

  @override
  String get apkKeyUnknownShort => 'לא ניתן היה להשוות את מפתחות החתימה.';

  @override
  String get apkNoNewPermissions =>
      'לא מבקשת אף הרשאה שהגרסה המותקנת לא מבקשת.';

  @override
  String apkNewPermissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'מבקשת $count הרשאות שהגרסה המותקנת לא מבקשת.',
      one: 'מבקשת הרשאה אחת שהגרסה המותקנת לא מבקשת.',
    );
    return '$_temp0';
  }

  @override
  String get apkPermissionsTitle => 'הרשאות שהיא מבקשת';

  @override
  String get apkNoPermissions => 'לא מבקשת אף הרשאה.';

  @override
  String get apkNoNamedPermissions =>
      'אף אחת מההרשאות ש-ZT Privacy מצביע עליהן.';

  @override
  String apkAllPermissions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'כל $count ההרשאות בשמות של אנדרואיד',
      one: 'הרשאה אחת בשם של אנדרואיד',
    );
    return '$_temp0';
  }

  @override
  String get apkKeyTitle => 'מפתח חתימה';

  @override
  String get apkKeyWhy =>
      'יש יוצרים שמפרסמים את טביעת האצבע הזו, כדי שאפשר יהיה להשוות לפני ההתקנה.';

  @override
  String get apkKeyNotRead => 'אנדרואיד לא מסר את מפתח החתימה של הקובץ.';

  @override
  String get apkKeyCopy => 'העתקה';

  @override
  String get apkKeyCopied => 'טביעת האצבע הועתקה';

  @override
  String get apkPhoneOnly =>
      'הקובץ נקרא בטלפון הזה בלבד. שום דבר לא הותקן או נשלח, והעותק נמחק כשהדף הזה נסגר.';

  @override
  String get apkHowToInstall =>
      'כדי להתקין אותו, יש לפתוח את הקובץ מהמקום שבו נשמר.';

  @override
  String changeAccessTurnedOn(String app, String names) {
    return 'הופעלה גישה עבור $app: $names';
  }

  @override
  String get accessKeyboard => 'מקלדת';

  @override
  String get accessAlwaysOnVpn => 'VPN שפועל תמיד';

  @override
  String get dailyCheckChannel => 'בדיקה יומית';

  @override
  String get dailyCheckTitle => 'בדיקה בכל יום';

  @override
  String get dailyCheckBody =>
      'פעם ביום, גם כש-ZT Privacy נעול, האפליקציות מושוות לפעם הקודמת, והתראה מציינת כמה שינויים יש, אף פעם לא באילו אפליקציות. לשם כך הרשימה נחתמת במפתח שנשמר בטלפון הזה במקום במפתח של החשבון. בכל מקרה היא נשארת בטלפון הזה.';

  @override
  String get dailyCheckNoNotifications =>
      'ההתראות של ZT Privacy כבויות, ולכן הבדיקה היומית ממלאת את הרשימה הזו בלי הודעה.';

  @override
  String get dailyCheckAllowNotifications => 'הפעלת התראות';

  @override
  String get toolsTile => 'כלים';

  @override
  String get toolsTileSub => 'בדיקת תמונה, ניקוי קישורים, DNS שחוסם עוקבים';

  @override
  String get toolsTitle => 'כלים';

  @override
  String get toolsIntro =>
      'כלים קטנים שפועלים בטלפון הזה בלבד. שום דבר שנבדק כאן לא נשלח לשום מקום.';

  @override
  String get photoTitle => 'בדיקת תמונה';

  @override
  String get photoToolSub =>
      'איפה ובמה צולמה תמונה, ושיתוף שלה בלי הפרטים האלה';

  @override
  String get photoTooLarge => 'הקובץ גדול מדי בשביל תמונה.';

  @override
  String get photoUnreadable => 'לא ניתן לקרוא את הקובץ כתמונה.';

  @override
  String get photoReading => 'קורא את התמונה…';

  @override
  String get photoNothing => 'התמונה לא נושאת פרטים על איפה, מתי או במה צולמה.';

  @override
  String photoTellsPlace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'התמונה מגלה איפה צולמה, ובסך הכול $count פרטים',
      one: 'התמונה מגלה איפה צולמה',
    );
    return '$_temp0';
  }

  @override
  String photoTells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'התמונה נושאת $count פרטים',
      one: 'התמונה נושאת פרט אחד',
    );
    return '$_temp0';
  }

  @override
  String get photoClean => 'יצירת עותק בלי הפרטים האלה';

  @override
  String get photoCleanAnyway => 'יצירת עותק נקי בכל זאת';

  @override
  String get photoCleanFailed =>
      'לא ניתן היה ליצור את העותק. התמונה נשארה כפי שהיא.';

  @override
  String photoCleanMade(String name) {
    return 'נוצר $name.';
  }

  @override
  String photoCleanVerified(String name) {
    return '$name מוכן, ואף אחד מהפרטים האלה לא נמצא בו: העותק נקרא שוב כדי לוודא.';
  }

  @override
  String photoCleanLeftover(String parts) {
    return 'בעותק עדיין יש: $parts. כדאי לשתף בזהירות.';
  }

  @override
  String get photoRedrawn =>
      'סוג התמונה הזה לא ניתן לניקוי חלק אחר חלק, לכן העותק הוא התמונה שצוירה מחדש כקובץ JPEG.';

  @override
  String get photoTurned =>
      'התמונה הזאת נשמרה מסובבת, לכן העותק הוא התמונה שצוירה מחדש בכיוון הנכון כקובץ PNG.';

  @override
  String get photoShare => 'שיתוף העותק';

  @override
  String get photoSave => 'שמירת העותק';

  @override
  String get photoSaved => 'נשמר.';

  @override
  String get photoSaveFailed => 'לא ניתן היה לשמור את העותק שם.';

  @override
  String get photoShareFailed => 'לא ניתן היה לשתף את העותק.';

  @override
  String photoPhoneOnly(String size) {
    return 'התמונה ($size) והעותק שלה נשארים בטלפון הזה ונמחקים ביציאה מהעמוד. התמונה המקורית לא משתנה.';
  }

  @override
  String get photoKindLocation => 'איפה';

  @override
  String get photoKindTime => 'מתי';

  @override
  String get photoKindDevice => 'במה';

  @override
  String get photoKindIdentity => 'מי';

  @override
  String get photoKindText => 'מילים בתמונה';

  @override
  String get photoKindHidden => 'חלקים שיכולים להכיל עוד';

  @override
  String get photoFieldLocation => 'מקום (קו רוחב, קו אורך)';

  @override
  String get photoFieldAltitude => 'גובה מעל פני הים';

  @override
  String get photoFieldGpsDate => 'תאריך קביעת המיקום';

  @override
  String get photoFieldTaken => 'צולמה';

  @override
  String get photoFieldChanged => 'שונתה לאחרונה';

  @override
  String get photoFieldOffset => 'אזור זמן';

  @override
  String get photoFieldMake => 'יצרן';

  @override
  String get photoFieldModel => 'טלפון או מצלמה';

  @override
  String get photoFieldLensMake => 'יצרן העדשה';

  @override
  String get photoFieldLensModel => 'עדשה';

  @override
  String get photoFieldSoftware => 'אפליקציה או תוכנה';

  @override
  String get photoFieldOwner => 'בעל המצלמה';

  @override
  String get photoFieldArtist => 'צלם';

  @override
  String get photoFieldCopyright => 'זכויות יוצרים';

  @override
  String get photoFieldBodySerial => 'מספר סידורי של המצלמה';

  @override
  String get photoFieldLensSerial => 'מספר סידורי של העדשה';

  @override
  String get photoFieldUniqueId => 'מזהה התמונה';

  @override
  String get photoFieldDescription => 'כיתוב';

  @override
  String get photoFieldComment => 'הערה';

  @override
  String get photoFieldMakerNote => 'נתוני יצרן';

  @override
  String get photoFieldXmp => 'נתוני XMP';

  @override
  String get photoFieldFileComment => 'הערה בקובץ';

  @override
  String get photoFieldAppended => 'נתונים אחרי התמונה';

  @override
  String get photoFieldPngText => 'חלקי טקסט';

  @override
  String get photoExplainMakerNote =>
      'נתונים בתבנית של היצרן. יכולים לכלול מספר סידורי, הגדרות ועוד.';

  @override
  String get photoExplainXmp =>
      'פרטים נוספים שאפליקציות כותבות: עריכות, דירוגים, לפעמים שמות ומקומות.';

  @override
  String get photoExplainFileComment => 'הערה שנכתבה בתוך הקובץ.';

  @override
  String get photoExplainAppended =>
      'עוד נתונים שנשמרו אחרי התמונה: הסרטון של תמונה בתנועה, או תמונה נוספת. יכולים לשאת פרטים משלהם.';

  @override
  String get photoExplainPngText =>
      'טקסט שהאפליקציה ששמרה את הקובץ כתבה בתוכו.';

  @override
  String get linkTitle => 'ניקוי קישורים';

  @override
  String get linkToolSub => 'הוצאת החלקים שעוקבים מקישור לפני שמשתפים אותו';

  @override
  String get linkIntro =>
      'אתרים ואפליקציות מוסיפים לקישור חלקים שמגלים מי שיתף אותו ואיפה לחצו עליו. אפשר להדביק כאן קישור, או לשתף אותו ל-ZT Privacy מכל אפליקציה.';

  @override
  String get linkInputLabel => 'קישור';

  @override
  String get linkPaste => 'הדבקה';

  @override
  String get linkNone => 'אין קישור לאתר בטקסט הזה.';

  @override
  String get linkCleaned => 'נוקה';

  @override
  String get linkAlreadyClean => 'אין חלקים עוקבים ש-ZT Privacy מכיר';

  @override
  String linkUnwrapped(String host) {
    return 'הוצא מתוך קישור של $host, שסופר את הלחיצה לפני ההעברה לאתר.';
  }

  @override
  String linkRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'הוצאו $count חלקים:',
      one: 'הוצא חלק אחד:',
    );
    return '$_temp0';
  }

  @override
  String get linkCopy => 'העתקה';

  @override
  String get linkShare => 'שיתוף';

  @override
  String get linkCopied => 'הועתק.';

  @override
  String get linkPhoneOnly =>
      'הקישור מנוקה בטלפון הזה. הוא לא נפתח ולא נבדק ברשת, ורק חלקים שידוע שעוקבים מוצאים ממנו, כך שהוא עדיין פותח את אותו עמוד.';

  @override
  String get dnsTitle => 'חסימת עוקבים עם DNS פרטי';

  @override
  String get dnsToolSub => 'מדריך ובדיקה, בלי לתפוס את מקום ה-VPN';

  @override
  String dnsToolBlocking(String name) {
    return 'בשימוש: $name';
  }

  @override
  String dnsToolOwn(String host) {
    return 'בשימוש: $host';
  }

  @override
  String get dnsStateOff =>
      'DNS פרטי כבוי: הרשת שהטלפון מחובר אליה יכולה לקרוא אילו אתרים ושירותים הוא מחפש.';

  @override
  String get dnsStateAutomatic =>
      'DNS פרטי מוגדר \"אוטומטי\": החיפושים מוסתרים כשהרשת מאפשרת זאת, ושום דבר לא נחסם.';

  @override
  String dnsStateService(String name) {
    return 'DNS פרטי משתמש ב-$name, שחוסם עוקבים.';
  }

  @override
  String dnsStateHost(String host) {
    return 'DNS פרטי משתמש ב-$host. הבדיקה למטה מראה אם הוא חוסם עוקבים.';
  }

  @override
  String get dnsVpnNote =>
      'VPN פועל. בזמן שהוא פועל הוא עשוי לענות על החיפושים בעצמו; הבדיקה מראה מה הטלפון מקבל עכשיו.';

  @override
  String get dnsWhyTitle => 'למה';

  @override
  String get dnsWhy =>
      'לפני שאפליקציה שולחת משהו לחברת מעקב, הטלפון מחפש את השרת של החברה לפי שם. שירות DNS שחוסם עוקבים עונה \"אין שרת כזה\", כך שלנתונים אין לאן להגיע. ל-Android יש את זה כ-DNS פרטי: לא צריך אפליקציה, ומקום ה-VPN היחיד נשאר פנוי ל-VPN אמיתי. החסימה היא לפי שם בלבד, לכן לפעמים פרסומת או קישור שעובר דרך עוקב לא ייפתחו; החזרת ה-DNS הפרטי לקדמותו לוקחת רגע.';

  @override
  String get dnsServicesTitle => 'שירותים שחוסמים עוקבים';

  @override
  String get dnsCopy => 'העתקת השם';

  @override
  String dnsCopied(String host) {
    return 'הועתק $host.';
  }

  @override
  String get dnsAboutAdguard => 'חוסם פרסומות ועוקבים. חינם, בלי חשבון.';

  @override
  String get dnsAboutAdguardFamily => 'חוסם גם אתרי מבוגרים ומפעיל חיפוש בטוח.';

  @override
  String get dnsAboutDns4eu =>
      'חוסם פרסומות ועוקבים. בתמיכת האיחוד האירופי, חינם, בלי חשבון.';

  @override
  String get dnsServicesNote =>
      'השירות שנבחר רואה את השמות שהטלפון מחפש, כמו שספק האינטרנט רואה היום. ל-ZT Privacy אין קשר לשירותים האלה. נבדק ב-6 בדצמבר 2026.';

  @override
  String get dnsHowTitle => 'איך מגדירים';

  @override
  String get dnsHow =>
      '1. מעתיקים שם מהרשימה למעלה.\n2. פותחים למטה את \"רשת ואינטרנט\", ואז \"DNS פרטי\".\n3. בוחרים \"שם מארח של ספק DNS פרטי\", מדביקים את השם ושומרים.\n4. חוזרים לכאן ומריצים את הבדיקה.';

  @override
  String get dnsOpenSettings => 'פתיחת רשת ואינטרנט';

  @override
  String get dnsTestTitle => 'בדיקה';

  @override
  String get dnsTestIntro =>
      'שואל את ה-DNS של הטלפון על חמישה שרתי מעקב של חברות שונות, ועל zerotrust.bz כדי לוודא שהטלפון מחובר.';

  @override
  String get dnsTest => 'בדיקת חסימה';

  @override
  String get dnsTesting => 'בודק…';

  @override
  String dnsResultBlocks(int blocked, int total) {
    return 'החסימה עובדת: $blocked מתוך $total שרתי מעקב נחסמו.';
  }

  @override
  String dnsResultPartly(int blocked, int total) {
    return 'רק $blocked מתוך $total שרתי מעקב נחסמו: ה-DNS הזה חוסם מעטים, לא את רובם.';
  }

  @override
  String get dnsResultNone => 'שום דבר לא נחסם: כל שרתי המעקב נמצאו.';

  @override
  String get dnsResultOffline =>
      'הטלפון לא הצליח לחפש שום דבר כרגע, לכן אי אפשר לדעת אם יש חסימה. כדאי לבדוק את החיבור ולנסות שוב.';

  @override
  String get dnsHostBlocked => 'נחסם';

  @override
  String get dnsHostAnswered => 'נמצא';

  @override
  String get dnsHostTimeout => 'אין תשובה בזמן';

  @override
  String get dnsTestCache =>
      'ההגדרה שונתה הרגע? הטלפון זוכר תשובות לזמן קצר: כדאי לחכות דקה ולבדוק שוב.';

  @override
  String get dnsTestPrivacy =>
      'הבדיקה רק מחפשת את השמות האלה דרך ה-DNS של הטלפון. שום דבר לא מורד מהם, ושום דבר אחר לא נשלח.';

  @override
  String get accountTile => 'חשבון ZT';

  @override
  String get accountTileSub => 'איפה הוא מחובר, מה נשמר בשרת ומה משותף';

  @override
  String accountLoadFailed(String error) {
    return 'לא ניתן היה להגיע לשרת החשבון: $error';
  }

  @override
  String accountEmail(String email) {
    return 'החשבון: $email';
  }

  @override
  String accountDeletion(String date) {
    return 'החשבון הזה מתוכנן להימחק ב-$date. עדיין אפשר לשמור אותו, בהגדרות.';
  }

  @override
  String get accountAllGood => 'אין בחשבון שום דבר שדורש תשומת לב.';

  @override
  String accountOldSignIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count כניסות לא שימשו 90 יום',
      one: 'כניסה אחת לא שימשה 90 יום',
    );
    return '$_temp0';
  }

  @override
  String get accountOldSignInsText =>
      'כנראה טלפון ישן או אפליקציה שהוסרה. אין נזק בסיום שלהן: אפליקציה שעדיין בשימוש תבקש להתחבר מחדש.';

  @override
  String get accountEndOld => 'לסיים אותן';

  @override
  String accountAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count אנשים ענו להזמנות ומחכים לאישור',
      one: 'מישהו ענה להזמנה ומחכה לאישור',
    );
    return '$_temp0';
  }

  @override
  String get accountAnsweredText =>
      'האישור או ביטול ההזמנה נעשים באפליקציה שממנה היא נשלחה. כדאי לאשר רק מי שמצפים לו.';

  @override
  String get accountRecovery => 'האם מפתח השחזור שמור במקום בטוח?';

  @override
  String get accountRecoveryText =>
      'זו הדרך היחידה לחזור לחשבון אם הסיסמה נשכחת. אף אחד, גם לא Zero Trust, לא יכול לאפס את הסיסמה ולהשאיר את הנתונים קריאים.';

  @override
  String get accountRecoveryKept => 'הוא שמור במקום בטוח';

  @override
  String get accountRecoveryNew => 'יצירת מפתח חדש בהגדרות';

  @override
  String accountOpenInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count קישורי הזמנה עדיין פעילים',
      one: 'קישור הזמנה אחד עדיין פעיל',
    );
    return '$_temp0';
  }

  @override
  String get accountOpenInvitesText =>
      'כל מי שיש לו את הקישור יכול לבקש להצטרף עד שהוא פג. קישור שכבר לא צריך אפשר לבטל באפליקציה שלו.';

  @override
  String accountSignInsTitle(int count) {
    return 'כניסות פעילות ($count)';
  }

  @override
  String get accountSignInsIntro =>
      'כל אפליקציית ZT מתחברת בנפרד, לכן טלפון מופיע פעם אחת לכל אפליקציית ZT שמותקנת בו.';

  @override
  String get accountSignInUnknown => 'אפליקציית ZT (גרסה ישנה)';

  @override
  String get accountSignInThis => 'האפליקציה הזאת בטלפון הזה';

  @override
  String accountSignInDates(String since, String used) {
    return 'מאז $since, שימוש אחרון $used';
  }

  @override
  String accountSignInAddress(String address) {
    return 'מהכתובת $address';
  }

  @override
  String get accountEnd => 'סיום הכניסה הזאת';

  @override
  String get accountEndTitle => 'לסיים את הכניסה הזאת?';

  @override
  String get accountEndText =>
      'האפליקציה ההיא תתנתק תוך שעה ותבקש את הסיסמה בפעם הבאה. שום דבר לא נמחק.';

  @override
  String get accountEndOldTitle => 'לסיים את הכניסות שלא שימשו 90 יום?';

  @override
  String get accountEndOthers => 'התנתקות מכל המקומות האחרים';

  @override
  String get accountEndOthersTitle => 'להתנתק מכל המקומות האחרים?';

  @override
  String get accountEndOthersText =>
      'כל שאר אפליקציות ZT, בטלפון הזה ובאחרים, יתנתקו תוך שעה ויבקשו את הסיסמה בפעם הבאה. שום דבר לא נמחק.';

  @override
  String get accountEndConfirm => 'סיום';

  @override
  String get accountEndOthersConfirm => 'התנתקות';

  @override
  String get accountCancel => 'ביטול';

  @override
  String accountEnded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count כניסות הסתיימו.',
      one: 'כניסה אחת הסתיימה.',
    );
    return '$_temp0';
  }

  @override
  String get accountEndedOthers => 'בוצעה התנתקות מכל המקומות האחרים.';

  @override
  String accountEndFailed(String error) {
    return 'זה לא הצליח: $error';
  }

  @override
  String get accountDataTitle => 'בשרת';

  @override
  String accountDataIntro(String size) {
    return 'נחתם במפתח של החשבון בטלפון לפני שהוא יוצא: השרת שומר אותו אבל לא יכול לקרוא אותו. בסך הכול $size.';
  }

  @override
  String get accountDataNone => 'עדיין לא נשמר כלום בשרת.';

  @override
  String accountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פריטים',
      one: 'פריט אחד',
    );
    return '$_temp0';
  }

  @override
  String accountFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count קבצים',
      one: 'קובץ אחד',
    );
    return '$_temp0';
  }

  @override
  String accountLastChange(String date) {
    return 'שינוי אחרון $date';
  }

  @override
  String get accountSettings => 'הורדת הנתונים או מחיקת החשבון, בהגדרות';

  @override
  String get accountShareTitle => 'שיתוף';

  @override
  String get accountShareNone => 'שום דבר לא משותף.';

  @override
  String accountSpaceAdmin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'בניהול החשבון הזה, $count אנשים בו',
      one: 'בניהול החשבון הזה, עוד אין בו אף אחד אחר',
    );
    return '$_temp0';
  }

  @override
  String accountSpaceMember(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count אנשים בו',
      one: 'רק החשבון הזה בו',
    );
    return '$_temp0';
  }

  @override
  String accountInviteOpen(String date) {
    return 'קישור הזמנה, פעיל עד $date';
  }

  @override
  String get accountInviteAnswered => 'הזמנה שנענתה, מחכה לאישור';

  @override
  String accountLocation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'המיקום האחרון משותף עם $count מעגלי משפחה',
      one: 'המיקום האחרון משותף עם מעגל משפחה אחד',
    );
    return '$_temp0';
  }

  @override
  String accountLocationSent(String date) {
    return 'נשלח לאחרונה $date';
  }

  @override
  String get accountPublicTitle => 'קישורים שכל אחד יכול לפתוח';

  @override
  String get accountPublicText =>
      'לא צריך חשבון ZT כדי לפתוח אותם. הם פגים מעצמם, או שאפשר לעצור אותם באפליקציה שלהם.';

  @override
  String accountTripLinks(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count קישורי טיול של Family, האחרון פעיל עד $date',
      one: 'קישור טיול אחד של Family, פעיל עד $date',
    );
    return '$_temp0';
  }

  @override
  String accountBookingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count דפי הזמנת פגישות ב-Calendar',
      one: 'דף הזמנת פגישות אחד ב-Calendar',
    );
    return '$_temp0';
  }

  @override
  String accountPolls(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count סקרי פגישה פתוחים, האחרון עד $date',
      one: 'סקר פגישה פתוח אחד, עד $date',
    );
    return '$_temp0';
  }

  @override
  String get accountPasswordTitle => 'סיסמה';

  @override
  String get accountPrivacy =>
      'הדף הזה מבקש משרת החשבון רק את הרשומות של החשבון עצמו, כמספרים, גדלים ותאריכים. שום דבר על הטלפון או על האפליקציות שבו לא נשלח.';

  @override
  String get historyTitle => 'לאורך זמן';

  @override
  String get historyEmpty =>
      'הציון נרשם בכל יום שבו האפליקציה נפתחת, בטלפון הזה בלבד. הקו מתחיל מהיום השני.';

  @override
  String historyRange(String from, String to, int low, int high) {
    return '$from עד $to: הכי נמוך $low, הכי גבוה $high';
  }

  @override
  String get monthTile => 'החודש הזה';

  @override
  String get monthTileSub => 'מה תוקן ומה חדש';

  @override
  String get monthNone =>
      'עוד אין יום קודם להשוות אליו. זה יופיע מהיום השני שבו האפליקציה נפתחת.';

  @override
  String monthScore(String date, int then, int now) {
    return 'מאז $date הציון השתנה מ-$then ל-$now.';
  }

  @override
  String monthScoreSame(String date, int now) {
    return 'מאז $date הציון נשאר $now.';
  }

  @override
  String monthFixed(int count) {
    return 'תוקן או נעלם ($count)';
  }

  @override
  String get monthFixedNote => 'זה כולל ממצאים שסומנו כבסדר ואפליקציות שהוסרו.';

  @override
  String monthAdded(int count) {
    return 'חדש ($count)';
  }

  @override
  String get monthNothingChanged => 'שום ממצא לא נוסף או נעלם.';

  @override
  String monthChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נמצאו $count שינויים באפליקציות',
      one: 'נמצא שינוי אחד באפליקציות',
      zero: 'לא נמצאו שינויים באפליקציות',
    );
    return '$_temp0';
  }

  @override
  String get monthPhoneOnly =>
      'נשמר בטלפון הזה בלבד, בקובץ של סריקת העוקבים. הוא אף פעם לא נשמר בחשבון.';

  @override
  String get checkupSetting => 'תזכורת חודשית לבדיקה';

  @override
  String get checkupSettingSub =>
      'התראה פעם בחודש, מהבדיקה היומית. היא אומרת רק שהגיע הזמן.';

  @override
  String get checkupNeedsDaily => 'דורש את הבדיקה היומית, תחת \"מה השתנה\".';

  @override
  String get checkupTitle => 'בדיקת פרטיות חודשית';

  @override
  String get checkupText => 'כמה דקות: מה השתנה החודש, ומה כדאי לתקן עכשיו.';

  @override
  String widgetChecked(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'נבדק ב-$dateString';
  }

  @override
  String get widgetHint =>
      'וידג\'ט במסך הבית יכול להציג את הציון הזה ואת מספר הדברים לבדיקה, אף פעם לא אילו. הוא נמצא ברשימת הווידג\'טים של מסך הבית.';

  @override
  String get altTitle => 'אפליקציות ידידותיות יותר';

  @override
  String get altToolSub => 'אפליקציות אחרות לאותן מטרות ששולחות פחות מידע';

  @override
  String get altIntro =>
      'אפליקציות שעושות את אותה עבודה כמו אפליקציות בטלפון הזה ושולחות פחות מידע. הרשימה נמצאת בתוך האפליקציה וההתאמה נעשית בטלפון: שום דבר לא נבדק או נשלח. נגיעה באחת פותחת את האתר שלה.';

  @override
  String get altNone =>
      'אף אחת מהאפליקציות שהרשימה מכירה לא נמצאת בטלפון הזה, או שהחלופות שלהן כבר כאן.';

  @override
  String altFor(String app) {
    return 'במקום $app';
  }

  @override
  String get appAltTitle => 'חלופות ידידותיות יותר';

  @override
  String get altZt => 'נחתם בטלפון לפני הסנכרון';

  @override
  String get altOpenSource => 'קוד פתוח';

  @override
  String get altNoAccount => 'בלי חשבון';

  @override
  String get altNoAds => 'בלי פרסומות';

  @override
  String get altEndToEnd => 'מוצפן מקצה לקצה';

  @override
  String get altOffline => 'עובד בלי אינטרנט';

  @override
  String get deepTile => 'מצלמה, מיקרופון ומיקום';

  @override
  String get deepTileSetup =>
      'איזו אפליקציה השתמשה בהם ומתי: צעד חד-פעמי במחשב';

  @override
  String deepTileSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count אפליקציות השתמשו בהם ב-7 הימים האחרונים',
      one: 'אפליקציה אחת השתמשה בהם ב-7 הימים האחרונים',
      zero: 'אף אפליקציה לא השתמשה בהם ב-7 הימים האחרונים',
    );
    return '$_temp0';
  }

  @override
  String get deepTitle => 'מצלמה, מיקרופון ומיקום';

  @override
  String get deepIntro =>
      'הרישום של אנדרואיד עצמו: מתי כל אפליקציה השתמשה בהם בפעם האחרונה, על המסך או ברקע. נקרא בטלפון הזה ולא נשלח לשום מקום.';

  @override
  String get deepCamera => 'מצלמה';

  @override
  String get deepMicrophone => 'מיקרופון';

  @override
  String get deepLocation => 'מיקום';

  @override
  String get deepContacts => 'אנשי קשר';

  @override
  String get deepNoneOfKind => 'אף אפליקציה לא השתמשה בזה.';

  @override
  String get deepNow => 'בשימוש עכשיו';

  @override
  String deepLast(String time) {
    return 'שימוש אחרון: $time';
  }

  @override
  String deepRefused(String time) {
    return 'אנדרואיד סירב: $time';
  }

  @override
  String get deepWhy =>
      'אנדרואיד שומר רישום של איזו אפליקציה השתמשה לאחרונה במצלמה, במיקרופון, במיקום או באנשי הקשר, ומתי. הוא מאפשר לאפליקציה לקרוא את הרישום הזה רק אחרי צעד חד-פעמי במחשב.';

  @override
  String get deepStepsTitle => 'הצעד במחשב';

  @override
  String get deepStep1 => 'להתקין במחשב את כלי הפלטפורמה של אנדרואיד (adb).';

  @override
  String get deepStep2 =>
      'בטלפון, להפעיל ניפוי באגים ב-USB באפשרויות למפתחים, ולחבר אותו למחשב בכבל.';

  @override
  String get deepStep3 => 'במחשב, להריץ פעם אחת:';

  @override
  String get deepStep4 =>
      'לכבות שוב את ניפוי הבאגים ב-USB. הצעד נשמר עד שהאפליקציה מוסרת.';

  @override
  String get deepCopy => 'העתקה';

  @override
  String get deepCopied => 'הועתק.';

  @override
  String get deepCheck => 'לבדוק שוב';

  @override
  String get deepGrantedNoRecord =>
      'הצעד בוצע, אבל אנדרואיד לא נתן רישום בטלפון הזה.';

  @override
  String get deepNoComputerTitle => 'בלי מחשב';

  @override
  String get deepNoComputer =>
      'לוח הבקרה של הפרטיות של אנדרואיד, תחת פרטיות בהגדרות, מציג את 24 השעות האחרונות.';

  @override
  String get deepOpenPrivacy => 'פתיחת הגדרות הפרטיות';

  @override
  String get closeTitle => 'חשבונות ישנים';

  @override
  String get closeToolSub =>
      'סגירת חשבון, או בקשה משירות לקבל עותק של המידע או למחוק אותו';

  @override
  String get closeIntro =>
      'איפה ואיך סוגרים חשבון, מתוך הרשימה של JustDeleteMe שנמצאת בתוך האפליקציה, ומכתבים שמבקשים משירות את המידע או את מחיקתו. החיפוש נעשה בטלפון; שום דבר לא נבדק ברשת.';

  @override
  String get closeSearch => 'חיפוש שירות';

  @override
  String get closeWatched => 'מתוך מעקב הדליפות';

  @override
  String get closeWatchedNone => 'שירותים שנוספו במעקב הדליפות יופיעו כאן.';

  @override
  String get closeNotListed => 'לא ברשימה';

  @override
  String get closeNoResults => 'אין ברשימה שירות בשם הזה.';

  @override
  String closeWriteTo(String service) {
    return 'מכתב אל $service';
  }

  @override
  String get closeCredit => 'רשימת החשבונות: JustDeleteMe, ברישיון MIT.';

  @override
  String get closeEasy => 'קל: יש דרך פשוטה לסגור אותו';

  @override
  String get closeMedium => 'בינוני: כמה צעדים נוספים';

  @override
  String get closeHard => 'קשה: צריך לבקש, לרוב בדוא\"ל או בטלפון';

  @override
  String get closeLimited => 'חלקי: רק חלק מהמידע אפשר למחוק';

  @override
  String get closeImpossible => 'אי אפשר לסגור, לפי הרשימה';

  @override
  String get closeUnknown => 'לא ידוע כמה קשה';

  @override
  String get closeNotes => 'איך, לפי הרשימה';

  @override
  String get closeNotesEnglish => 'ההערות ברשימה הן באנגלית.';

  @override
  String get closeOpenPage => 'פתיחת הדף לסגירת החשבון';

  @override
  String get closeLetter => 'כתיבת מכתב';

  @override
  String letterTitle(String service) {
    return 'מכתב אל $service';
  }

  @override
  String get letterKindCopy => 'עותק של המידע שלי';

  @override
  String get letterKindDelete => 'מחיקת החשבון והמידע';

  @override
  String get letterLawGdpr => 'GDPR (אירופה)';

  @override
  String get letterLawIsrael => 'החוק הישראלי';

  @override
  String get letterLawNone => 'בלי חוק';

  @override
  String get letterLanguage => 'שפת המכתב';

  @override
  String get letterEnglish => 'אנגלית';

  @override
  String get letterHebrew => 'עברית';

  @override
  String get letterName => 'שם מלא';

  @override
  String get letterAccount => 'דוא\"ל או שם משתמש של החשבון שם';

  @override
  String get letterGdprNote =>
      'ה-GDPR חל על שירותים באירופה ועל כל שירות שמציע את עצמו לאנשים שם. הוא נותן חודש להשיב, ושירות רשאי להאריך בעוד חודשיים לבקשה מורכבת.';

  @override
  String get letterIsraelNote =>
      'חוק הגנת הפרטיות נותן זכות לעיין במידע האישי שמאגר מחזיק, ולהוציא אותו ממאגרי דיוור ישיר. כדאי לשמור את תאריך שליחת המכתב.';

  @override
  String get letterNotAdvice =>
      'נקודת התחלה, לא ייעוץ משפטי. המכתב נכתב בטלפון, ונשלח רק בשליחה מכאן.';

  @override
  String get letterCopy => 'העתקה';

  @override
  String get letterCopied => 'המכתב הועתק.';

  @override
  String get letterShare => 'שיתוף';

  @override
  String letterEmail(String address) {
    return 'דוא\"ל אל $address';
  }

  @override
  String get accountAppsTitle => 'אפליקציות ZT בטלפון הזה';

  @override
  String get accountAppsIntro =>
      'איך כל אפליקציית ZT ננעלת בטלפון הזה. אפליקציה מוסרת רק את זה, ורק לאפליקציות שחתומות באותו מפתח.';

  @override
  String get accountAppsNone => 'אין אפליקציות ZT אחרות בטלפון הזה.';

  @override
  String get protectLocksNow => 'ננעלת מיד כשיוצאים ממנה';

  @override
  String protectLocksAfter(int minutes) {
    return 'ננעלת אחרי $minutes דק׳';
  }

  @override
  String get protectNeverLocks => 'לא ננעלת מעצמה';

  @override
  String get protectStaysUnlocked => 'נשארת פתוחה גם אחרי סגירה';

  @override
  String get protectBiometric => 'פתיחה בטביעת אצבע פעילה';

  @override
  String get protectScreenshots => 'צילומי מסך מותרים';

  @override
  String get protectLocal => 'בשימוש בלי חשבון';

  @override
  String get protectNotOpened =>
      'יש לפתוח אותה פעם אחת כדי לראות איך היא ננעלת';

  @override
  String get protectUpdate => 'יש לעדכן אותה כדי לראות איך היא ננעלת';

  @override
  String get protectOtherKey =>
      'גרסת בדיקה שחתומה במפתח אחר, ולכן היא לא מוסרת';

  @override
  String get protectNoAnswer => 'היא לא ענתה';

  @override
  String get protectWeakHint =>
      'כדי שתינעל מהר יותר או תוסתר מצילומי מסך: לפתוח אותה, ואז הגדרות.';

  @override
  String get fixLaterButton => 'לתקן אחר כך ב-ZT Tasks';

  @override
  String get fixLaterHint =>
      'ZT Tasks תיפתח עם זה ממולא, ליום בעוד שבוע. שום דבר לא נשמר לפני שמירה שם.';

  @override
  String get fixLaterNotes => 'מ-ZT Privacy: פתיחת הממצא שם מובילה ישר להגדרה.';

  @override
  String get tasksNotOpened => 'ZT Tasks לא נפתחה.';

  @override
  String get letterRemindButton => 'תזכורת ב-ZT Tasks';

  @override
  String get letterRemindHintGdpr =>
      'לאחר השליחה: משימה לבדוק אם הגיעה תשובה, ליום בעוד חודש.';

  @override
  String get letterRemindHintOther =>
      'לאחר השליחה: משימה לבדוק אם הגיעה תשובה, ליום בעוד 30 יום.';

  @override
  String letterReminderTitle(String service) {
    return 'לבדוק את התשובה של $service';
  }

  @override
  String letterReminderNotesCopy(String service) {
    return 'נשלחה בקשה ל-$service לקבל עותק של המידע שלי. אם לא הגיעה תשובה, לכתוב שוב.';
  }

  @override
  String letterReminderNotesDelete(String service) {
    return 'נשלחה בקשה ל-$service למחוק את המידע שלי. אם זה לא נעשה, לכתוב שוב.';
  }
}
