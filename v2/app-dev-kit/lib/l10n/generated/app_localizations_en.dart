// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navDumper => 'Dumper';

  @override
  String get navGeneral => 'General';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navMore => 'More';

  @override
  String get moreTitle => 'More and reports';

  @override
  String get logoutTitle => 'Log out?';

  @override
  String get logoutConfirm => 'Do you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get logout => 'Log out';

  @override
  String get menuCashHandover => 'Cash handover';

  @override
  String get menuCashHistory => 'Cash handover history';

  @override
  String get menuOperations => 'Purchases, diesel and expenses';

  @override
  String get menuOperationsHistory => 'Operations history';

  @override
  String get menuServices => 'Services';

  @override
  String get menuProjects => 'Projects and deals';

  @override
  String get menuReports => 'Detailed reports';

  @override
  String get menuYardSettings => 'Vehicles and brick marks';

  @override
  String get menuBackup => 'CSV backup';

  @override
  String get loginTitle => 'Log in';

  @override
  String get loginSubtitle => 'For authorized business members only';

  @override
  String get loginEmailLabel => 'Email address';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginDivider => 'or';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginAccessNote =>
      'Public sign-up is closed. Contact the owner to add your account.';

  @override
  String get loginMissingCredentials => 'Enter your email and password.';

  @override
  String get loginFailed => 'Login failed. Check your details and try again.';

  @override
  String get loginResetNeedsEmail => 'Enter your email address first.';

  @override
  String get loginResetSent => 'Password reset email sent.';

  @override
  String get loginResetFailed => 'Could not send the password reset email.';
}
