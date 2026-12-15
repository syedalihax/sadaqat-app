// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get navHome => 'ہوم';

  @override
  String get navDumper => 'ڈمپر';

  @override
  String get navGeneral => 'جنرل';

  @override
  String get navCustomers => 'کسٹمرز';

  @override
  String get navMore => 'مزید';

  @override
  String get moreTitle => 'مزید اور رپورٹس';

  @override
  String get logoutTitle => 'لاگ آؤٹ؟';

  @override
  String get logoutConfirm => 'کیا آپ لاگ آؤٹ کرنا چاہتے ہیں؟';

  @override
  String get cancel => 'منسوخ';

  @override
  String get logout => 'لاگ آؤٹ';

  @override
  String get menuCashHandover => 'کیش ہینڈ اوور';

  @override
  String get menuCashHistory => 'کیش ہینڈ اوور کی تاریخ';

  @override
  String get menuOperations => 'خریداری، ڈیزل اور اخراجات';

  @override
  String get menuOperationsHistory => 'کاروباری اندراجات کی تاریخ';

  @override
  String get menuServices => 'خدمات';

  @override
  String get menuProjects => 'پروجیکٹس اور ڈیلز';

  @override
  String get menuReports => 'تفصیلی رپورٹس';

  @override
  String get menuYardSettings => 'گاڑیاں اور اینٹ بھٹہ مارکے';

  @override
  String get menuBackup => 'CSV بیک اپ';

  @override
  String get loginTitle => 'لاگ ان کریں';

  @override
  String get loginSubtitle => 'صرف مجاز کاروباری اراکین کے لیے';

  @override
  String get loginEmailLabel => 'ای میل ایڈریس';

  @override
  String get loginPasswordLabel => 'پاس ورڈ';

  @override
  String get loginPasswordHint => 'اپنا پاس ورڈ درج کریں';

  @override
  String get loginForgotPassword => 'پاس ورڈ بھول گئے؟';

  @override
  String get loginButton => 'لاگ ان';

  @override
  String get loginDivider => 'یا';

  @override
  String get loginGoogle => 'گوگل کے ساتھ جاری رکھیں';

  @override
  String get loginAccessNote =>
      'عوامی سائن اپ بند ہے۔ اپنا اکاؤنٹ شامل کروانے کے لیے مالک سے رابطہ کریں۔';

  @override
  String get loginMissingCredentials => 'ای میل اور پاس ورڈ درج کریں۔';

  @override
  String get loginFailed =>
      'لاگ ان نہیں ہوا۔ اپنی تفصیلات چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get loginResetNeedsEmail => 'پہلے اپنا ای میل ایڈریس درج کریں۔';

  @override
  String get loginResetSent => 'پاس ورڈ ری سیٹ ای میل بھیج دی گئی ہے۔';

  @override
  String get loginResetFailed => 'پاس ورڈ ری سیٹ ای میل نہیں بھیجی جا سکی۔';

  @override
  String get homeCashTitle => 'آج کی وصول شدہ نقدی';

  @override
  String get homeOutstanding => 'کسٹمر کی بقایا رقم';

  @override
  String get homeCashCustody => 'نقدی کی تحویل';

  @override
  String get homeQuickActions => 'فوری کام';

  @override
  String get homeTodayEntries => 'آج کے اندراجات';

  @override
  String get homeNoCashAccounts => 'کوئی نقدی کھاتہ ترتیب نہیں دیا گیا۔';

  @override
  String get homeEntriesLoadFailed => 'آج کے اندراجات نہیں مل سکے۔';

  @override
  String get homeNoEntries => 'آج کوئی اندراج نہیں۔';

  @override
  String get homeDashboardFailed => 'ڈیش بورڈ نہیں کھل سکا۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String homePaymentsCount(int count) {
    return '$count ادائیگیاں';
  }

  @override
  String homeDeliveriesCount(int count) {
    return 'آج $count چکر';
  }

  @override
  String get homePaymentReceived => 'رقم وصول ہوئی';

  @override
  String get homeDeliveryFallback => 'ڈیلیوری';

  @override
  String get homeOwnerCash => 'مالک کیش';

  @override
  String get homeDriverCash => 'سید احمد کے پاس نقدی';

  @override
  String get bookDumperTitle => 'ڈمپر بک';

  @override
  String get bookGeneralTitle => 'جنرل بک';

  @override
  String get bookRefresh => 'تازہ کریں';

  @override
  String get bookLoadFailed => 'بک کا ڈیٹا نہیں کھل سکا۔';

  @override
  String get bookRecords => 'اندراجات';

  @override
  String bookCurrentCashHeld(String account) {
    return 'موجودہ نقدی · $account';
  }

  @override
  String get bookBalanceNotProfit => 'یہ بیلنس ڈیٹا بیس سے ہے، منافع نہیں۔';

  @override
  String get bookNewDelivery => 'نئی ڈیلیوری';

  @override
  String get bookExpenses => 'اخراجات';

  @override
  String get bookServices => 'خدمات';

  @override
  String get bookToday => 'آج';

  @override
  String get bookThisMonth => 'یہ مہینہ';

  @override
  String get bookAll => 'تمام';

  @override
  String get bookCustomRange => 'مخصوص مدت';

  @override
  String get bookNoRecords => 'اس مدت کے لیے کوئی اندراج نہیں۔';
}
