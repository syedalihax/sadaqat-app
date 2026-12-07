import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/backup/data/csv_backup_file.dart';

void main() {
  test('encodes Unicode, commas, quotes, line breaks, and null fields', () {
    final bytes = encodeCsvRows(
      ['name', 'notes', 'empty', 'missing'],
      [
        {
          'name': 'Ali, "Bros"',
          'notes': 'First line\r\nدوسری لائن',
          'empty': '',
          'missing': null,
        },
      ],
    );

    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(
      utf8.decode(bytes),
      '"name","notes","empty","missing"\r\n'
      '"Ali, ""Bros""","First line\r\nدوسری لائن","",\r\n',
    );
  });

  test(
    'prefixes formula-like cell values to keep spreadsheet exports safe',
    () {
      final csv = utf8.decode(
        encodeCsvRows(
          ['name', 'notes'],
          [
            {'name': '=2+2', 'notes': '  @SUM(A1:A2)'},
          ],
        ),
      );

      expect(csv, '"name","notes"\r\n"\'=2+2","\'  @SUM(A1:A2)"\r\n');
    },
  );
}
