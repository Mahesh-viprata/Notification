// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'ఫిన్‌రూట్ కలెక్ట్';

  @override
  String get appTagline => 'మైక్రోఫైనాన్స్ మరియు వారపు కలెక్షన్ ట్రాకర్';

  @override
  String get appSubtitle => 'వారపు వసూళ్లు మరియు లెడ్జర్';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTelugu => 'తెలుగు';

  @override
  String get navCollect => 'వసూలు';

  @override
  String get navLedger => 'లెడ్జర్';

  @override
  String get navCash => 'నగదు';

  @override
  String get navMore => 'మరిన్ని';

  @override
  String get navTracker => 'వారపు ట్రాకర్';

  @override
  String get navArchive => 'ముగిసిన లోన్లు';

  @override
  String get navSettings => 'సెట్టింగులు';

  @override
  String get navLogout => 'లాగౌట్';

  @override
  String get kpiOriginalCapital => 'అసలు మొత్తం';

  @override
  String get kpiCapitalBadge => 'అసలు';

  @override
  String get kpiTotalPayable => 'మొత్తం చెల్లించవలసినది';

  @override
  String get kpiCycleBadge => 'చక్రం';

  @override
  String get kpiTotalCollections => 'మొత్తం వసూలు అయినది';

  @override
  String get kpiBalanceDue => 'మిగిలిన బకాయి';

  @override
  String get kpiNetCash => 'చేతిలో ఉన్న నగదు';

  @override
  String get kpiActiveLoans => 'యాక్టివ్ లోన్లు';

  @override
  String get kpiPaidOffLoans => 'పూర్తయిన లోన్లు';

  @override
  String get toolbarSearchPlaceholder =>
      'కస్టమర్ పేరు (తెలుగు / Eng), ఫోన్, ఐడీ తో వెతకండి…';

  @override
  String get toolbarAllStatuses => 'అన్ని రకాలు';

  @override
  String get toolbarActiveOnly => 'యాక్టివ్ లోన్లు మాత్రమే';

  @override
  String get toolbarPaidOffOnly => 'పూర్తయినవి మాత్రమే';

  @override
  String get toolbarFilterVillage => 'గ్రామం ప్రకారం ఫిల్టర్';

  @override
  String get toolbarAllVillages => 'అన్ని గ్రామాలు';

  @override
  String get toolbarFullTable => 'పూర్తి పట్టిక';

  @override
  String get toolbarQuickCollect => 'త్వరిత వసూలు';

  @override
  String get actionAddCustomer => 'కస్టమర్‌ని చేర్చండి';

  @override
  String get actionAddVillage => 'కొత్త గ్రామం';

  @override
  String get actionAddWeek => 'వారం చేర్చండి';

  @override
  String get actionDeleteWeek => 'వారం తొలగించు';

  @override
  String get actionArchiveRenew => 'ఆర్కైవ్ & పునరుద్ధరణ';

  @override
  String get actionRenewLoan => 'లోన్ పునరుద్ధరించు';

  @override
  String get actionExportPdf => 'PDF డౌన్‌లోడ్';

  @override
  String get actionExportCsv => 'CSV డౌన్‌లోడ్';

  @override
  String get actionMyData => 'నా డేటా (JSON బ్యాకప్)';

  @override
  String get actionLenderDetails => 'లెండర్ వివరాలు';

  @override
  String get actionHistory => 'మార్పుల చరిత్ర';

  @override
  String get actionPeriods => 'కాలాలు';

  @override
  String get actionPassword => 'పాస్‌వర్డ్ మార్చండి';

  @override
  String get actionGuide => 'గైడ్';

  @override
  String get actionSyncNow => 'ఇప్పుడే సింక్ చేయండి';

  @override
  String get actionSave => 'భద్రపరచు';

  @override
  String get actionSaveAndNext => 'సేవ్ & తదుపరి';

  @override
  String get actionCancel => 'రద్దు చేయండి';

  @override
  String get actionDelete => 'తొలగించు';

  @override
  String get actionEdit => 'సవరించు';

  @override
  String get actionRefresh => 'తాజాకరించు';

  @override
  String get actionClose => 'మూసివేయి';

  @override
  String get actionConfirm => 'నిర్ధారించండి';

  @override
  String get actionRetry => 'మళ్ళీ ప్రయత్నించండి';

  @override
  String get actionCall => 'కాల్ చేయండి';

  @override
  String get actionWhatsApp => 'వాట్సాప్';

  @override
  String get actionMove => 'మార్చు';

  @override
  String get actionRestore => 'పునరుద్ధరించు';

  @override
  String get statusActive => 'యాక్టివ్';

  @override
  String get statusPaidOff => 'పూర్తయింది';

  @override
  String get statusArchived => 'ఆర్కైవ్ చేయబడింది';

  @override
  String get statusDeleted => 'తొలగించబడింది';

  @override
  String get statusPending => 'పెండింగ్';

  @override
  String get syncAllSaved => 'అన్ని మార్పులు సేవ్ అయ్యాయి ✓';

  @override
  String syncSaving(int count) {
    return '$count సేవ్ అవుతున్నాయి…';
  }

  @override
  String syncWaitingShort(int count) {
    return '$count వేచి ఉన్నాయి';
  }

  @override
  String syncWaiting(int count) {
    return '$count మార్పులు ఇంటర్నెట్ కోసం వేచి ఉన్నాయి. అవి ఈ ఫోన్‌లో భద్రంగా ఉన్నాయి, కనెక్షన్ రాగానే పంపబడతాయి.';
  }

  @override
  String syncFailed(int count) {
    return '$count మార్పులు సేవ్ కాలేదు, మీ పరిశీలన అవసరం.';
  }

  @override
  String syncAuthBlocked(int count) {
    return '$count మార్పులు పంపడం సాధ్యం కాలేదు: దయచేసి లాగౌట్ అయి మళ్ళీ లాగిన్ అవ్వండి. అవి ఈ ఫోన్‌లో భద్రంగా ఉన్నాయి.';
  }

  @override
  String syncNextTry(int seconds) {
    return '$seconds సెకన్లలో మళ్ళీ ప్రయత్నం';
  }

  @override
  String get syncDetails => 'వివరాలు';

  @override
  String get syncHide => 'దాచు';

  @override
  String get syncTryNow => 'ఇప్పుడే ప్రయత్నించు';

  @override
  String get syncLocalDataNotice => 'ఈ ఫోన్‌లో సేవ్ చేసిన డేటా చూపిస్తోంది';

  @override
  String get welcomeBadge => 'ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్';

  @override
  String get welcomeTitle => 'మైక్రోఫైనాన్స్ రూట్ల కోసం వారపు వసూళ్ల లెడ్జర్';

  @override
  String get welcomeSubtitle =>
      'గ్రామాల వారీగా వారపు చెల్లింపులు నమోదు చేయండి, ప్రతి బాకీని వెంటనే చూడండి, నగదు లెక్క తేల్చండి, సిగ్నల్ లేకున్నా పని కొనసాగించండి.';

  @override
  String get welcomeSignIn => 'భాగస్వామి లాగిన్';

  @override
  String get welcomeContactWhatsApp => 'WhatsApp లో సంప్రదించండి';

  @override
  String get welcomePointOffline =>
      'సిగ్నల్ లేకున్నా పనిచేస్తుంది — ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది';

  @override
  String get welcomePointBilingual =>
      'ఇంగ్లీష్ & తెలుగు — తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు';

  @override
  String get welcomePointPeriods =>
      '4 నెలల కాలాలు — శాశ్వత నివేదికలు (PDF, CSV, JSON) భద్రంగా ఉంటాయి';

  @override
  String get welcomePointSingleDevice =>
      'ఒకసారి ఒక ఫోన్ మాత్రమే — పొరపాటు మార్పులు జరగకుండా రక్షణ';

  @override
  String get loginTitle => 'మీ లెడ్జర్‌లోకి లాగిన్ అవ్వండి';

  @override
  String get loginEmailLabel => 'నమోదిత ఇమెయిల్';

  @override
  String get loginEmailHint => 'మీ ఇమెయిల్ నమోదు చేయండి';

  @override
  String get loginPasswordLabel => 'పాస్‌వర్డ్';

  @override
  String get loginPasswordHint => 'పాస్‌వర్డ్ నమోదు చేయండి';

  @override
  String get loginRememberMe => '7 రోజులు లాగిన్‌లో ఉంచండి';

  @override
  String get loginForgotPassword => 'పాస్‌వర్డ్ మర్చిపోయారా?';

  @override
  String get loginConsentPrefix =>
      'నేను సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరిస్తున్నాను మరియు ఈ సెషన్ నమోదుకు సమ్మతిస్తున్నాను.';

  @override
  String get loginSubmit => 'ట్రాకర్‌లోకి లాగిన్ అవ్వండి';

  @override
  String get loginVerifying => 'వివరాలు పరిశీలిస్తోంది…';

  @override
  String get loginSecurityFooter =>
      'సురక్షిత సెషన్ — ప్రతి వ్యాపారానికి ప్రైవేట్ డేటాబేస్';

  @override
  String get quickCollectTitle => 'వారపు త్వరిత వసూలు';

  @override
  String quickCollectPaidCount(int paid, int total) {
    return '$paid/$total చెల్లించారు';
  }

  @override
  String get quickCollectQuickFill => 'త్వరిత నమోదు';

  @override
  String quickCollectLastWeek(String amount) {
    return 'గత వారం $amount';
  }

  @override
  String quickCollectClear(String amount) {
    return 'పూర్తి బకాయి $amount';
  }

  @override
  String get quickCollectGeneral => 'సాధారణ జాబితా';

  @override
  String get quickCollectAddWeekFirst =>
      'వసూలు ప్రారంభించడానికి ముందుగా ఒక వారాన్ని చేర్చండి.';

  @override
  String get tableCustomerId => 'కస్టమర్ ఐడీ';

  @override
  String get tableCustomerName => 'కస్టమర్ పేరు';

  @override
  String get tableMobileNumber => 'ఫోన్ నంబర్';

  @override
  String get tableVillageName => 'గ్రామం పేరు';

  @override
  String get tableGivenDate => 'ఇచ్చిన తేదీ';

  @override
  String get tableTotalPaid => 'చెల్లించినది';

  @override
  String get tableRemainingDue => 'మిగిలిన బకాయి';

  @override
  String get tableWeek => 'వారం';

  @override
  String get tableTotals => 'మొత్తాలు';

  @override
  String get tableNoCustomersFound => 'మీరు వెతికిన వివరాలు కనుగొనబడలేదు.';

  @override
  String get cashTitle => 'వారపు నగదు లెక్క';

  @override
  String get cashPreviousInHand => 'మునుపటి చేతిలో నగదు';

  @override
  String get cashCollectionsReceived => 'వచ్చిన వసూళ్లు';

  @override
  String get cashExpenses => 'ఖర్చులు మరియు సవరణలు';

  @override
  String get cashAmountGiven => 'ఇచ్చిన లోన్ మొత్తాలు';

  @override
  String get cashSalaries => 'జీతాలు';

  @override
  String get cashNetClosing => 'నికర చేతిలో నగదు';

  @override
  String get archiveEmptyTitle => 'ఇంకా ఆర్కైవ్ చేసిన లోన్లు లేవు';

  @override
  String get archiveEmptyDesc =>
      'లోన్ చక్రం పూర్తయినప్పుడు లేదా కస్టమర్‌ను తొలగించినప్పుడు, ఆ వివరాలు ఇక్కడ భద్రంగా ఉంటాయి.';

  @override
  String get archiveDateArchived => 'ఆర్కైవ్ తేదీ';

  @override
  String get archivePayable => 'చెల్లించవలసినది (₹)';

  @override
  String get archiveTotalRepaid => 'మొత్తం చెల్లించినది (₹)';

  @override
  String get archiveFinalBalance => 'తుది బకాయి (₹)';

  @override
  String get archiveReasonNotes => 'కారణం / వివరాలు';

  @override
  String get historyTitle => 'మార్పుల చరిత్ర';

  @override
  String get historySubtitle =>
      'చెల్లింపులు, కస్టమర్లు, వారాలు, నగదులో ప్రతి మార్పు (చివరి 300).';

  @override
  String get historySearchPlaceholder =>
      'కస్టమర్, వారం, మొత్తం లేదా వ్యక్తి పేరుతో వెతకండి…';

  @override
  String get historyEmpty => 'ఇంకా మార్పులు నమోదు కాలేదు.';

  @override
  String get historyNoMatch => 'మీ శోధనకు సరిపోయే మార్పులు లేవు.';

  @override
  String get periodsTitle => 'కాలాలు';

  @override
  String get periodsSubtitle =>
      'ముగిసిన కాలాల నివేదికలు, పూర్తి నగదు పుస్తకం మరియు సవరణలు.';

  @override
  String periodsPrevious(int count) {
    return 'మునుపటి కాలాలు ($count)';
  }

  @override
  String get periodsCashBook => 'నగదు పుస్తకం';

  @override
  String periodsCorrections(int count) {
    return 'సవరణలు ($count)';
  }

  @override
  String get periodsCloseCurrent => 'ప్రస్తుత కాలాన్ని ముగించు';

  @override
  String get periodsNoPeriods => 'ఇంకా ఏ కాలం ముగించబడలేదు.';

  @override
  String get periodsViewPdf => 'PDF చూడండి';

  @override
  String get periodsSpreadsheet => 'స్ప్రెడ్‌షీట్';

  @override
  String get periodsDataFile => 'డేటా ఫైల్';

  @override
  String periodsReminderBanner(String startDate, int weekCount) {
    return '$startDate నుండి ఉన్న కాలం పూర్తయింది ($weekCount వారాలు). నివేదిక సేవ్ చేసి కొత్తగా ప్రారంభించండి.';
  }

  @override
  String get periodsReviewAndClose => 'సమీక్షించి మూసివేయండి';

  @override
  String get periodsRemindNextSunday => 'వచ్చే ఆదివారం గుర్తుచేయి';

  @override
  String whatsappPaymentReminder(String name, String amount, String balance) {
    return 'నమస్కారం $name గారు, FinRoute నుండి రిమైండర్: మీ వారం లోన్ వాయిదా మొత్తం $amount చెల్లించవలసి ఉంది. మిగిలిన మొత్తం బకాయి: $balance. ధన్యవాదాలు!';
  }

  @override
  String whatsappPaymentReceipt(
    String name,
    String amount,
    String date,
    String balance,
  ) {
    return 'నమస్కారం $name గారు, ధన్యవాదాలు! మీ లోన్ ఖాతాకు $amount మొత్తం $date న జమ అయింది. మిగిలిన మొత్తం బకాయి: $balance. - FinRoute';
  }

  @override
  String get whatsappLeadInquiry =>
      'నమస్కారం, నేను FinRoute కలెక్టర్ మైక్రోఫైనాన్స్ యాప్ గురించి తెలుసుకోవాలనుకుంటున్నాను.';

  @override
  String get actionSendReceipt => 'రసీదు పంపండి';

  @override
  String get quickCollectUnpaid => 'ఈ వారం చెల్లించనివి';

  @override
  String planExpiringBanner(int days, String date) {
    return 'మీ FinRoute Collect ప్లాన్ $days రోజులలో ($date) ముగుస్తుంది. పునరుద్ధరించడానికి సపోర్ట్‌ను సంప్రదించండి.';
  }

  @override
  String planExpiredBanner(String date) {
    return 'మీ FinRoute Collect ప్లాన్ $date న ముగిసింది. సేవలు కొనసాగించడానికి దయచేసి పునరుద్ధరించండి.';
  }

  @override
  String get planRenewNow => 'ఇప్పుడే పునరుద్ధరించండి';

  @override
  String get planDismissToday => 'ఈరోజు దాచు';

  @override
  String get lenderAccountEmail => 'ఖాతా ఇమెయిల్';

  @override
  String get lenderSubscriptionPlan => 'సబ్‌స్క్రిప్షన్ ప్లాన్';

  @override
  String lenderPlanEnds(String date) {
    return 'ముగింపు తేదీ: $date';
  }

  @override
  String get archiveSearchPlaceholder => 'పేరు, ఐడీ, గ్రామంతో వెతకండి…';

  @override
  String get archiveFilterAll => 'అన్నీ';

  @override
  String get archiveFilterRenewed => 'పునరుద్ధరించినవి';

  @override
  String get archivePaymentsSnapshot => 'వారపు చెల్లింపులు';

  @override
  String get periodsFromMonth => 'నెల నుండి';

  @override
  String get periodsToMonth => 'నెల వరకు';

  @override
  String get periodsClearFilter => 'క్లియర్';

  @override
  String get periodsNoRange => 'ఆ తేదీలలో కాలాలు లేవు.';

  @override
  String get correctionTypeLabel => 'సవరణ రకం';

  @override
  String get correctionPayment => 'చెల్లింపు సవరణ';

  @override
  String get correctionExpenses => 'ఖర్చుల సవరణ';

  @override
  String get correctionLoansGiven => 'ఇచ్చిన లోన్ల సవరణ';

  @override
  String get correctionSalaries => 'జీతాల సవరణ';

  @override
  String get correctionChooseCustomer => 'దయచేసి కస్టమర్‌ను ఎంచుకోండి.';

  @override
  String get correctionBookInWeek => 'నమోదు చేసే వారం';

  @override
  String get correctionCorrectsWeek => 'సవరించే ముగిసిన వారం (ఐచ్ఛికం)';

  @override
  String get correctionNoneSelected => 'ప్రత్యేక వారానికి లింక్ కాలేదు';

  @override
  String get correctionAmountRequired => 'సున్నా కాకుండా మొత్తం నమోదు చేయండి';

  @override
  String get correctionReasonRequired => 'కారణం తప్పనిసరి';

  @override
  String get correctionReasonHint => 'ఉదా: వారం 2 చెల్లింపు ₹500 నమోదు కాలేదు';

  @override
  String correctionBookedIn(String week) {
    return '$week లో నమోదైంది';
  }

  @override
  String get closePeriodUnlockHint =>
      'కాలాన్ని మూసివేయడానికి పై నిర్ధారణ బాక్స్‌ను టిక్ చేయండి.';

  @override
  String closePeriodPaidThisPeriod(String amount) {
    return 'ఈ కాలంలో చెల్లించింది: $amount';
  }

  @override
  String closePeriodMoreCustomers(int count) {
    return '+ మరో $count మంది PDF & CSV లో ఉంటారు';
  }

  @override
  String get cashNotesLabel => 'నగదు గమనికలు (ఐచ్ఛికం)';

  @override
  String get cashNotesHint => 'వసూలు ఖర్చులు లేదా వివరాలు';

  @override
  String get cashResetManual => 'ఆటో మునుపటి నగదు వాడు';

  @override
  String get historyActionAdded => 'జోడించబడింది';

  @override
  String get historyActionUpdated => 'సవరించబడింది';

  @override
  String get historyActionDeleted => 'తొలగించబడింది';

  @override
  String historyByUser(String user) {
    return '$user ద్వారా';
  }

  @override
  String get showPasswordLabel => 'పాస్‌వర్డ్ చూపించు';

  @override
  String get hidePasswordLabel => 'పాస్‌వర్డ్ దాచు';

  @override
  String get signOutUnsentTitle => 'పంపని మార్పులు ఈ ఫోన్‌లో ఉన్నాయి';

  @override
  String signOutUnsentMessage(int count) {
    return '$count మార్పులు ఇంకా సర్వర్‌కు చేరలేదు. అవి ఈ ఫోన్‌లో ఉంటాయి, మళ్ళీ ఆన్‌లైన్‌లో లాగిన్ అయినప్పుడు పంపబడతాయి. అయినా లాగౌట్ అవ్వాలా?';
  }

  @override
  String get errorGeneric =>
      'ఏదో పొరపాటు జరిగింది. మీ సేవ్ చేసిన డేటా భద్రంగా ఉంది.';

  @override
  String get errorOffline =>
      'ఇంటర్నెట్ కనెక్షన్ లేదు. ఆఫ్‌లైన్ మోడ్‌లో పనిచేస్తోంది.';

  @override
  String get debugWidgetGallery => 'డిజైన్ సిస్టమ్ గ్యాలరీ';
}
