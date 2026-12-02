import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/auth/ui/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthApiException;

void main() {
  testWidgets('requires email and password before submitting', (
    WidgetTester tester,
  ) async {
    var loginCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: (email, password) async {
            loginCalled = true;
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(loginCalled, isFalse);
  });

  testWidgets('trims email and passes the password to Supabase', (
    WidgetTester tester,
  ) async {
    String? submittedEmail;
    String? submittedPassword;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: (email, password) async {
            submittedEmail = email;
            submittedPassword = password;
          },
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('loginEmailField')),
      '  owner@example.com  ',
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      'test-password',
    );
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(submittedEmail, 'owner@example.com');
    expect(submittedPassword, 'test-password');
    expect(find.byKey(const Key('loginError')), findsNothing);
  });

  testWidgets('shows a clear message for incorrect credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: (email, password) async {
            throw const AuthApiException(
              'Invalid login credentials',
              statusCode: '400',
              code: 'invalid_credentials',
            );
          },
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('loginEmailField')),
      'owner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      'wrong-password',
    );

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('shows a message when there is no internet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: (email, password) async {
            throw const SocketException('offline');
          },
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('loginEmailField')),
      'owner@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      'test-password',
    );

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Check your internet and try again.'),
      findsOneWidget,
    );
  });
}
