import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';

class ExcelParsingUtils {
  static int findHeaderRow(SpreadsheetTable table) {
    for (int i = 0; i < table.maxRows; i++) {
      var row = table.rows[i];
      if (row.any((cell) => cell.toString().toLowerCase().trim().contains('артикул'))) {
        return i;
      }
    }
    return -1;
  }

  static int findProducerRow(SpreadsheetTable table, int headerRowIndex) {
    for (int i = 0; i < headerRowIndex; i++) {
      var row = table.rows[i];
      if (row.any((cell) => cell.toString().toLowerCase().trim().contains('производитель'))) {
        return i;
      }
    }
    return -1;
  }

  static double? parseDouble(List<dynamic> row, int index) {
    if (index != -1 && index < row.length && row[index] != null) {
      final value = row[index].toString().replaceAll(',', '.');
      return double.tryParse(value);
    }
    return null;
  }

  static int? parseInt(List<dynamic> row, int index) {
    if (index != -1 && index < row.length && row[index] != null) {
      final value = row[index].toString();
      return int.tryParse(value);
    }
    return null;
  }
}
