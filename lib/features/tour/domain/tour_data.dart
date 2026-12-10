import 'package:flutter/material.dart';

class TourStepItem {
  const TourStepItem({
    required this.titleEn,
    required this.titleTe,
    required this.bodyEn,
    required this.bodyTe,
    required this.icon,
    this.tabHintEn,
    this.tabHintTe,
  });

  final String titleEn;
  final String titleTe;
  final String bodyEn;
  final String bodyTe;
  final IconData icon;
  final String? tabHintEn;
  final String? tabHintTe;

  String title({required bool isTelugu}) => isTelugu ? titleTe : titleEn;
  String body({required bool isTelugu}) => isTelugu ? bodyTe : bodyEn;
  String? tabHint({required bool isTelugu}) => isTelugu ? tabHintTe : tabHintEn;
}

class TourChapter {
  const TourChapter({
    required this.id,
    required this.minutes,
    required this.titleEn,
    required this.titleTe,
    required this.icon,
    required this.steps,
  });

  final String id;
  final int minutes;
  final String titleEn;
  final String titleTe;
  final IconData icon;
  final List<TourStepItem> steps;

  String title({required bool isTelugu}) => isTelugu ? titleTe : titleEn;
}

/// Complete 8-chapter bilingual look-only walkthrough adapted from
/// `docs/flutter-handoff/reference/tourSteps.js`.
abstract final class GuidedTourCatalog {
  static const List<TourChapter> chapters = [
    TourChapter(
      id: 'welcome',
      minutes: 2,
      titleEn: 'Welcome & top bar',
      titleTe: 'స్వాగతం మరియు పై బార్',
      icon: Icons.waving_hand_outlined,
      steps: [
        TourStepItem(
          icon: Icons.menu_book_outlined,
          titleEn: 'Welcome to FinRoute Collect',
          titleTe: 'FinRoute Collect కు స్వాగతం',
          bodyEn:
              'This guide walks you through each part of the app. It is look-only: nothing is changed or saved while you browse.',
          bodyTe:
              'ఈ గైడ్ యాప్‌లోని ప్రతి భాగాన్ని చూపిస్తుంది. ఇది చూపిస్తుంది మాత్రమే: గైడ్ నడుస్తున్నప్పుడు ఏదీ మారదు, సేవ్ కాదు.',
        ),
        TourStepItem(
          icon: Icons.cloud_done_outlined,
          titleEn: 'Live save status',
          titleTe: 'సేవ్ స్థితి',
          bodyEn:
              '"Saved" means every entry has reached your private database. If it turns amber or red, your changes stay safely on this phone and sync automatically once signal returns.',
          bodyTe:
              '"సేవ్ ✓" అంటే అన్నీ మీ డేటాబేస్‌కు చేరాయి. ఇది పసుపు లేదా ఎరుపుగా మారితే, మీ మార్పులు ఈ ఫోన్‌లో భద్రంగా ఉండి సిగ్నల్ వచ్చాక స్వయంచాలకంగా పంపబడతాయి.',
          tabHintEn: 'Top bar',
          tabHintTe: 'పై బార్',
        ),
        TourStepItem(
          icon: Icons.translate_rounded,
          titleEn: 'Telugu or English anytime',
          titleTe: 'తెలుగు లేదా ఇంగ్లీష్',
          bodyEn:
              'Switch between EN and తెలుగు from the top bar at any time. Your ledger data stays untouched.',
          bodyTe:
              'పై బార్ నుండి ఎప్పుడైనా భాష మార్చుకోండి. మీ డేటా అలాగే ఉంటుంది.',
          tabHintEn: 'Top bar',
          tabHintTe: 'పై బార్',
        ),
      ],
    ),
    TourChapter(
      id: 'collect',
      minutes: 2,
      titleEn: 'Quick weekly collect',
      titleTe: 'త్వరిత వారపు వసూలు',
      icon: Icons.bolt_rounded,
      steps: [
        TourStepItem(
          icon: Icons.calendar_today_outlined,
          titleEn: 'Pick your collection week',
          titleTe: 'వసూలు వారం ఎంచుకోండి',
          bodyEn:
              'Tap the week heading at the top of Collect to switch Sundays or add the next Sunday column. The progress bar tracks how many borrowers have paid this week.',
          bodyTe:
              'ఆదివారం మార్చడానికి లేదా కొత్త వారం జోడించడానికి పైనున్న వారం పేరుపై నొక్కండి. ఈ వారం ఎంతమంది చెల్లించారో పురోగతి బార్ చూపిస్తుంది.',
          tabHintEn: 'Collect tab',
          tabHintTe: 'వసూలు ట్యాబ్',
        ),
        TourStepItem(
          icon: Icons.flash_on_rounded,
          titleEn: 'One-tap Last wk & Clear presets',
          titleTe: 'గత వారం & పూర్తి బకాయి చిప్స్',
          bodyEn:
              'Type an amount and tap Save & next to jump straight to the next borrower, or tap "Last wk" / "Clear" chips to fill and save in one thumb tap.',
          bodyTe:
              'మొత్తం నమోదు చేసి "సేవ్ & తదుపరి" నొక్కితే తదుపరి కస్టమర్‌కు వెళ్తుంది. లేదా "గత వారం" / "పూర్తి బకాయి" చిప్‌తో ఒకే ట్యాప్‌లో సేవ్ చేయండి.',
          tabHintEn: 'Collect tab',
          tabHintTe: 'వసూలు ట్యాబ్',
        ),
      ],
    ),
    TourChapter(
      id: 'ledger',
      minutes: 3,
      titleEn: 'The ledger & full matrix',
      titleTe: 'లెడ్జర్ మరియు పూర్తి పట్టిక',
      icon: Icons.receipt_long_outlined,
      steps: [
        TourStepItem(
          icon: Icons.analytics_outlined,
          titleEn: 'Live summary KPIs',
          titleTe: 'సారాంశ కార్డులు',
          bodyEn:
              'Original capital, total payable, collected so far, balance still due, and net cash in hand update instantly as you enter payments.',
          bodyTe:
              'అసలు మొత్తం, మొత్తం చెల్లించాల్సింది, వసూలైంది, మిగిలిన బాకీ, మరియు చేతిలో ఉన్న నగదు మీరు చెల్లింపులు నమోదు చేసినప్పుడే మారుతాయి.',
          tabHintEn: 'Ledger tab',
          tabHintTe: 'లెడ్జర్ ట్యాబ్',
        ),
        TourStepItem(
          icon: Icons.grid_on_rounded,
          titleEn: 'Cards & sticky Full table view',
          titleTe: 'జాబితా & పూర్తి పట్టిక',
          bodyEn:
              'Browse village-by-village borrower cards or switch to Full table to scroll sideways across all weeks while keeping customer names pinned on the left.',
          bodyTe:
              'గ్రామాల వారీగా జాబితా చూడండి లేదా పూర్తి పట్టిక (Full table) లో కస్టమర్ పేరు ఎడమవైపు స్థిరంగా ఉంచి అన్ని వారాలను చూడండి.',
          tabHintEn: 'Ledger tab',
          tabHintTe: 'లెడ్జర్ ట్యాబ్',
        ),
        TourStepItem(
          icon: Icons.person_outline_rounded,
          titleEn: 'Borrower quick sheet',
          titleTe: 'కస్టమర్ వివరాల షీట్',
          bodyEn:
              'Tap any customer to view all weekly payments, call or send a WhatsApp reminder, move them to another village, edit details, renew, or archive.',
          bodyTe:
              'ఏ కస్టమర్ పైనైనా నొక్కి వారి వారపు చెల్లింపులు చూడండి, కాల్ లేదా WhatsApp రిమైండర్ పంపండి, గ్రామం మార్చండి, లేదా లోన్ పునరుద్ధరించండి.',
          tabHintEn: 'Ledger tab',
          tabHintTe: 'లెడ్జర్ ట్యాబ్',
        ),
      ],
    ),
    TourChapter(
      id: 'adding',
      minutes: 1,
      titleEn: 'Adding customers, villages & weeks',
      titleTe: 'కస్టమర్లు, గ్రామాలు, వారాలు జోడించడం',
      icon: Icons.person_add_alt_1_outlined,
      steps: [
        TourStepItem(
          icon: Icons.person_add_alt_1_outlined,
          titleEn: 'Add customers & villages',
          titleTe: 'కస్టమర్ మరియు గ్రామం జోడించండి',
          bodyEn:
              'Register new loans with name (English or Telugu), village, original capital, total payable, mobile number, and issue date.',
          bodyTe:
              'కొత్త లోన్ నమోదు చేయండి: పేరు (తెలుగు / ఇంగ్లీష్), గ్రామం, అసలు మొత్తం, చెల్లించాల్సిన మొత్తం, ఫోన్ మరియు తేదీ.',
          tabHintEn: 'More → Route setup',
          tabHintTe: 'మరిన్ని → రూట్ నిర్వహణ',
        ),
        TourStepItem(
          icon: Icons.date_range_outlined,
          titleEn: 'Weekly columns & +7 day dates',
          titleTe: 'వారపు కాలమ్‌లు & +7 రోజుల తేదీలు',
          bodyEn:
              'Add the next Sunday column anytime. Editing Week 1 automatically shifts every following week by +7 days until a period is closed.',
          bodyTe:
              'కొత్త ఆదివారం ఎప్పుడైనా జోడించండి. వారం 1 తేదీని మార్చితే మిగతా వారాలు +7 రోజుల చొప్పున స్వయంచాలకంగా మారతాయి.',
          tabHintEn: 'More → Route setup',
          tabHintTe: 'మరిన్ని → రూట్ నిర్వహణ',
        ),
      ],
    ),
    TourChapter(
      id: 'cash',
      minutes: 2,
      titleEn: 'Weekly cash settlement',
      titleTe: 'వారపు నగదు లెక్క',
      icon: Icons.account_balance_wallet_outlined,
      steps: [
        TourStepItem(
          icon: Icons.calculate_outlined,
          titleEn: 'Rolling opening & closing cash',
          titleTe: 'మునుపటి మరియు నికర చేతిలో నగదు',
          bodyEn:
              'Collections received are added automatically from customer entries. Enter expenses, new loans given, and salaries — net cash carries into next Sunday.',
          bodyTe:
              'వచ్చిన వసూళ్లు కస్టమర్ చెల్లింపుల నుండి స్వయంచాలకంగా వస్తాయి. ఖర్చులు, ఇచ్చిన లోన్లు, జీతాలు నమోదు చేస్తే నికర నగదు వచ్చే ఆదివారానికి బదిలీ అవుతుంది.',
          tabHintEn: 'Cash tab',
          tabHintTe: 'నగదు ట్యాబ్',
        ),
        TourStepItem(
          icon: Icons.menu_book_rounded,
          titleEn: 'Cash book overview',
          titleTe: 'నగదు పుస్తకం',
          bodyEn:
              'Switch to Cash book in the Cash tab (or inside Periods) to review every week side by side. Weeks in closed periods remain locked with a shield icon.',
          bodyTe:
              'ప్రతి వారం నగదు లెక్కను ఒకే చోట చూడటానికి నగదు ట్యాబ్ లేదా కాలాలలో "నగదు పుస్తకం" ఎంచుకోండి. మూసిన కాలం వారాలకు తాళం గుర్తు ఉంటుంది.',
          tabHintEn: 'Cash tab',
          tabHintTe: 'నగదు ట్యాబ్',
        ),
      ],
    ),
    TourChapter(
      id: 'offline',
      minutes: 1,
      titleEn: 'Working without signal',
      titleTe: 'సిగ్నల్ లేకుండా పని చేయడం',
      icon: Icons.wifi_off_rounded,
      steps: [
        TourStepItem(
          icon: Icons.sync_rounded,
          titleEn: 'Phone-first FIFO sync',
          titleTe: 'ఫోన్‌లో ముందు సేవ్, క్రమంలో సింక్',
          bodyEn:
              'Every payment and edit saves immediately on your phone first. Once signal returns, queued changes sync strictly in the order you made them.',
          bodyTe:
              'ప్రతి చెల్లింపు ముందు ఫోన్‌లో సేవ్ అవుతుంది. సిగ్నల్ వచ్చాక, మీరు చేసిన క్రమంలోనే మార్పులు మీ డేటాబేస్‌కు చేరుతాయి.',
        ),
        TourStepItem(
          icon: Icons.shield_outlined,
          titleEn: 'Safe sign-out protection',
          titleTe: 'సైన్ అవుట్ చేసే ముందు రక్షణ',
          bodyEn:
              'If unsent changes are still waiting when you sign out, the app warns you first and preserves them on this phone until your next online sign-in.',
          bodyTe:
              'పంపాల్సిన మార్పులు ఇంకా మిగిలి ఉంటే సైన్ అవుట్ చేసే ముందు యాప్ హెచ్చరించి వాటిని ఫోన్‌లో భద్రంగా ఉంచుతుంది.',
        ),
      ],
    ),
    TourChapter(
      id: 'periods',
      minutes: 2,
      titleEn: 'Renewals, archive & 4-month periods',
      titleTe: 'పునరుద్ధరణ, ఆర్కైవ్ & 4 నెలల కాలాలు',
      icon: Icons.calendar_view_month_outlined,
      steps: [
        TourStepItem(
          icon: Icons.inventory_2_outlined,
          titleEn: 'Renewals & Loan Archive',
          titleTe: 'పునరుద్ధరణ & లోన్ ఆర్కైవ్',
          bodyEn:
              'Renewing a loan archives the finished cycle and starts a new one. Any archived record can be restored to the active tracker if needed.',
          bodyTe:
              'లోన్ పునరుద్ధరించినప్పుడు పాత చక్రం ఆర్కైవ్‌లో సేవ్ అయ్యి కొత్తది మొదలవుతుంది. అవసరమైతే ఆర్కైవ్ నుండి తిరిగి యాక్టివ్ జాబితాకు తేవచ్చు.',
          tabHintEn: 'More → Loan Archive',
          tabHintTe: 'మరిన్ని → లోన్ ఆర్కైవ్',
        ),
        TourStepItem(
          icon: Icons.lock_clock_outlined,
          titleEn: 'Closing 4-month periods',
          titleTe: '4 నెలల కాలాన్ని మూసివేయడం',
          bodyEn:
              'Every 4 months, review your figures and close the period to store permanent PDF, CSV, and JSON reports in private cloud storage and start clean.',
          bodyTe:
              'ప్రతి 4 నెలలకు సంఖ్యలు సరిచూసి కాలాన్ని మూసివేస్తే PDF, CSV, JSON నివేదికలు శాశ్వతంగా ప్రైవేట్ స్టోరేజ్‌లో భద్రపరచబడతాయి.',
          tabHintEn: 'More → Periods',
          tabHintTe: 'మరిన్ని → కాలాలు',
        ),
      ],
    ),
    TourChapter(
      id: 'records',
      minutes: 2,
      titleEn: 'History, exports & security',
      titleTe: 'చరిత్ర, ఎగుమతులు & భద్రత',
      icon: Icons.verified_user_outlined,
      steps: [
        TourStepItem(
          icon: Icons.history_rounded,
          titleEn: 'Immutable change history',
          titleTe: 'మార్పుల చరిత్ర',
          bodyEn:
              'Search the latest 300 changes across payments, customers, weeks, and cash — showing who changed what and exact old → new values.',
          bodyTe:
              'చెల్లింపులు, కస్టమర్లు, వారాలు, నగదు మార్పుల తాజా 300 రికార్డులను ఎవరు ఏం మార్చారో సహా వెతకండి.',
          tabHintEn: 'More → Change history',
          tabHintTe: 'మరిన్ని → మార్పుల చరిత్ర',
        ),
        TourStepItem(
          icon: Icons.download_outlined,
          titleEn: 'PDF, Excel CSV & full JSON backup',
          titleTe: 'PDF, Excel CSV & పూర్తి JSON బ్యాకప్',
          bodyEn:
              'Share printable A4 Landscape PDF reports, Telugu-safe Excel CSV sheets, or a complete 12-table JSON backup copy ("My data") at any time.',
          bodyTe:
              'ప్రింట్ చేయదగిన PDF నివేదికలు, తెలుగు పేర్లు సరిగ్గా కనిపించే Excel CSV ఫైల్స్, లేదా పూర్తి 12-టేబుల్ JSON బ్యాకప్ ఎప్పుడైనా డౌన్‌లోడ్ చేయండి.',
          tabHintEn: 'More → Exports & backup',
          tabHintTe: 'మరిన్ని → ఎగుమతులు & బ్యాకప్',
        ),
        TourStepItem(
          icon: Icons.phonelink_lock_rounded,
          titleEn: 'One phone at a time',
          titleTe: 'ఒకసారి ఒక ఫోన్ మాత్రమే',
          bodyEn:
              'Your account stays active on one phone at a time to prevent conflicting route edits. Always sign out if using a shared device.',
          bodyTe:
              'తప్పు ఎడిట్లను నివారించడానికి మీ ఖాతా ఒకసారి ఒక ఫోన్‌లో మాత్రమే తెరిచి ఉంటుంది. పంచుకునే ఫోన్‌లో పని అయ్యాక సైన్ అవుట్ చేయండి.',
        ),
      ],
    ),
  ];
}
