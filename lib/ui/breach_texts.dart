import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../breaches/breach.dart';
import '../l10n/l10n.dart';
import 'widgets.dart';

/// The home page of Have I Been Pwned, where the breach data comes from.
/// Its licence asks for a visible link wherever the data is shown.
final haveIBeenPwned = Uri.parse('https://haveibeenpwned.com/');

/// Have I Been Pwned names what leaked in English. The names that come up
/// most are given in Hebrew here; a rare one is shown as it came.
const _hebrewDataClasses = {
  'Email addresses': 'כתובות אימייל',
  'Passwords': 'סיסמאות',
  'Usernames': 'שמות משתמש',
  'Names': 'שמות',
  'IP addresses': 'כתובות IP',
  'Phone numbers': 'מספרי טלפון',
  'Dates of birth': 'תאריכי לידה',
  'Physical addresses': 'כתובות מגורים',
  'Genders': 'מגדר',
  'Geographic locations': 'מיקומים גאוגרפיים',
  'Website activity': 'פעילות באתר',
  'Social media profiles': 'פרופילים ברשתות חברתיות',
  'Password hints': 'רמזים לסיסמה',
  'Security questions and answers': 'שאלות אבטחה ותשובות',
  'Credit cards': 'כרטיסי אשראי',
  'Partial credit card data': 'פרטים חלקיים של כרטיסי אשראי',
  'Bank account numbers': 'מספרי חשבון בנק',
  'Purchases': 'רכישות',
  'Payment histories': 'היסטוריית תשלומים',
  'Government issued IDs': 'מספרי תעודות רשמיות',
  'Passport numbers': 'מספרי דרכון',
  'Social security numbers': 'מספרי ביטוח לאומי',
  'Private messages': 'הודעות פרטיות',
  'Device information': 'פרטי מכשיר',
  'Job titles': 'תפקידים',
  'Employers': 'מעסיקים',
  'Auth tokens': 'אסימוני כניסה',
  'Browser user agent details': 'פרטי דפדפן',
  'Spoken languages': 'שפות',
  'Marital statuses': 'מצב משפחתי',
  'Health insurance information': 'פרטי ביטוח בריאות',
  'Personal health data': 'מידע רפואי אישי',
  'Sexual orientations': 'נטייה מינית',
  'Photos': 'תמונות',
  'Profile photos': 'תמונות פרופיל',
  'Education levels': 'רמת השכלה',
  'Income levels': 'רמת הכנסה',
  'Nationalities': 'אזרחות',
  'Time zones': 'אזורי זמן',
  'Avatars': 'תמונות פרופיל',
  'Account balances': 'יתרות חשבון',
  'Support tickets': 'פניות לתמיכה',
};

/// What leaked, in the app's language where it has the words.
String dataClassName(AppL10n l, String dataClass) =>
    l.localeName.startsWith('he')
    ? _hebrewDataClasses[dataClass] ?? dataClass
    : dataClass;

/// Everything that leaked in [breach], in one line.
String leakedText(AppL10n l, Breach breach) =>
    breach.dataClasses.map((c) => dataClassName(l, c)).join(', ');

const _money = {
  'Credit cards',
  'Partial credit card data',
  'Bank account numbers',
  'Credit card CVV',
  'Payment methods',
};

const _questions = {'Security questions and answers', 'Password hints'};

const _identity = {
  'Government issued IDs',
  'Passport numbers',
  'Social security numbers',
  'Dates of birth',
  'Physical addresses',
  'Driver\'s licenses',
  'Tax identification numbers',
};

/// What to do about [breach], the most pressing first. [service] is what
/// the user calls the service.
List<String> adviceFor(AppL10n l, Breach breach, String service) {
  final leaked = breach.dataClasses.toSet();
  bool any(Set<String> of) => leaked.any(of.contains);
  return [
    if (leaked.contains('Passwords')) ...[
      l.advicePassword(service),
      l.adviceSecondStep(service),
    ],
    if (any(_questions)) l.adviceQuestions,
    if (any(_money)) l.adviceMoney,
    if (any(_identity)) l.adviceIdentity,
    if (leaked.contains('Phone numbers')) l.advicePhone,
    if (leaked.contains('Email addresses')) l.adviceEmail(service),
    l.adviceUnused(service),
  ];
}

/// A day, written the same way in both languages (2026-11-27).
String dateText(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// A large number with its thousands apart, the way the language does it.
String countText(AppL10n l, int count) =>
    NumberFormat.decimalPattern(l.localeName).format(count);

/// "Source: Have I Been Pwned", which opens their site. Shown wherever
/// their data is.
class BreachSourceLink extends ConsumerWidget {
  const BreachSourceLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () => openLink(context, ref, haveIBeenPwned),
          child: Text(
            context.l10n.breachSourceNote,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
