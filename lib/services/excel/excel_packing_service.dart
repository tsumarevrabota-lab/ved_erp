import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:myapp/dialogs/packing_changes.dart';
import 'package:myapp/models/products.dart';
import 'package:myapp/services/database/db_helper.dart';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:myapp/dialogs/spec_changes.dart';
import 'package:myapp/utils/excel_parsing_util.dart';
import 'package:myapp/style/colors.dart';

class ExcelPackingService {
  final DbHelper _dbHelper = DbHelper();
  static const int kChangeDisplayThreshold = 100;

  Future<void> readPackingList(
    BuildContext context,
    Uint8List fileBytes,
  ) async {
    try {
      var decoder = SpreadsheetDecoder.decodeBytes(fileBytes, update: false);
      var table = decoder.tables.values.first;

      int headerRowIndex = ExcelParsingUtils.findHeaderRow(table);
      if (headerRowIndex == -1) {
        throw Exception(
          "Таблица с товарами не найдена в файле (не найден заголовок 'Артикул')",
        );
      }

      var headerRow = table.rows[headerRowIndex];

      int getIdx(String name) => headerRow.indexWhere(
        (cell) => cell.toString().toLowerCase().trim().contains(name),
      );

      int idxArt = getIdx('артик');
      int idxWeightNet = getIdx('вес нетто');
      int idxWeightGross = getIdx('вес брутто');
      int idxBarcode = getIdx('штрихкод');
      int idxSizes = getIdx('размер');

      List<String> articlesInExcel = [];
      for (int i = headerRowIndex + 1; i < table.maxRows; i++) {
        var row = table.rows[i];
        if (row.length <= idxArt || row[idxArt] == null) continue;
        String a = row[idxArt].toString().trim().replaceAll('/', '-') ?? '';
        if (a.isEmpty || a.toLowerCase() == "null") continue;
        if (a.toLowerCase().contains('total') ||
            a.toLowerCase().contains('итого'))
          break;
        if (a.isNotEmpty) {
          articlesInExcel.add(a.replaceAll('/', '-'));
        }
      }

      if (articlesInExcel.isEmpty)
        throw Exception("Артикулы в файле не найдены.");

      Map<String, ProductModel> dbCache = await _dbHelper.getProductsByList(
        articlesInExcel,
      );

      List<Map<String, dynamic>> excelRows = [];
      List<Map<String, dynamic>> allChanges = [];

      for (int i = headerRowIndex + 1; i < table.maxRows; i++) {
        var row = table.rows[i];
        if (row.length <= idxArt || row[idxArt] == null) continue;
        String artStr = row[idxArt].toString().trim().replaceAll('/', '-');
        if (artStr.isEmpty ||
            artStr.toLowerCase() == "null" ||
            artStr.toLowerCase().contains('total') ||
            artStr.toLowerCase().contains('итого'))
          break;

        ProductModel? dbProd = dbCache[artStr];
        if (dbProd == null) continue;

        try {
          ProductModel excelProd = dbProd.copyWith(
            weightNet: (idxWeightNet != -1 && row.length > idxWeightNet)
                ? ExcelParsingUtils.parseDouble(row, idxWeightNet)
                : 0.0,
            weightGross: (idxWeightGross != -1 && row.length > idxWeightGross)
                ? ExcelParsingUtils.parseDouble(row, idxWeightGross)
                : 0.0,
            barcode: (idxBarcode != -1 && row.length > idxBarcode)
                ? ExcelParsingUtils.parseInt(row, idxBarcode)
                : 0,
            length: (idxSizes != -1 && row.length > idxSizes)
                ? ExcelParsingUtils.parseDouble(row, idxSizes)
                : 0.0,
            width: (idxSizes != -1 && row.length > (idxSizes + 1))
                ? ExcelParsingUtils.parseDouble(row, idxSizes + 1)
                : 0.0,
            height: (idxSizes != -1 && row.length > (idxSizes + 2))
                ? ExcelParsingUtils.parseDouble(row, idxSizes + 2)
                : 0.0,
          );

          var changesMap = dbProd.getChanges(excelProd);
          if (changesMap.isNotEmpty) {
            allChanges.add({'article': artStr, 'changes': changesMap});
          }

          excelRows.add({'article': artStr, 'productModel': excelProd});
        } catch (e) {
          print("Пропущена строка $i из-за ошибки формата: $e");
          continue; // Пропускаем «битую» строку вместо падения всего сервиса
        }
      }

      List<Map<String, dynamic>> finalExcelRows = excelRows;
      await _showPackingResultsDialog(context, finalExcelRows);
      print("Все собраны");

      if (allChanges.isNotEmpty) {
        if (allChanges.length > kChangeDisplayThreshold) {
          final result = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: Text("Обнаружено много изменений (${allChanges.length})"),
              content: Text("Как вы хотите их обработать?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'REJECT_ALL'),
                  child: Text("Отклонить все"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'ACCEPT_ALL'),
                  child: Text("Принять все из файла"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'CANCEL'),
                  child: Text("Отмена"),
                ),
              ],
            ),
          );

          if (result == 'ACCEPT_ALL') {
            // Ничего не меняем
          } else if (result == 'REJECT_ALL') {
            finalExcelRows = excelRows.map((row) {
              row['productModel'] = dbCache[row['article']];
              return row;
            }).toList();
          } else {
            return;
          }
        } else {
          allChanges.sort(
            (a, b) =>
                a['article'].toString().compareTo(b['article'].toString()),
          );

          final List<Map<String, dynamic>>? updatedRows =
              await showPackingChanges(
                context: context,
                specChanges: allChanges,
                excelRows: excelRows,
              );

          if (updatedRows != null) {
            finalExcelRows = updatedRows;
          } else {
            return;
          }
        }
      }

      print("До сохранения");

      await _dbHelper.savePackingListData(
        excelRows: finalExcelRows,
        dbCache: dbCache,
      );

      print("Сохранение");
    } catch (e) {
      print("❌ Ошибка чтения упаковочного листа: $e");
      showDialog(
        context: context,
        builder: (_) =>
            AlertDialog(title: Text("Ошибка"), content: Text(e.toString())),
      );
    }
  }

  Future<void> _showPackingResultsDialog(
    BuildContext context,
    List<Map<String, dynamic>> updatedRows,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 1100,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- ШАПКА ---
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: mainBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.inventory_2_outlined, color: mainBlue),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Результаты загрузки Packing List",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: mainBlue,
                              ),
                            ),
                            Text(
                              "Обновлено позиций: ${updatedRows.length}",
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // --- ТАБЛИЦА (Обернута в Expanded для корректного скролла) ---
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: updatedRows.isEmpty
                        ? _buildEmptyState()
                        : _buildTable(context, updatedRows),
                  ),
                ),

                // --- ПОДВАЛ ---
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("ПОНЯТНО", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable(BuildContext context, List<Map<String, dynamic>> updatedRows) {
    // Создаем контроллер скролла, чтобы Scrollbar в Вебе не падал в ошибку
    final scrollController = ScrollController();

    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: scrollController,
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 56,
            dataRowMinHeight: 48,
            dataRowMaxHeight: 60,
            columns: const [
              DataColumn(label: Text("АРТИКУЛ")),
              DataColumn(label: Text("НЕТТО (КГ)")),
              DataColumn(label: Text("БРУТТО (КГ)")),
              DataColumn(label: Text("ШТРИХКОД")),
              DataColumn(label: Text("ГАБАРИТЫ (ДхШхВ)")),
            ],
            rows: updatedRows.map((row) {
              final product = row['productModel'];
              
              // Безопасное извлечение данных
              final String art = row['article']?.toString() ?? '-';
              final String net = product?.weightNet?.toString() ?? '0';
              final String gross = product?.weightGross?.toString() ?? '0';
              final String barcode = product?.barcode?.toString() ?? '-';
              final String dims = "${product?.length ?? 0} × ${product?.width ?? 0} × ${product?.height ?? 0}";

              return DataRow(
                cells: [
                  DataCell(Text(art, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(net)),
                  DataCell(Text(gross)),
                  DataCell(Text(barcode)),
                  DataCell(Text(dims)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.layers_clear_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            "Нет данных для отображения",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
