import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart AI Expense Tracker'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @typeSentence.
  ///
  /// In en, this message translates to:
  /// **'Type a sentence'**
  String get typeSentence;

  /// No description provided for @manualEntry.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get manualEntry;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noTransactions;

  /// No description provided for @startTracking.
  ///
  /// In en, this message translates to:
  /// **'Add an expense to start tracking your spending.'**
  String get startTracking;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @merchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get merchant;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reviewExpense.
  ///
  /// In en, this message translates to:
  /// **'Review expense'**
  String get reviewExpense;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Check the details and make any corrections before saving.'**
  String get reviewHint;

  /// No description provided for @lowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Please check this detail'**
  String get lowConfidence;

  /// No description provided for @enterSentence.
  ///
  /// In en, this message translates to:
  /// **'Describe your expense'**
  String get enterSentence;

  /// No description provided for @sentenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. spent 35 LYD on fuel yesterday'**
  String get sentenceHint;

  /// No description provided for @parseExpense.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get parseExpense;

  /// No description provided for @parsing.
  ///
  /// In en, this message translates to:
  /// **'Understanding your expense…'**
  String get parsing;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a receipt image or take a photo.'**
  String get scanHint;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get gallery;

  /// No description provided for @processingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading receipt…'**
  String get processingReceipt;

  /// No description provided for @manualAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount to continue.'**
  String get manualAmountRequired;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI could not read this. You can finish the expense manually.'**
  String get aiUnavailable;

  /// No description provided for @pendingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved as a draft for manual review.'**
  String get pendingReceipt;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @groceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get groceries;

  /// No description provided for @bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search expenses'**
  String get search;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @dateFilter.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateFilter;

  /// No description provided for @clearDateFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear date filter'**
  String get clearDateFilter;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @uncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get uncertain;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @monthlySpending.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get monthlySpending;

  /// No description provided for @categorySpending.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get categorySpending;

  /// No description provided for @lastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last six months'**
  String get lastSixMonths;

  /// No description provided for @dailySpending.
  ///
  /// In en, this message translates to:
  /// **'Daily spending'**
  String get dailySpending;

  /// No description provided for @coach.
  ///
  /// In en, this message translates to:
  /// **'AI money coach'**
  String get coach;

  /// No description provided for @coachDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'General guidance, not financial advice.'**
  String get coachDisclaimer;

  /// No description provided for @refreshReport.
  ///
  /// In en, this message translates to:
  /// **'Refresh report'**
  String get refreshReport;

  /// No description provided for @insightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your spending insights will appear when you have a little more history.'**
  String get insightPlaceholder;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetLimit;

  /// No description provided for @setBudget.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get setBudget;

  /// No description provided for @overallBudget.
  ///
  /// In en, this message translates to:
  /// **'Overall monthly budget'**
  String get overallBudget;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// No description provided for @deleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all transactions, budgets, and saved reports?'**
  String get deleteAllConfirm;

  /// No description provided for @dataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All local data deleted.'**
  String get dataDeleted;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'CSV export is ready to share.'**
  String get exportReady;

  /// No description provided for @noDataToExport.
  ///
  /// In en, this message translates to:
  /// **'There are no transactions to export.'**
  String get noDataToExport;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get saved;

  /// No description provided for @noBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets set'**
  String get noBudgets;

  /// No description provided for @budgetProgress.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetProgress(Object spent, Object limit);

  /// No description provided for @coachSummary.
  ///
  /// In en, this message translates to:
  /// **'Based on your spending totals, keep an eye on recurring categories and choose one realistic limit for next month.'**
  String get coachSummary;

  /// No description provided for @coachTipOne.
  ///
  /// In en, this message translates to:
  /// **'Review the category with the largest month-over-month increase.'**
  String get coachTipOne;

  /// No description provided for @coachTipTwo.
  ///
  /// In en, this message translates to:
  /// **'Set a weekly spending cap for discretionary purchases.'**
  String get coachTipTwo;

  /// No description provided for @coachTipThree.
  ///
  /// In en, this message translates to:
  /// **'Move a small amount into savings when you stay under budget.'**
  String get coachTipThree;

  /// No description provided for @savingOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Compare recurring bills at renewal time.'**
  String get savingOpportunity;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
