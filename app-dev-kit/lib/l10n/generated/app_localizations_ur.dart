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
  String get navHandover => 'حوالگی';

  @override
  String get navPayment => 'وصولی';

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
  String get loginTitle => 'Welcome';

  @override
  String get loginBrandEnglish => 'Sadaqat Suppliers';

  @override
  String get loginBrandUrdu => 'صداقت میٹریل سپلائرز';

  @override
  String get loginEmailLabel => 'Email Address (ای میل ایڈریس)';

  @override
  String get loginPasswordHint => 'Password (پاس ورڈ درج کریں)';

  @override
  String get loginForgotPassword => 'Forgot Password?';

  @override
  String get loginForgotPasswordUrdu => 'پاس ورڈ یاد نہیں؟';

  @override
  String get loginButtonEnglish => 'Login';

  @override
  String get loginButtonUrdu => '(لاگ ان)';

  @override
  String get loginDivider => 'OR (یا)';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginGoogleNotConfigured =>
      'گوگل لاگ ان کے لیے Google OAuth اور Supabase Google provider مکمل ترتیب نہیں ہے۔';

  @override
  String get loginGoogleFailed =>
      'گوگل کے ذریعے لاگ ان نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get loginPrivacyPolicy => 'Privacy Policy';

  @override
  String get loginCopyright =>
      'Copyright © Sadaqat Material Suppliers 2026. All Rights Reserved.';

  @override
  String get loginVersion => 'Version 2.0';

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
  String get resetPasswordTitle => 'Reset Password (پاس ورڈ تبدیل کریں)';

  @override
  String get resetPasswordSubtitle =>
      'اپنے اکاؤنٹ کے لیے نیا پاس ورڈ درج کریں۔';

  @override
  String get resetPasswordNewPasswordHint => 'New Password (نیا پاس ورڈ)';

  @override
  String get resetPasswordConfirmPasswordHint =>
      'Confirm Password (پاس ورڈ دوبارہ درج کریں)';

  @override
  String get resetPasswordUpdate => 'Update Password (پاس ورڈ محفوظ کریں)';

  @override
  String get resetPasswordMismatch => 'دونوں پاس ورڈ ایک جیسے نہیں ہیں۔';

  @override
  String get resetPasswordTooShort => 'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے۔';

  @override
  String get resetPasswordSuccess => 'پاس ورڈ کامیابی سے تبدیل ہو گیا۔';

  @override
  String get resetPasswordFailed =>
      'پاس ورڈ تبدیل نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get homeCashTitle => 'آج کی وصول شدہ نقدی';

  @override
  String get homeBooks => 'کھاتے';

  @override
  String get homeDumperBook => 'ڈمپر کھاتہ';

  @override
  String get homeGeneralBook => 'جنرل کھاتہ';

  @override
  String get homeCustomerBook => 'کسٹمرز';

  @override
  String get homeOperationsTitle => 'کاروباری امور';

  @override
  String get homeTodayTrips => 'آج کے چکر';

  @override
  String get homeDriverCashLabel => 'ڈرائیور کے پاس نقدی';

  @override
  String get homeTripsLabel => 'چکر';

  @override
  String get homeServicesLabel => 'خدمات';

  @override
  String homeActiveAccounts(int count) {
    return '$count فعال کھاتے';
  }

  @override
  String homeLoadsCount(int count) {
    return '$count لوڈ';
  }

  @override
  String get homeBulkDiesel => 'تھوک ڈیزل';

  @override
  String get homePurchases => 'خریداری';

  @override
  String get homeExpenses => 'اخراجات';

  @override
  String get homeRates => 'ریٹ لسٹ';

  @override
  String get homeTodayVehicles => 'آج کی گاڑیاں';

  @override
  String get homeTractor => 'ٹریکٹر';

  @override
  String get homeLoader => 'لوڈر';

  @override
  String get homeAllEntries => 'سب دیکھیں';

  @override
  String get homeHideBalance => 'چھپائیں';

  @override
  String get homeShowBalance => 'دکھائیں';

  @override
  String get homeOutstanding => 'کسٹمر کی بقایا رقم';

  @override
  String get homeCashCustody => 'نقدی کی تحویل';

  @override
  String get homeQuickActions => 'فوری کام';

  @override
  String get homeTodayEntries => 'آج کے اندراجات';

  @override
  String get homeShowLessEntries => 'کم دیکھیں';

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
  String get homeServiceEntry => 'خدمات';

  @override
  String get homeExpenseEntry => 'اخراجات';

  @override
  String get homePurchaseEntry => 'خریداری';

  @override
  String get homeDieselEntry => 'ڈیزل';

  @override
  String get homeHandoverEntry => 'حوالگی';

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
