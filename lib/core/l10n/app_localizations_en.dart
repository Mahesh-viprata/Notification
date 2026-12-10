// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FinRoute Collect';

  @override
  String get appTagline => 'Microfinance & Weekly Collection Tracker';

  @override
  String get appSubtitle => 'Weekly Collections & Ledger';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTelugu => 'తెలుగు';

  @override
  String get navCollect => 'Collect';

  @override
  String get navLedger => 'Ledger';

  @override
  String get navCash => 'Cash';

  @override
  String get navMore => 'More';

  @override
  String get navTracker => 'Weekly Tracker';

  @override
  String get navArchive => 'Loan Archive';

  @override
  String get navSettings => 'Settings';

  @override
  String get navLogout => 'Sign out';

  @override
  String get kpiOriginalCapital => 'Original capital';

  @override
  String get kpiCapitalBadge => 'Capital';

  @override
  String get kpiTotalPayable => 'Total payable';

  @override
  String get kpiCycleBadge => 'Cycle';

  @override
  String get kpiTotalCollections => 'Total collections';

  @override
  String get kpiBalanceDue => 'Balance due';

  @override
  String get kpiNetCash => 'Net cash in hand';

  @override
  String get kpiActiveLoans => 'Active loans';

  @override
  String get kpiPaidOffLoans => 'Paid off loans';

  @override
  String get toolbarSearchPlaceholder =>
      'Search customer (తెలుగు / Eng), phone, ID…';

  @override
  String get toolbarAllStatuses => 'All statuses';

  @override
  String get toolbarActiveOnly => 'Active loans only';

  @override
  String get toolbarPaidOffOnly => 'Paid off only';

  @override
  String get toolbarFilterVillage => 'Filter by village';

  @override
  String get toolbarAllVillages => 'All villages';

  @override
  String get toolbarFullTable => 'Full table';

  @override
  String get toolbarQuickCollect => 'Quick collect';

  @override
  String get actionAddCustomer => 'Add customer';

  @override
  String get actionAddVillage => 'Add village';

  @override
  String get actionAddWeek => 'Add week';

  @override
  String get actionDeleteWeek => 'Delete week';

  @override
  String get actionArchiveRenew => 'Archive & renew';

  @override
  String get actionRenewLoan => 'Renew loan';

  @override
  String get actionExportPdf => 'Download PDF';

  @override
  String get actionExportCsv => 'Export CSV';

  @override
  String get actionMyData => 'My data (JSON backup)';

  @override
  String get actionLenderDetails => 'Lender details';

  @override
  String get actionHistory => 'Change history';

  @override
  String get actionPeriods => 'Periods';

  @override
  String get actionPassword => 'Change password';

  @override
  String get actionGuide => 'Guide';

  @override
  String get actionSyncNow => 'Sync now';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSaveAndNext => 'Save & next';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get actionClose => 'Close';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCall => 'Call';

  @override
  String get actionWhatsApp => 'WhatsApp';

  @override
  String get actionMove => 'Move';

  @override
  String get actionRestore => 'Restore';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaidOff => 'Paid off';

  @override
  String get statusArchived => 'Archived';

  @override
  String get statusDeleted => 'Deleted';

  @override
  String get statusPending => 'Pending';

  @override
  String get syncAllSaved => 'All changes saved ✓';

  @override
  String syncSaving(int count) {
    return 'Saving $count…';
  }

  @override
  String syncWaitingShort(int count) {
    return '$count waiting';
  }

  @override
  String syncWaiting(int count) {
    return '$count change(s) waiting for internet. They are kept on this device and will be sent automatically.';
  }

  @override
  String syncFailed(int count) {
    return '$count change(s) could not be saved and need your attention.';
  }

  @override
  String syncAuthBlocked(int count) {
    return '$count change(s) cannot be sent: please sign out and sign in again. They are kept on this device.';
  }

  @override
  String syncNextTry(int seconds) {
    return 'Next try in ${seconds}s';
  }

  @override
  String get syncDetails => 'Details';

  @override
  String get syncHide => 'Hide';

  @override
  String get syncTryNow => 'Try now';

  @override
  String get syncLocalDataNotice => 'Showing data saved on this device';

  @override
  String get welcomeBadge => 'Private database per business';

  @override
  String get welcomeTitle => 'Weekly collection ledger for microfinance routes';

  @override
  String get welcomeSubtitle =>
      'Record village-by-village payments, check balances at a glance, settle weekly cash, and keep working even without signal.';

  @override
  String get welcomeSignIn => 'Partner sign in';

  @override
  String get welcomeContactWhatsApp => 'Contact on WhatsApp';

  @override
  String get welcomePointOffline =>
      'Works without signal — saves to phone first and syncs in order';

  @override
  String get welcomePointBilingual =>
      'English & Telugu — Telugu names and Excel-safe exports';

  @override
  String get welcomePointPeriods =>
      '4-month periods — locked reports (PDF, CSV, JSON) kept for good';

  @override
  String get welcomePointSingleDevice =>
      'One phone per account — prevents conflicting edits';

  @override
  String get loginTitle => 'Sign in to your ledger';

  @override
  String get loginEmailLabel => 'Authorized email';

  @override
  String get loginEmailHint => 'Enter your registered email';

  @override
  String get loginPasswordLabel => 'Access password';

  @override
  String get loginPasswordHint => 'Enter password';

  @override
  String get loginRememberMe => 'Keep me signed in for 7 days';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginConsentPrefix =>
      'I accept the Terms of Service and Privacy Policy and consent to record this session and process collection ledger data.';

  @override
  String get loginSubmit => 'Sign in to tracker';

  @override
  String get loginVerifying => 'Verifying credentials…';

  @override
  String get loginSecurityFooter =>
      'Encrypted session — private database per business';

  @override
  String get quickCollectTitle => 'Weekly quick collect';

  @override
  String quickCollectPaidCount(int paid, int total) {
    return '$paid/$total paid';
  }

  @override
  String get quickCollectQuickFill => 'Quick fill';

  @override
  String quickCollectLastWeek(String amount) {
    return 'Last wk $amount';
  }

  @override
  String quickCollectClear(String amount) {
    return 'Clear $amount';
  }

  @override
  String get quickCollectGeneral => 'General';

  @override
  String get quickCollectAddWeekFirst =>
      'Add a week column first to start collecting.';

  @override
  String get tableCustomerId => 'Customer ID';

  @override
  String get tableCustomerName => 'Customer name';

  @override
  String get tableMobileNumber => 'Mobile number';

  @override
  String get tableVillageName => 'Village name';

  @override
  String get tableGivenDate => 'Given date';

  @override
  String get tableTotalPaid => 'Total paid';

  @override
  String get tableRemainingDue => 'Remaining due';

  @override
  String get tableWeek => 'Week';

  @override
  String get tableTotals => 'Totals';

  @override
  String get tableNoCustomersFound => 'No customers match your search.';

  @override
  String get cashTitle => 'Weekly cash settlement';

  @override
  String get cashPreviousInHand => 'Previous cash in hand';

  @override
  String get cashCollectionsReceived => 'Collections received';

  @override
  String get cashExpenses => 'Expenses & adjustments';

  @override
  String get cashAmountGiven => 'Loan amounts given';

  @override
  String get cashSalaries => 'Salaries';

  @override
  String get cashNetClosing => 'Net cash in hand';

  @override
  String get archiveEmptyTitle => 'No loans archived yet';

  @override
  String get archiveEmptyDesc =>
      'Completed loan cycles and deleted customer records are preserved here.';

  @override
  String get archiveDateArchived => 'Date archived';

  @override
  String get archivePayable => 'Payable (₹)';

  @override
  String get archiveTotalRepaid => 'Total repaid (₹)';

  @override
  String get archiveFinalBalance => 'Final balance (₹)';

  @override
  String get archiveReasonNotes => 'Reason / notes';

  @override
  String get historyTitle => 'Change history';

  @override
  String get historySubtitle =>
      'Every change to payments, customers, weeks, and cash (latest 300).';

  @override
  String get historySearchPlaceholder =>
      'Search by customer, week, amount, or person…';

  @override
  String get historyEmpty => 'No changes recorded yet.';

  @override
  String get historyNoMatch => 'No changes match your search.';

  @override
  String get periodsTitle => 'Periods';

  @override
  String get periodsSubtitle =>
      'Saved reports of closed periods, the cash book, and corrections.';

  @override
  String periodsPrevious(int count) {
    return 'Previous periods ($count)';
  }

  @override
  String get periodsCashBook => 'Cash book';

  @override
  String periodsCorrections(int count) {
    return 'Corrections ($count)';
  }

  @override
  String get periodsCloseCurrent => 'Close current period';

  @override
  String get periodsNoPeriods => 'No period has been closed yet.';

  @override
  String get periodsViewPdf => 'View PDF';

  @override
  String get periodsSpreadsheet => 'Spreadsheet';

  @override
  String get periodsDataFile => 'Data file';

  @override
  String periodsReminderBanner(String startDate, int weekCount) {
    return 'The period from $startDate is complete ($weekCount weeks). Close it to save reports and start fresh.';
  }

  @override
  String get periodsReviewAndClose => 'Review & close';

  @override
  String get periodsRemindNextSunday => 'Remind next Sunday';

  @override
  String whatsappPaymentReminder(String name, String amount, String balance) {
    return 'Namaste $name garu, reminder from FinRoute: Your weekly installment of $amount is due. Remaining loan balance: $balance. Thank you!';
  }

  @override
  String whatsappPaymentReceipt(
    String name,
    String amount,
    String date,
    String balance,
  ) {
    return 'Namaste $name garu, thank you! Received payment of $amount towards your loan on $date. Remaining loan balance: $balance. - FinRoute';
  }

  @override
  String get whatsappLeadInquiry =>
      'Hello! I am interested in FinRoute Collect for our collection routes.';

  @override
  String get actionSendReceipt => 'Send receipt';

  @override
  String get quickCollectUnpaid => 'Unpaid this week';

  @override
  String planExpiringBanner(int days, String date) {
    return 'Your FinRoute Collect plan ends in $days day(s) ($date). Contact support to renew.';
  }

  @override
  String planExpiredBanner(String date) {
    return 'Your FinRoute Collect plan ended on $date. Please renew to continue uninterrupted service.';
  }

  @override
  String get planRenewNow => 'Renew now';

  @override
  String get planDismissToday => 'Dismiss today';

  @override
  String get lenderAccountEmail => 'Account email';

  @override
  String get lenderSubscriptionPlan => 'Subscription plan';

  @override
  String lenderPlanEnds(String date) {
    return 'Ends $date';
  }

  @override
  String get archiveSearchPlaceholder => 'Search archive by name, ID, village…';

  @override
  String get archiveFilterAll => 'All';

  @override
  String get archiveFilterRenewed => 'Renewed';

  @override
  String get archivePaymentsSnapshot => 'Weekly payments';

  @override
  String get periodsFromMonth => 'From month';

  @override
  String get periodsToMonth => 'To month';

  @override
  String get periodsClearFilter => 'Clear';

  @override
  String get periodsNoRange => 'No period in that range.';

  @override
  String get correctionTypeLabel => 'Correction type';

  @override
  String get correctionPayment => 'Payment correction';

  @override
  String get correctionExpenses => 'Expenses correction';

  @override
  String get correctionLoansGiven => 'Loans given correction';

  @override
  String get correctionSalaries => 'Salaries correction';

  @override
  String get correctionChooseCustomer => 'Please choose a customer.';

  @override
  String get correctionBookInWeek => 'Book in open week';

  @override
  String get correctionCorrectsWeek => 'Corrects closed week (optional)';

  @override
  String get correctionNoneSelected => 'Not linked to a specific week';

  @override
  String get correctionAmountRequired => 'Enter a non-zero amount';

  @override
  String get correctionReasonRequired => 'Reason is required';

  @override
  String get correctionReasonHint => 'e.g. Week 2 payment of ₹500 was missed';

  @override
  String correctionBookedIn(String week) {
    return 'Booked in $week';
  }

  @override
  String get closePeriodUnlockHint =>
      'Confirm the checkbox above to unlock period closing.';

  @override
  String closePeriodPaidThisPeriod(String amount) {
    return 'Paid this period: $amount';
  }

  @override
  String closePeriodMoreCustomers(int count) {
    return '+ $count more customers included in PDF & CSV';
  }

  @override
  String get cashNotesLabel => 'Cash notes (optional)';

  @override
  String get cashNotesHint => 'Field expenses or settlement remarks';

  @override
  String get cashResetManual => 'Use auto carry-forward';

  @override
  String get historyActionAdded => 'Added';

  @override
  String get historyActionUpdated => 'Updated';

  @override
  String get historyActionDeleted => 'Deleted';

  @override
  String historyByUser(String user) {
    return 'by $user';
  }

  @override
  String get showPasswordLabel => 'Show password';

  @override
  String get hidePasswordLabel => 'Hide password';

  @override
  String get signOutUnsentTitle => 'Unsent changes on this device';

  @override
  String signOutUnsentMessage(int count) {
    return '$count change(s) have not reached the server yet. They stay on this device and will be sent next time you sign in online. Sign out anyway?';
  }

  @override
  String get errorGeneric => 'Something went wrong. Your saved data is safe.';

  @override
  String get errorOffline => 'No internet connection. Working in offline mode.';

  @override
  String get debugWidgetGallery => 'Design system gallery';
}
