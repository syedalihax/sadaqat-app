import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/app/connection_screen.dart';

void main() {
  testWidgets('asks for settings when Supabase is not configured', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(
          isConfigured: false,
          onCheckConnection: () async {},
        ),
      ),
    );

    expect(
      find.text('Supabase settings are missing or invalid.'),
      findsOneWidget,
    );
    expect(find.text('Check connection'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
  });

  testWidgets('shows success after checking the connection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(
          isConfigured: true,
          onCheckConnection: () async {},
        ),
      ),
    );

    await tester.tap(find.text('Check connection'));
    await tester.pumpAndSettle();

    expect(find.text('Supabase connection successful.'), findsOneWidget);
  });

  testWidgets('shows a useful message when Supabase cannot be reached', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(
          isConfigured: true,
          onCheckConnection: () async {
            throw const SocketException('offline');
          },
        ),
      ),
    );

    await tester.tap(find.text('Check connection'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not reach Supabase. Check your internet connection and URL.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('logs out from the signed-in home screen', (
    WidgetTester tester,
  ) async {
    var signOutCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ConnectionScreen(
          isConfigured: true,
          onCheckConnection: () async {},
          onSignOut: () async {
            signOutCalled = true;
          },
        ),
      ),
    );

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(signOutCalled, isTrue);
  });
}
