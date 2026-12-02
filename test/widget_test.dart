import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/main.dart';

void main() {
  testWidgets('shows blank home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}
