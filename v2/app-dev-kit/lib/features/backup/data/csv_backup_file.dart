import 'dart:convert';
import 'dart:typed_data';

class CsvBackupFile {
  const CsvBackupFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

Uint8List encodeCsvRows(
  List<String> columns,
  Iterable<Map<String, dynamic>> rows,
) {
  final csv = StringBuffer('\uFEFF');
  csv.write(columns.map(encodeCsvCell).join(','));
  csv.write('\r\n');
  for (final row in rows) {
    csv.write(columns.map((column) => encodeCsvCell(row[column])).join(','));
    csv.write('\r\n');
  }
  return Uint8List.fromList(utf8.encode(csv.toString()));
}

String encodeCsvCell(Object? value) {
  if (value == null) return '';

  var text = value.toString();
  if (value is String && RegExp(r'^[\t\r\n ]*[=+\-@]').hasMatch(text)) {
    text = "'$text";
  }
  return '"${text.replaceAll('"', '""')}"';
}
