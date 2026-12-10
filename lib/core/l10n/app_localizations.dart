import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FinRoute Collect'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Microfinance & Weekly Collection Tracker'**
  String get appTagline;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Collections & Ledger'**
  String get appSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTelugu.
  ///
  /// In en, this message translates to:
  /// **'తెలుగు'**
  String get languageTelugu;

  /// No description provided for @navCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get navCollect;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get navLedger;

  /// No description provided for @navCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get navCash;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navTracker.
  ///
  /// In en, this message translates to:
  /// **'Weekly Tracker'**
  String get navTracker;

  /// No description provided for @navArchive.
  ///
  /// In en, this message translates to:
  /// **'Loan Archive'**
  String get navArchive;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get navLogout;

  /// No description provided for @kpiOriginalCapital.
  ///
  /// In en, this message translates to:
  /// **'Original capital'**
  String get kpiOriginalCapital;

  /// No description provided for @kpiCapitalBadge.
  ///
  /// In en, this message translates to:
  /// **'Capital'**
  String get kpiCapitalBadge;

  /// No description provided for @kpiTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get kpiTotalPayable;

  /// No description provided for @kpiCycleBadge.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get kpiCycleBadge;

  /// No description provided for @kpiTotalCollections.
  ///
  /// In en, this message translates to:
  /// **'Total collections'**
  String get kpiTotalCollections;

  /// No description provided for @kpiBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get kpiBalanceDue;

  /// No description provided for @kpiNetCash.
  ///
  /// In en, this message translates to:
  /// **'Net cash in hand'**
  String get kpiNetCash;

  /// No description provided for @kpiActiveLoans.
  ///
  /// In en, this message translates to:
  /// **'Active loans'**
  String get kpiActiveLoans;

  /// No description provided for @kpiPaidOffLoans.
  ///
  /// In en, this message translates to:
  /// **'Paid off loans'**
  String get kpiPaidOffLoans;

  /// No description provided for @toolbarSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search customer (తెలుగు / Eng), phone, ID…'**
  String get toolbarSearchPlaceholder;

  /// No description provided for @toolbarAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get toolbarAllStatuses;

  /// No description provided for @toolbarActiveOnly.
  ///
  /// In en, this message translates to:
  /// **'Active loans only'**
  String get toolbarActiveOnly;

  /// No description provided for @toolbarPaidOffOnly.
  ///
  /// In en, this message translates to:
  /// **'Paid off only'**
  String get toolbarPaidOffOnly;

  /// No description provided for @toolbarFilterVillage.
  ///
  /// In en, this message translates to:
  /// **'Filter by village'**
  String get toolbarFilterVillage;

  /// No description provided for @toolbarAllVillages.
  ///
  /// In en, this message translates to:
  /// **'All villages'**
  String get toolbarAllVillages;

  /// No description provided for @toolbarFullTable.
  ///
  /// In en, this message translates to:
  /// **'Full table'**
  String get toolbarFullTable;

  /// No description provided for @toolbarQuickCollect.
  ///
  /// In en, this message translates to:
  /// **'Quick collect'**
  String get toolbarQuickCollect;

  /// No description provided for @actionAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get actionAddCustomer;

  /// No description provided for @actionAddVillage.
  ///
  /// In en, this message translates to:
  /// **'Add village'**
  String get actionAddVillage;

  /// No description provided for @actionAddWeek.
  ///
  /// In en, this message translates to:
  /// **'Add week'**
  String get actionAddWeek;

  /// No description provided for @actionDeleteWeek.
  ///
  /// In en, this message translates to:
  /// **'Delete week'**
  String get actionDeleteWeek;

  /// No description provided for @actionArchiveRenew.
  ///
  /// In en, this message translates to:
  /// **'Archive & renew'**
  String get actionArchiveRenew;

  /// No description provided for @actionRenewLoan.
  ///
  /// In en, this message translates to:
  /// **'Renew loan'**
  String get actionRenewLoan;

  /// No description provided for @actionExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get actionExportPdf;

  /// No description provided for @actionExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get actionExportCsv;

  /// No description provided for @actionMyData.
  ///
  /// In en, this message translates to:
  /// **'My data (JSON backup)'**
  String get actionMyData;

  /// No description provided for @actionLenderDetails.
  ///
  /// In en, this message translates to:
  /// **'Lender details'**
  String get actionLenderDetails;

  /// No description provided for @actionHistory.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get actionHistory;

  /// No description provided for @actionPeriods.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get actionPeriods;

  /// No description provided for @actionPassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get actionPassword;

  /// No description provided for @actionGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get actionGuide;

  /// No description provided for @actionSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get actionSyncNow;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSaveAndNext.
  ///
  /// In en, this message translates to:
  /// **'Save & next'**
  String get actionSaveAndNext;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get actionRefresh;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get actionWhatsApp;

  /// No description provided for @actionMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get actionMove;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get statusPaidOff;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @statusDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get statusDeleted;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @syncAllSaved.
  ///
  /// In en, this message translates to:
  /// **'All changes saved ✓'**
  String get syncAllSaved;

  /// No description provided for @syncSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving {count}…'**
  String syncSaving(int count);

  /// No description provided for @syncWaitingShort.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String syncWaitingShort(int count);

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) waiting for internet. They are kept on this device and will be sent automatically.'**
  String syncWaiting(int count);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) could not be saved and need your attention.'**
  String syncFailed(int count);

  /// No description provided for @syncAuthBlocked.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) cannot be sent: please sign out and sign in again. They are kept on this device.'**
  String syncAuthBlocked(int count);

  /// No description provided for @syncNextTry.
  ///
  /// In en, this message translates to:
  /// **'Next try in {seconds}s'**
  String syncNextTry(int seconds);

  /// No description provided for @syncDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get syncDetails;

  /// No description provided for @syncHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get syncHide;

  /// No description provided for @syncTryNow.
  ///
  /// In en, this message translates to:
  /// **'Try now'**
  String get syncTryNow;

  /// No description provided for @syncLocalDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Showing data saved on this device'**
  String get syncLocalDataNotice;

  /// No description provided for @welcomeBadge.
  ///
  /// In en, this message translates to:
  /// **'Private database per business'**
  String get welcomeBadge;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly collection ledger for microfinance routes'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record village-by-village payments, check balances at a glance, settle weekly cash, and keep working even without signal.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Partner sign in'**
  String get welcomeSignIn;

  /// No description provided for @welcomeContactWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Contact on WhatsApp'**
  String get welcomeContactWhatsApp;

  /// No description provided for @welcomePointOffline.
  ///
  /// In en, this message translates to:
  /// **'Works without signal — saves to phone first and syncs in order'**
  String get welcomePointOffline;

  /// No description provided for @welcomePointBilingual.
  ///
  /// In en, this message translates to:
  /// **'English & Telugu — Telugu names and Excel-safe exports'**
  String get welcomePointBilingual;

  /// No description provided for @welcomePointPeriods.
  ///
  /// In en, this message translates to:
  /// **'4-month periods — locked reports (PDF, CSV, JSON) kept for good'**
  String get welcomePointPeriods;

  /// No description provided for @welcomePointSingleDevice.
  ///
  /// In en, this message translates to:
  /// **'One phone per account — prevents conflicting edits'**
  String get welcomePointSingleDevice;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your ledger'**
  String get loginTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Authorized email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Access password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get loginPasswordHint;

  /// No description provided for @loginRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Keep me signed in for 7 days'**
  String get loginRememberMe;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginConsentPrefix.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service and Privacy Policy and consent to record this session and process collection ledger data.'**
  String get loginConsentPrefix;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in to tracker'**
  String get loginSubmit;

  /// No description provided for @loginVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying credentials…'**
  String get loginVerifying;

  /// No description provided for @loginSecurityFooter.
  ///
  /// In en, this message translates to:
  /// **'Encrypted session — private database per business'**
  String get loginSecurityFooter;

  /// No description provided for @quickCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly quick collect'**
  String get quickCollectTitle;

  /// No description provided for @quickCollectPaidCount.
  ///
  /// In en, this message translates to:
  /// **'{paid}/{total} paid'**
  String quickCollectPaidCount(int paid, int total);

  /// No description provided for @quickCollectQuickFill.
  ///
  /// In en, this message translates to:
  /// **'Quick fill'**
  String get quickCollectQuickFill;

  /// No description provided for @quickCollectLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last wk {amount}'**
  String quickCollectLastWeek(String amount);

  /// No description provided for @quickCollectClear.
  ///
  /// In en, this message translates to:
  /// **'Clear {amount}'**
  String quickCollectClear(String amount);

  /// No description provided for @quickCollectGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get quickCollectGeneral;

  /// No description provided for @quickCollectAddWeekFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a week column first to start collecting.'**
  String get quickCollectAddWeekFirst;

  /// No description provided for @tableCustomerId.
  ///
  /// In en, this message translates to:
  /// **'Customer ID'**
  String get tableCustomerId;

  /// No description provided for @tableCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get tableCustomerName;

  /// No description provided for @tableMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get tableMobileNumber;

  /// No description provided for @tableVillageName.
  ///
  /// In en, this message translates to:
  /// **'Village name'**
  String get tableVillageName;

  /// No description provided for @tableGivenDate.
  ///
  /// In en, this message translates to:
  /// **'Given date'**
  String get tableGivenDate;

  /// No description provided for @tableTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get tableTotalPaid;

  /// No description provided for @tableRemainingDue.
  ///
  /// In en, this message translates to:
  /// **'Remaining due'**
  String get tableRemainingDue;

  /// No description provided for @tableWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get tableWeek;

  /// No description provided for @tableTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get tableTotals;

  /// No description provided for @tableNoCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers match your search.'**
  String get tableNoCustomersFound;

  /// No description provided for @cashTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly cash settlement'**
  String get cashTitle;

  /// No description provided for @cashPreviousInHand.
  ///
  /// In en, this message translates to:
  /// **'Previous cash in hand'**
  String get cashPreviousInHand;

  /// No description provided for @cashCollectionsReceived.
  ///
  /// In en, this message translates to:
  /// **'Collections received'**
  String get cashCollectionsReceived;

  /// No description provided for @cashExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses & adjustments'**
  String get cashExpenses;

  /// No description provided for @cashAmountGiven.
  ///
  /// In en, this message translates to:
  /// **'Loan amounts given'**
  String get cashAmountGiven;

  /// No description provided for @cashSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries'**
  String get cashSalaries;

  /// No description provided for @cashNetClosing.
  ///
  /// In en, this message translates to:
  /// **'Net cash in hand'**
  String get cashNetClosing;

  /// No description provided for @archiveEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No loans archived yet'**
  String get archiveEmptyTitle;

  /// No description provided for @archiveEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed loan cycles and deleted customer records are preserved here.'**
  String get archiveEmptyDesc;

  /// No description provided for @archiveDateArchived.
  ///
  /// In en, this message translates to:
  /// **'Date archived'**
  String get archiveDateArchived;

  /// No description provided for @archivePayable.
  ///
  /// In en, this message translates to:
  /// **'Payable (₹)'**
  String get archivePayable;

  /// No description provided for @archiveTotalRepaid.
  ///
  /// In en, this message translates to:
  /// **'Total repaid (₹)'**
  String get archiveTotalRepaid;

  /// No description provided for @archiveFinalBalance.
  ///
  /// In en, this message translates to:
  /// **'Final balance (₹)'**
  String get archiveFinalBalance;

  /// No description provided for @archiveReasonNotes.
  ///
  /// In en, this message translates to:
  /// **'Reason / notes'**
  String get archiveReasonNotes;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get historyTitle;

  /// No description provided for @historySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every change to payments, customers, weeks, and cash (latest 300).'**
  String get historySubtitle;

  /// No description provided for @historySearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search by customer, week, amount, or person…'**
  String get historySearchPlaceholder;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded yet.'**
  String get historyEmpty;

  /// No description provided for @historyNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No changes match your search.'**
  String get historyNoMatch;

  /// No description provided for @periodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get periodsTitle;

  /// No description provided for @periodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved reports of closed periods, the cash book, and corrections.'**
  String get periodsSubtitle;

  /// No description provided for @periodsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous periods ({count})'**
  String periodsPrevious(int count);

  /// No description provided for @periodsCashBook.
  ///
  /// In en, this message translates to:
  /// **'Cash book'**
  String get periodsCashBook;

  /// No description provided for @periodsCorrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections ({count})'**
  String periodsCorrections(int count);

  /// No description provided for @periodsCloseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Close current period'**
  String get periodsCloseCurrent;

  /// No description provided for @periodsNoPeriods.
  ///
  /// In en, this message translates to:
  /// **'No period has been closed yet.'**
  String get periodsNoPeriods;

  /// No description provided for @periodsViewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get periodsViewPdf;

  /// No description provided for @periodsSpreadsheet.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet'**
  String get periodsSpreadsheet;

  /// No description provided for @periodsDataFile.
  ///
  /// In en, this message translates to:
  /// **'Data file'**
  String get periodsDataFile;

  /// No description provided for @periodsReminderBanner.
  ///
  /// In en, this message translates to:
  /// **'The period from {startDate} is complete ({weekCount} weeks). Close it to save reports and start fresh.'**
  String periodsReminderBanner(String startDate, int weekCount);

  /// No description provided for @periodsReviewAndClose.
  ///
  /// In en, this message translates to:
  /// **'Review & close'**
  String get periodsReviewAndClose;

  /// No description provided for @periodsRemindNextSunday.
  ///
  /// In en, this message translates to:
  /// **'Remind next Sunday'**
  String get periodsRemindNextSunday;

  /// No description provided for @whatsappPaymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name} garu, reminder from FinRoute: Your weekly installment of {amount} is due. Remaining loan balance: {balance}. Thank you!'**
  String whatsappPaymentReminder(String name, String amount, String balance);

  /// No description provided for @whatsappPaymentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Namaste {name} garu, thank you! Received payment of {amount} towards your loan on {date}. Remaining loan balance: {balance}. - FinRoute'**
  String whatsappPaymentReceipt(
    String name,
    String amount,
    String date,
    String balance,
  );

  /// No description provided for @whatsappLeadInquiry.
  ///
  /// In en, this message translates to:
  /// **'Hello! I am interested in FinRoute Collect for our collection routes.'**
  String get whatsappLeadInquiry;

  /// No description provided for @actionSendReceipt.
  ///
  /// In en, this message translates to:
  /// **'Send receipt'**
  String get actionSendReceipt;

  /// No description provided for @quickCollectUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid this week'**
  String get quickCollectUnpaid;

  /// No description provided for @planExpiringBanner.
  ///
  /// In en, this message translates to:
  /// **'Your FinRoute Collect plan ends in {days} day(s) ({date}). Contact support to renew.'**
  String planExpiringBanner(int days, String date);

  /// No description provided for @planExpiredBanner.
  ///
  /// In en, this message translates to:
  /// **'Your FinRoute Collect plan ended on {date}. Please renew to continue uninterrupted service.'**
  String planExpiredBanner(String date);

  /// No description provided for @planRenewNow.
  ///
  /// In en, this message translates to:
  /// **'Renew now'**
  String get planRenewNow;

  /// No description provided for @planDismissToday.
  ///
  /// In en, this message translates to:
  /// **'Dismiss today'**
  String get planDismissToday;

  /// No description provided for @lenderAccountEmail.
  ///
  /// In en, this message translates to:
  /// **'Account email'**
  String get lenderAccountEmail;

  /// No description provided for @lenderSubscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription plan'**
  String get lenderSubscriptionPlan;

  /// No description provided for @lenderPlanEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String lenderPlanEnds(String date);

  /// No description provided for @archiveSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search archive by name, ID, village…'**
  String get archiveSearchPlaceholder;

  /// No description provided for @archiveFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get archiveFilterAll;

  /// No description provided for @archiveFilterRenewed.
  ///
  /// In en, this message translates to:
  /// **'Renewed'**
  String get archiveFilterRenewed;

  /// No description provided for @archivePaymentsSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Weekly payments'**
  String get archivePaymentsSnapshot;

  /// No description provided for @periodsFromMonth.
  ///
  /// In en, this message translates to:
  /// **'From month'**
  String get periodsFromMonth;

  /// No description provided for @periodsToMonth.
  ///
  /// In en, this message translates to:
  /// **'To month'**
  String get periodsToMonth;

  /// No description provided for @periodsClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get periodsClearFilter;

  /// No description provided for @periodsNoRange.
  ///
  /// In en, this message translates to:
  /// **'No period in that range.'**
  String get periodsNoRange;

  /// No description provided for @correctionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Correction type'**
  String get correctionTypeLabel;

  /// No description provided for @correctionPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment correction'**
  String get correctionPayment;

  /// No description provided for @correctionExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses correction'**
  String get correctionExpenses;

  /// No description provided for @correctionLoansGiven.
  ///
  /// In en, this message translates to:
  /// **'Loans given correction'**
  String get correctionLoansGiven;

  /// No description provided for @correctionSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries correction'**
  String get correctionSalaries;

  /// No description provided for @correctionChooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please choose a customer.'**
  String get correctionChooseCustomer;

  /// No description provided for @correctionBookInWeek.
  ///
  /// In en, this message translates to:
  /// **'Book in open week'**
  String get correctionBookInWeek;

  /// No description provided for @correctionCorrectsWeek.
  ///
  /// In en, this message translates to:
  /// **'Corrects closed week (optional)'**
  String get correctionCorrectsWeek;

  /// No description provided for @correctionNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'Not linked to a specific week'**
  String get correctionNoneSelected;

  /// No description provided for @correctionAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-zero amount'**
  String get correctionAmountRequired;

  /// No description provided for @correctionReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason is required'**
  String get correctionReasonRequired;

  /// No description provided for @correctionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Week 2 payment of ₹500 was missed'**
  String get correctionReasonHint;

  /// No description provided for @correctionBookedIn.
  ///
  /// In en, this message translates to:
  /// **'Booked in {week}'**
  String correctionBookedIn(String week);

  /// No description provided for @closePeriodUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm the checkbox above to unlock period closing.'**
  String get closePeriodUnlockHint;

  /// No description provided for @closePeriodPaidThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Paid this period: {amount}'**
  String closePeriodPaidThisPeriod(String amount);

  /// No description provided for @closePeriodMoreCustomers.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more customers included in PDF & CSV'**
  String closePeriodMoreCustomers(int count);

  /// No description provided for @cashNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash notes (optional)'**
  String get cashNotesLabel;

  /// No description provided for @cashNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Field expenses or settlement remarks'**
  String get cashNotesHint;

  /// No description provided for @cashResetManual.
  ///
  /// In en, this message translates to:
  /// **'Use auto carry-forward'**
  String get cashResetManual;

  /// No description provided for @historyActionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get historyActionAdded;

  /// No description provided for @historyActionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get historyActionUpdated;

  /// No description provided for @historyActionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get historyActionDeleted;

  /// No description provided for @historyByUser.
  ///
  /// In en, this message translates to:
  /// **'by {user}'**
  String historyByUser(String user);

  /// No description provided for @showPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordLabel;

  /// No description provided for @hidePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordLabel;

  /// No description provided for @signOutUnsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsent changes on this device'**
  String get signOutUnsentTitle;

  /// No description provided for @signOutUnsentMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) have not reached the server yet. They stay on this device and will be sent next time you sign in online. Sign out anyway?'**
  String signOutUnsentMessage(int count);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Your saved data is safe.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Working in offline mode.'**
  String get errorOffline;

  /// No description provided for @debugWidgetGallery.
  ///
  /// In en, this message translates to:
  /// **'Design system gallery'**
  String get debugWidgetGallery;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
