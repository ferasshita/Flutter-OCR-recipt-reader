// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart AI Expense Tracker';

  @override
  String get home => 'Home';

  @override
  String get transactions => 'Transactions';

  @override
  String get insights => 'Insights';

  @override
  String get budgets => 'Budgets';

  @override
  String get settings => 'Settings';

  @override
  String get thisMonth => 'This month';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get addExpense => 'Add expense';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get typeSentence => 'Type a sentence';

  @override
  String get manualEntry => 'Manual entry';

  @override
  String get noTransactions => 'No expenses yet';

  @override
  String get startTracking => 'Add an expense to start tracking your spending.';

  @override
  String get amount => 'Amount';

  @override
  String get currency => 'Currency';

  @override
  String get category => 'Category';

  @override
  String get merchant => 'Merchant';

  @override
  String get note => 'Note';

  @override
  String get date => 'Date';

  @override
  String get save => 'Save';

  @override
  String get discard => 'Discard';

  @override
  String get cancel => 'Cancel';

  @override
  String get reviewExpense => 'Review expense';

  @override
  String get reviewHint =>
      'Check the details and make any corrections before saving.';

  @override
  String get lowConfidence => 'Please check this detail';

  @override
  String get enterSentence => 'Describe your expense';

  @override
  String get sentenceHint => 'e.g. spent 35 LYD on fuel yesterday';

  @override
  String get parseExpense => 'Continue';

  @override
  String get parsing => 'Understanding your expense…';

  @override
  String get scanHint => 'Choose a receipt image or take a photo.';

  @override
  String get camera => 'Take a photo';

  @override
  String get gallery => 'Choose from gallery';

  @override
  String get processingReceipt => 'Reading receipt…';

  @override
  String get manualAmountRequired => 'Enter a valid amount to continue.';

  @override
  String get aiUnavailable =>
      'AI could not read this. You can finish the expense manually.';

  @override
  String get pendingReceipt => 'Receipt saved as a draft for manual review.';

  @override
  String get food => 'Food';

  @override
  String get transport => 'Transport';

  @override
  String get groceries => 'Groceries';

  @override
  String get bills => 'Bills';

  @override
  String get health => 'Health';

  @override
  String get education => 'Education';

  @override
  String get shopping => 'Shopping';

  @override
  String get entertainment => 'Entertainment';

  @override
  String get other => 'Other';

  @override
  String get search => 'Search expenses';

  @override
  String get allCategories => 'All categories';

  @override
  String get dateFilter => 'Date range';

  @override
  String get clearDateFilter => 'Clear date filter';

  @override
  String get source => 'Source';

  @override
  String get uncertain => 'Uncertain';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get monthlySpending => 'Monthly spending';

  @override
  String get categorySpending => 'Spending by category';

  @override
  String get lastSixMonths => 'Last six months';

  @override
  String get dailySpending => 'Daily spending';

  @override
  String get coach => 'AI money coach';

  @override
  String get coachDisclaimer => 'General guidance, not financial advice.';

  @override
  String get refreshReport => 'Refresh report';

  @override
  String get insightPlaceholder =>
      'Your spending insights will appear when you have a little more history.';

  @override
  String get budgetLimit => 'Monthly limit';

  @override
  String get setBudget => 'Set budget';

  @override
  String get overallBudget => 'Overall monthly budget';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get deleteAllConfirm =>
      'Delete all transactions, budgets, and saved reports?';

  @override
  String get dataDeleted => 'All local data deleted.';

  @override
  String get exportReady => 'CSV export is ready to share.';

  @override
  String get noDataToExport => 'There are no transactions to export.';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get error => 'Something went wrong';

  @override
  String get saved => 'Expense saved';

  @override
  String get noBudgets => 'No budgets set';

  @override
  String budgetProgress(Object spent, Object limit) {
    return '$spent of $limit';
  }

  @override
  String get coachSummary =>
      'Based on your spending totals, keep an eye on recurring categories and choose one realistic limit for next month.';

  @override
  String get coachTipOne =>
      'Review the category with the largest month-over-month increase.';

  @override
  String get coachTipTwo =>
      'Set a weekly spending cap for discretionary purchases.';

  @override
  String get coachTipThree =>
      'Move a small amount into savings when you stay under budget.';

  @override
  String get savingOpportunity => 'Compare recurring bills at renewal time.';
}
