/// A letter to a service: a copy of what it holds, or deleting it.
enum LetterKind { copy, delete }

/// The law the letter names.
enum LetterLaw {
  /// The EU's and the UK's GDPR: any service that offers itself to people
  /// in Europe.
  gdpr,

  /// Israel's Protection of Privacy Law, 5741-1981.
  israel,

  /// No law: a plain request.
  none,
}

class LetterInput {
  const LetterInput({
    required this.service,
    this.kind = LetterKind.copy,
    this.law = LetterLaw.gdpr,
    this.hebrew = false,
    this.name = '',
    this.account = '',
  });

  final String service;
  final LetterKind kind;
  final LetterLaw law;

  /// Written in Hebrew; in English otherwise.
  final bool hebrew;

  /// The person's name, and the email address or user name of their
  /// account with the service.
  final String name;
  final String account;

  LetterInput copyWith({
    LetterKind? kind,
    LetterLaw? law,
    bool? hebrew,
    String? name,
    String? account,
  }) => LetterInput(
    service: service,
    kind: kind ?? this.kind,
    law: law ?? this.law,
    hebrew: hebrew ?? this.hebrew,
    name: name ?? this.name,
    account: account ?? this.account,
  );
}

class Letter {
  const Letter(this.subject, this.body);

  final String subject;
  final String body;

  String get text => '$subject\n\n$body';
}

/// The letter, in its own language whatever the app's is.
Letter writeLetter(LetterInput input, DateTime today) =>
    input.hebrew ? _hebrew(input, today) : _english(input, today);

