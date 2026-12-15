import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[Locale('ur')];

  /// No description provided for @navHome.
  ///
  /// In ur, this message translates to:
  /// **'ہوم'**
  String get navHome;

  /// No description provided for @navDumper.
  ///
  /// In ur, this message translates to:
  /// **'ڈمپر'**
  String get navDumper;

  /// No description provided for @navGeneral.
  ///
  /// In ur, this message translates to:
  /// **'جنرل'**
  String get navGeneral;

  /// No description provided for @navCustomers.
  ///
  /// In ur, this message translates to:
  /// **'کسٹمرز'**
  String get navCustomers;

  /// No description provided for @navMore.
  ///
  /// In ur, this message translates to:
  /// **'مزید'**
  String get navMore;

  /// No description provided for @moreTitle.
  ///
  /// In ur, this message translates to:
  /// **'مزید اور رپورٹس'**
  String get moreTitle;

  /// No description provided for @logoutTitle.
  ///
  /// In ur, this message translates to:
  /// **'لاگ آؤٹ؟'**
  String get logoutTitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In ur, this message translates to:
  /// **'کیا آپ لاگ آؤٹ کرنا چاہتے ہیں؟'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In ur, this message translates to:
  /// **'منسوخ'**
  String get cancel;

  /// No description provided for @logout.
  ///
  /// In ur, this message translates to:
  /// **'لاگ آؤٹ'**
  String get logout;

  /// No description provided for @menuCashHandover.
  ///
  /// In ur, this message translates to:
  /// **'کیش ہینڈ اوور'**
  String get menuCashHandover;

  /// No description provided for @menuCashHistory.
  ///
  /// In ur, this message translates to:
  /// **'کیش ہینڈ اوور کی تاریخ'**
  String get menuCashHistory;

  /// No description provided for @menuOperations.
  ///
  /// In ur, this message translates to:
  /// **'خریداری، ڈیزل اور اخراجات'**
  String get menuOperations;

  /// No description provided for @menuOperationsHistory.
  ///
  /// In ur, this message translates to:
  /// **'کاروباری اندراجات کی تاریخ'**
  String get menuOperationsHistory;

  /// No description provided for @menuServices.
  ///
  /// In ur, this message translates to:
  /// **'خدمات'**
  String get menuServices;

  /// No description provided for @menuProjects.
  ///
  /// In ur, this message translates to:
  /// **'پروجیکٹس اور ڈیلز'**
  String get menuProjects;

  /// No description provided for @menuReports.
  ///
  /// In ur, this message translates to:
  /// **'تفصیلی رپورٹس'**
  String get menuReports;

  /// No description provided for @menuYardSettings.
  ///
  /// In ur, this message translates to:
  /// **'گاڑیاں اور اینٹ بھٹہ مارکے'**
  String get menuYardSettings;

  /// No description provided for @menuBackup.
  ///
  /// In ur, this message translates to:
  /// **'CSV بیک اپ'**
  String get menuBackup;

  /// No description provided for @loginTitle.
  ///
  /// In ur, this message translates to:
  /// **'لاگ ان کریں'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ur, this message translates to:
  /// **'صرف مجاز کاروباری اراکین کے لیے'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In ur, this message translates to:
  /// **'ای میل ایڈریس'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In ur, this message translates to:
  /// **'پاس ورڈ'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In ur, this message translates to:
  /// **'اپنا پاس ورڈ درج کریں'**
  String get loginPasswordHint;

  /// No description provided for @loginForgotPassword.
  ///
  /// In ur, this message translates to:
  /// **'پاس ورڈ بھول گئے؟'**
  String get loginForgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In ur, this message translates to:
  /// **'لاگ ان'**
  String get loginButton;

  /// No description provided for @loginDivider.
  ///
  /// In ur, this message translates to:
  /// **'یا'**
  String get loginDivider;

  /// No description provided for @loginGoogle.
  ///
  /// In ur, this message translates to:
  /// **'گوگل کے ساتھ جاری رکھیں'**
  String get loginGoogle;

  /// No description provided for @loginAccessNote.
  ///
  /// In ur, this message translates to:
  /// **'عوامی سائن اپ بند ہے۔ اپنا اکاؤنٹ شامل کروانے کے لیے مالک سے رابطہ کریں۔'**
  String get loginAccessNote;

  /// No description provided for @loginMissingCredentials.
  ///
  /// In ur, this message translates to:
  /// **'ای میل اور پاس ورڈ درج کریں۔'**
  String get loginMissingCredentials;

  /// No description provided for @loginFailed.
  ///
  /// In ur, this message translates to:
  /// **'لاگ ان نہیں ہوا۔ اپنی تفصیلات چیک کر کے دوبارہ کوشش کریں۔'**
  String get loginFailed;

  /// No description provided for @loginResetNeedsEmail.
  ///
  /// In ur, this message translates to:
  /// **'پہلے اپنا ای میل ایڈریس درج کریں۔'**
  String get loginResetNeedsEmail;

  /// No description provided for @loginResetSent.
  ///
  /// In ur, this message translates to:
  /// **'پاس ورڈ ری سیٹ ای میل بھیج دی گئی ہے۔'**
  String get loginResetSent;

  /// No description provided for @loginResetFailed.
  ///
  /// In ur, this message translates to:
  /// **'پاس ورڈ ری سیٹ ای میل نہیں بھیجی جا سکی۔'**
  String get loginResetFailed;

  /// No description provided for @homeCashTitle.
  ///
  /// In ur, this message translates to:
  /// **'آج کی وصول شدہ نقدی'**
  String get homeCashTitle;

  /// No description provided for @homeOutstanding.
  ///
  /// In ur, this message translates to:
  /// **'کسٹمر کی بقایا رقم'**
  String get homeOutstanding;

  /// No description provided for @homeCashCustody.
  ///
  /// In ur, this message translates to:
  /// **'نقدی کی تحویل'**
  String get homeCashCustody;

  /// No description provided for @homeQuickActions.
  ///
  /// In ur, this message translates to:
  /// **'فوری کام'**
  String get homeQuickActions;

  /// No description provided for @homeTodayEntries.
  ///
  /// In ur, this message translates to:
  /// **'آج کے اندراجات'**
  String get homeTodayEntries;

  /// No description provided for @homeNoCashAccounts.
  ///
  /// In ur, this message translates to:
  /// **'کوئی نقدی کھاتہ ترتیب نہیں دیا گیا۔'**
  String get homeNoCashAccounts;

  /// No description provided for @homeEntriesLoadFailed.
  ///
  /// In ur, this message translates to:
  /// **'آج کے اندراجات نہیں مل سکے۔'**
  String get homeEntriesLoadFailed;

  /// No description provided for @homeNoEntries.
  ///
  /// In ur, this message translates to:
  /// **'آج کوئی اندراج نہیں۔'**
  String get homeNoEntries;

  /// No description provided for @homeDashboardFailed.
  ///
  /// In ur, this message translates to:
  /// **'ڈیش بورڈ نہیں کھل سکا۔'**
  String get homeDashboardFailed;

  /// No description provided for @retry.
  ///
  /// In ur, this message translates to:
  /// **'دوبارہ کوشش کریں'**
  String get retry;

  /// No description provided for @homePaymentsCount.
  ///
  /// In ur, this message translates to:
  /// **'{count} ادائیگیاں'**
  String homePaymentsCount(int count);

  /// No description provided for @homeDeliveriesCount.
  ///
  /// In ur, this message translates to:
  /// **'آج {count} چکر'**
  String homeDeliveriesCount(int count);

  /// No description provided for @homePaymentReceived.
  ///
  /// In ur, this message translates to:
  /// **'رقم وصول ہوئی'**
  String get homePaymentReceived;

  /// No description provided for @homeDeliveryFallback.
  ///
  /// In ur, this message translates to:
  /// **'ڈیلیوری'**
  String get homeDeliveryFallback;

  /// No description provided for @homeOwnerCash.
  ///
  /// In ur, this message translates to:
  /// **'مالک کیش'**
  String get homeOwnerCash;

  /// No description provided for @homeDriverCash.
  ///
  /// In ur, this message translates to:
  /// **'سید احمد کے پاس نقدی'**
  String get homeDriverCash;

  /// No description provided for @bookDumperTitle.
  ///
  /// In ur, this message translates to:
  /// **'ڈمپر بک'**
  String get bookDumperTitle;

  /// No description provided for @bookGeneralTitle.
  ///
  /// In ur, this message translates to:
  /// **'جنرل بک'**
  String get bookGeneralTitle;

  /// No description provided for @bookRefresh.
  ///
  /// In ur, this message translates to:
  /// **'تازہ کریں'**
  String get bookRefresh;

  /// No description provided for @bookLoadFailed.
  ///
  /// In ur, this message translates to:
  /// **'بک کا ڈیٹا نہیں کھل سکا۔'**
  String get bookLoadFailed;

  /// No description provided for @bookRecords.
  ///
  /// In ur, this message translates to:
  /// **'اندراجات'**
  String get bookRecords;

  /// No description provided for @bookCurrentCashHeld.
  ///
  /// In ur, this message translates to:
  /// **'موجودہ نقدی · {account}'**
  String bookCurrentCashHeld(String account);

  /// No description provided for @bookBalanceNotProfit.
  ///
  /// In ur, this message translates to:
  /// **'یہ بیلنس ڈیٹا بیس سے ہے، منافع نہیں۔'**
  String get bookBalanceNotProfit;

  /// No description provided for @bookNewDelivery.
  ///
  /// In ur, this message translates to:
  /// **'نئی ڈیلیوری'**
  String get bookNewDelivery;

  /// No description provided for @bookExpenses.
  ///
  /// In ur, this message translates to:
  /// **'اخراجات'**
  String get bookExpenses;

  /// No description provided for @bookServices.
  ///
  /// In ur, this message translates to:
  /// **'خدمات'**
  String get bookServices;

  /// No description provided for @bookToday.
  ///
  /// In ur, this message translates to:
  /// **'آج'**
  String get bookToday;

  /// No description provided for @bookThisMonth.
  ///
  /// In ur, this message translates to:
  /// **'یہ مہینہ'**
  String get bookThisMonth;

  /// No description provided for @bookAll.
  ///
  /// In ur, this message translates to:
  /// **'تمام'**
  String get bookAll;

  /// No description provided for @bookCustomRange.
  ///
  /// In ur, this message translates to:
  /// **'مخصوص مدت'**
  String get bookCustomRange;

  /// No description provided for @bookNoRecords.
  ///
  /// In ur, this message translates to:
  /// **'اس مدت کے لیے کوئی اندراج نہیں۔'**
  String get bookNoRecords;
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
      <String>['ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
