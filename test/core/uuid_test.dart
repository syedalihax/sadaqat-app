import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/core/uuid.dart';

void main() {
  test('generates a valid UUID v4', () {
    expect(
      newUuidV4(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