String _day(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

Letter _english(LetterInput i, DateTime today) {
  final name = i.name.trim().isEmpty ? '[your name]' : i.name.trim();
  final account = i.account.trim().isEmpty
      ? '[the email address or user name of your account]'
      : i.account.trim();
  final service = i.service.trim();
  final copy = i.kind == LetterKind.copy;
  final subject = switch ((i.kind, i.law)) {
    (LetterKind.copy, LetterLaw.gdpr) =>
      'Request for a copy of my personal data (GDPR Article 15)',
    (LetterKind.delete, LetterLaw.gdpr) =>
      'Request to delete my account and personal data (GDPR Article 17)',
    (LetterKind.copy, LetterLaw.israel) =>
      'Request to inspect my information (Protection of Privacy Law, '
          'section 13)',
    (LetterKind.copy, LetterLaw.none) =>
      'Request for a copy of my personal data',
    (LetterKind.delete, _) => 'Request to delete my account and personal data',
  };
  final ask = switch ((i.kind, i.law)) {
    (LetterKind.copy, LetterLaw.gdpr) =>
      'I ask for a copy of all personal data $service holds about me, under '
          'Article 15 of the General Data Protection Regulation (GDPR).',
    (LetterKind.delete, LetterLaw.gdpr) =>
      'I ask $service to delete my account and all personal data it holds '
          'about me, under Article 17 of the General Data Protection '
          'Regulation (GDPR), and to tell anyone it shared my data with to '
          'delete it too (Article 19).',
    (LetterKind.copy, LetterLaw.israel) =>
      'I ask to inspect the information about me that $service holds in '
          'its databases, under section 13 of Israel\'s Protection of '
          'Privacy Law, 5741-1981.',
    (LetterKind.delete, LetterLaw.israel) =>
      'I ask $service to delete my account and the information about me it '
          'holds. If my details are in a database used for direct mailing, I '
          'also ask that they be deleted from it, under section 17F of '
          'Israel\'s Protection of Privacy Law, 5741-1981.',
    (LetterKind.copy, LetterLaw.none) =>
      'I ask for a copy of all personal data $service holds about me.',
    (LetterKind.delete, LetterLaw.none) =>
      'I ask $service to delete my account and all personal data it holds '
          'about me.',
  };
  final details = copy
      ? '\n\nPlease include:\n'
            '- the data itself, in a commonly used electronic format;\n'
            '- why it is used, and on what grounds;\n'
            '- who it was shared with or sold to;\n'
            '- how long it will be kept;\n'
            '- where it came from, if not from me.'
      : '\n\nPlease confirm in writing once it is done.';
  final when = i.law == LetterLaw.gdpr
      ? '\n\nUnder Article 12(3) of the GDPR, please answer within one month '
            'of receiving this request.'
      : '';
  return Letter(
    subject,
    'Hello,\n\n$ask$details\n\n'
    'My account: $account\n'
    'My name: $name$when\n\n'
    'Thank you,\n'
    '$name\n'
    '${_day(today)}',
  );
}

Letter _hebrew(LetterInput i, DateTime today) {
  final name = i.name.trim().isEmpty ? '[שם מלא]' : i.name.trim();
  final account = i.account.trim().isEmpty
      ? '[כתובת הדוא"ל או שם המשתמש של החשבון]'
      : i.account.trim();
  final service = i.service.trim();
  final copy = i.kind == LetterKind.copy;
  final subject = switch ((i.kind, i.law)) {
    (LetterKind.copy, LetterLaw.gdpr) =>
      'בקשה לקבלת עותק של המידע האישי שלי (GDPR, סעיף 15)',
    (LetterKind.delete, LetterLaw.gdpr) =>
      'בקשה למחיקת החשבון והמידע האישי שלי (GDPR, סעיף 17)',
    (LetterKind.copy, LetterLaw.israel) =>
      'בקשה לעיון במידע (חוק הגנת הפרטיות, סעיף 13)',
    (LetterKind.copy, LetterLaw.none) => 'בקשה לקבלת עותק של המידע האישי שלי',
    (LetterKind.delete, _) => 'בקשה למחיקת החשבון והמידע האישי שלי',
  };
  final ask = switch ((i.kind, i.law)) {
    (LetterKind.copy, LetterLaw.gdpr) =>
      'ברצוני לקבל עותק של כל המידע האישי ש-$service מחזיקה עליי, לפי סעיף 15 '
          'של תקנת הגנת המידע הכללית של האיחוד האירופי (GDPR).',
    (LetterKind.delete, LetterLaw.gdpr) =>
      'ברצוני ש-$service תמחק את החשבון שלי ואת כל המידע האישי שהיא מחזיקה '
          'עליי, לפי סעיף 17 של תקנת הגנת המידע הכללית (GDPR), ותודיע על כך '
          'לכל מי שהמידע הועבר אליו (סעיף 19).',
    (LetterKind.copy, LetterLaw.israel) =>
      'ברצוני לעיין במידע עליי ש-$service מחזיקה במאגרי המידע שלה, לפי סעיף '
          '13 לחוק הגנת הפרטיות, התשמ"א-1981.',
    (LetterKind.delete, LetterLaw.israel) =>
      'ברצוני ש-$service תמחק את החשבון שלי ואת המידע עליי שהיא מחזיקה. אם '
          'הפרטים שלי נמצאים במאגר מידע המשמש לדיוור ישיר, ברצוני שיימחקו '
          'ממנו, לפי סעיף 17ו לחוק הגנת הפרטיות, התשמ"א-1981.',
    (LetterKind.copy, LetterLaw.none) =>
      'ברצוני לקבל עותק של כל המידע האישי ש-$service מחזיקה עליי.',
    (LetterKind.delete, LetterLaw.none) =>
      'ברצוני ש-$service תמחק את החשבון שלי ואת כל המידע האישי שהיא מחזיקה '
          'עליי.',
  };
  final details = copy
      ? '\n\nנא לכלול:\n'
            '- את המידע עצמו, בפורמט אלקטרוני נפוץ;\n'
            '- לאיזו מטרה הוא משמש, ועל איזה בסיס;\n'
            '- למי הוא הועבר או נמכר;\n'
            '- כמה זמן הוא יישמר;\n'
            '- מאיפה הוא הגיע, אם לא ממני.'
      : '\n\nנא לאשר בכתב כשהמחיקה הושלמה.';
  final when = i.law == LetterLaw.gdpr
      ? '\n\nלפי סעיף 12(3) של ה-GDPR, נא להשיב בתוך חודש מקבלת הבקשה.'
      : '';
  return Letter(
    subject,
    'שלום,\n\n$ask$details\n\n'
    'החשבון שלי: $account\n'
    'שמי: $name$when\n\n'
    'תודה,\n'
    '$name\n'
    '${_day(today)}',
  );
}
