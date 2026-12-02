import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/app/router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('redirects logged-out users away from protected routes', () {
    expect(authRedirect(isAuthenticated: false, location: '/'), '/login');
  });

  test('allows logged-out users to open the login screen', () {
    expect(authRedirect(isAuthenticated: false, location: '/login'), isNull);
  });

  test('sends authenticated users from login to the home screen', () {
    expect(authRedirect(isAuthenticated: true, location: '/login'), '/');
  });

  test('allows authenticated users to open protected routes', () {
    expect(authRedirect(isAuthenticated: true, location: '/'), isNull);
  });

  testWidgets('logged-out users cannot open the home route', (
    WidgetTester tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    final appRouter = AppRouter(client);
    addTearDown(() {
      appRouter.dispose();
      client.auth.stopAutoRefresh();
    });

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    appRouter.router.go('/');
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
  });
}
