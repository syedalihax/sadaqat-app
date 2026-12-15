import 'package:flutter_test/flutter_test.dart';

import 'package:sadaqat_app/main.dart';

void main() {
  testWidgets('App name renders', (WidgetTester tester) async {
    await tester.pumpWidget(const SadaqatApp());

    expect(find.text('Sadaqat App'), findsOneWidget);
  });
}
