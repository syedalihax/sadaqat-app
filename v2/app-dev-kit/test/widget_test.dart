import 'package:flutter_test/flutter_test.dart';

import 'package:sadaqat_app/main.dart';

void main() {
  testWidgets('App name renders', (WidgetTester tester) async {
    await tester.pumpWidget(const SadaqatApp());

    expect(find.text('Sadaqat App'), findsOneWidget);
  });

  testWidgets('Debug design gallery opens', (WidgetTester tester) async {
    await tester.pumpWidget(const SadaqatApp());
    await tester.tap(find.text('Design Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Clay Card'), findsOneWidget);
  });
}
