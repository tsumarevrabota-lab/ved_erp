import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/products.dart';
import 'package:myapp/services/database/db_helper.dart';
import 'package:myapp/style/colors.dart';
import 'package:myapp/utils/excel_parsing_util.dart';
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import 'package:myapp/dialogs/spec_changes.dart';

class ExcelService {
  final DbHelper _dbHelper = DbHelper();

  Future<void> readExcel(
    BuildContext context,
    String lot,
    String manager,
    Uint8List fileBytes,
    String id,
  ) async {
    try {
      var decoder = SpreadsheetDecoder.decodeBytes(fileBytes, update: false);
      var table = decoder.tables.values.first;

      int count = 0;
      List<Map<String, dynamic>> excelRows = [];
      Map<String, List<dynamic>> allAddedData = {};

      int specNum = -1;
      String supplierName = "";
      DateTime specDate = DateTime(2000, 1, 1);

      String currentProducer = "";
      String brendPrev = "";
      String producerPrev = "";
      String hsCodePrev = "";

      double totalAmount = 0;

      //Поиск строки, где начинается таблица с артикулми
      int headerRowIndex = ExcelParsingUtils.findHeaderRow(table);

      if (headerRowIndex == -1) {
        throw showDialog(
          context: context,
          builder: (_) => AlertDialog(
            content: Text("Таблица с товарами не найдена в файле"),
          ),
        );
      }

      var headerRow = table.rows[headerRowIndex];

      int getIdx(String name) => headerRow.indexWhere(
        (cell) => cell.toString().toLowerCase().contains(name),
      );

      int idxArt = -1,
          idxRu = -1,
          idxEn = -1,
          idxBr = -1,
          idxPr = -1,
          idxHS = -1,
          idxPrice = -1,
          idxQty = -1,
          idxAmount = -1;
      try {
        idxArt = getIdx('артик');
        idxRu = getIdx('на русском');
        idxEn = getIdx('на английском');
        idxBr = getIdx('марка') != -1 ? getIdx('марка') : getIdx('brand');
        idxPr = getIdx('производитель');
        idxHS = getIdx('тн вэд');
        idxPrice = getIdx('цена');
        idxQty = getIdx('количество') != -1
            ? getIdx('количество')
            : getIdx('кол-во');
        idxAmount = getIdx('сумма');
      } catch (e) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            content: Text("Не удалось распознать колонки таблицы"),
          ),
        );
      }

      List<String> articlesInExcel = [];

      for (int i = headerRowIndex + 1; i < table.maxRows; i++) {
        String a = table.rows[i][idxArt].toString();
        if (a.toLowerCase().contains('total')) {
          break;
        }
        if (a.isNotEmpty) {
          articlesInExcel.add(a);
        }
      }

      if (articlesInExcel.isEmpty)
        throw showDialog(
          context: context,
          builder: (_) => AlertDialog(content: Text("Артикулы не найдены")),
        );

      Map<String, ProductModel> dbCache = await _dbHelper.getProductsByList(
        articlesInExcel,
      );

      try {
        int specRowIdx = table.rows.indexWhere(
          (r) =>
              r.any((c) => c.toString().toLowerCase().contains('спецификация')),
        );

        if (specRowIdx != -1) {
          for (var cell in table.rows[specRowIdx]) {
            if (cell == null) continue;

            if (cell is DateTime) {
              specDate = cell;
              continue;
            }

            String val = cell.toString().trim();
            if (val.isEmpty) continue;

            DateTime? parsedDate =
                DateFormat("dd.MM.yyyy").tryParse(val) ??
                DateTime.tryParse(val);
            if (parsedDate != null) {
              specDate = parsedDate;
              continue;
            }

            String cleanNum = val.replaceAll(RegExp(r'[#№\s]'), '');
            int? parsedNum = int.tryParse(cleanNum);

            if (parsedNum != null) {
              specNum = parsedNum;
            }
          }
        }
      } catch (e) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            content: Text(
              "Не удалось определить номер спецификации или ее дату.",
            ),
          ),
        );
      }

      try {
        int sellerIdx = table.rows.indexWhere(
          (r) => r.any(
            (c) =>
                c.toString().toLowerCase().contains('seller') ||
                c.toString().toLowerCase().contains('продавец'),
          ),
        );
        if (sellerIdx != -1 && sellerIdx + 1 < table.maxRows) {
          for (var cell in table.rows[sellerIdx + 1]) {
            if (cell != null && cell.toString().trim().isNotEmpty) {
              supplierName = cell.toString().split('\n').first.trim();
              break;
            }
          }
        }
      } catch (e) {
        showDialog(
          context: context,
          builder: (_) =>
              AlertDialog(content: Text("Не удалось определить поставщика")),
        );
      }

      int producerRowIndex = ExcelParsingUtils.findProducerRow(
        table,
        headerRowIndex,
      );

      if (producerRowIndex != -1) {
        for (int i = 0; i < table.rows[producerRowIndex].length; i++) {
          if (table.rows[producerRowIndex][i].toString().toLowerCase().contains(
            "производитель",
          )) {
            continue;
          }

          if (table.rows[producerRowIndex][i] != "" &&
              table.rows[producerRowIndex][i] != null) {
            currentProducer = table.rows[producerRowIndex][i];
          }
        }
      }

      List<Map<String, dynamic>> allChanges = [];

      for (int i = headerRowIndex + 1; i < table.maxRows; i++) {
        var row = table.rows[i];

        if (row.length <= idxArt || row[idxArt] == null) continue;

        String artStr = row[idxArt].toString().trim();

        // Условие выхода и пропуска мусора
        if (artStr.isEmpty || artStr.toLowerCase() == "null") continue;
        if (artStr.toLowerCase().contains('total') ||
            artStr.toLowerCase().contains('итого'))
          break;


        artStr = artStr.replaceAll('/', '-');

        print("Обработка артикула: $artStr");

        double price = double.tryParse(row[idxPrice]?.toString() ?? '0') ?? 0.0;
        double amount =
            double.tryParse(row[idxAmount]?.toString() ?? '0') ?? 0.0;
        int qty = int.tryParse(row[idxQty]?.toString() ?? '0') ?? 0;
        totalAmount += amount;

        String currentBrend = "";

        if (idxBr != -1) {
          currentBrend = (row[idxBr] != null)
              ? row[idxBr].toString().trim()
              : brendPrev;
          if (currentBrend.isNotEmpty && currentBrend.toLowerCase() != "null") {
            brendPrev = currentBrend;
          } else {
            throw showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: Text(
                  "Не удалось вычислить бренд для артикула ${artStr}",
                ),
              ),
            );
          }
        } else {
          if (RegExp(r'^[1-4]').hasMatch(artStr)) {
            currentBrend = "TruEnergy";
          } else if (RegExp(r'^[5-9]').hasMatch(artStr)) {
            currentBrend = "DzivaTek";
          }
        }

        if (idxPr != -1) {
          currentProducer = (row[idxPr] != null)
              ? row[idxPr].toString().trim()
              : producerPrev;
          if (currentProducer.isNotEmpty &&
              currentProducer.toLowerCase() != "null") {
            producerPrev = currentProducer;
          } else {
            throw showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: Text(
                  "Не удалось определить код производителя для артикула ${artStr}",
                ),
              ),
            );
          }
        }

        String currentHS = (idxHS != -1 && row[idxHS] != null)
            ? row[idxHS].toString().trim()
            : hsCodePrev;
        if (currentHS.isNotEmpty && currentHS.toLowerCase() != "null") {
          hsCodePrev = currentHS;
        } else {
          throw showDialog(
            context: context,
            builder: (_) => AlertDialog(
              content: Text(
                "Не удалось определить код ТН ВЭД для артикула ${artStr}",
              ),
            ),
          );
        }

        ProductModel excelProd = ProductModel(
          article: artStr,
          nameRu: row[idxRu]?.toString() ?? "",
          nameEn: row[idxEn]?.toString() ?? "",
          brand: currentBrend,
          lowerCaseBrand: currentBrend.toLowerCase(),
          producer: currentProducer,
          hsCode: currentHS,
          price: double.parse(price.toStringAsFixed(2)),
        );

        ProductModel? dbProd = dbCache[artStr];

        if (dbProd != null) {
          var changesMap = dbProd.getChanges(excelProd);
          if (changesMap.isNotEmpty) {
            allChanges.add({'article': artStr, 'changes': changesMap});
          }
        }

        Map<String, dynamic> orderData = {
          'article': artStr,
          'price': double.parse(price.toStringAsFixed(2)),
          'quantity': qty,
          'amount': double.parse(amount.toStringAsFixed(2)),
          'spec_number': specNum,
          'brand': currentBrend,
          'spec_date': DateFormat('dd.MM.yyyy').format(specDate),
          'supplier_name': supplierName,
          'lot': lot,
          'manager': manager,
        };

        excelRows.add({
          'article': artStr,
          'productModel':
              excelProd, 
          'orderData': orderData,
        });

        allAddedData[artStr] = [
          row[idxRu]?.toString() ?? "",
          row[idxEn]?.toString() ?? "",
          currentHS,
          price.toStringAsFixed(2),
          qty.toString(),
          amount.toStringAsFixed(2),
          currentBrend,
          currentProducer.split(',').first.trim(),
        ];
        count++;
      }

      List<Map<String, dynamic>> finalExcelRows = excelRows;

      _showResultsDialog(
        context,
        allAddedData,
        count,
        manager,
        lot,
        supplierName,
        specNum.toString(),
        DateFormat('dd.MM.yyyy').format(specDate),
      );

      if (allChanges.isNotEmpty) {
        allChanges.sort(
          (a, b) => a['article'].toString().compareTo(b['article'].toString()),
        );

        final List<Map<String, dynamic>>? updatedRows =
            await DialogSpecChanges.showSpecChanges(
              context: context,
              specChanges: allChanges,
              excelRows: excelRows,
            );

        if (updatedRows != null) {
          finalExcelRows = updatedRows;
        }
      }

      try {
        await _dbHelper.saveExcelSpecData(
          lot: lot,
          excelRows: finalExcelRows,
          dbCache: dbCache,
          supplier: supplierName,
          specNUm: specNum,
          date: specDate,
          totalSum: totalAmount
        );
      } catch (e) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            content: Text("Не удалось сохранить данные в БД: $e"),
          ),
        );
      }

      
    } catch (e) {
      print("❌ Ошибка чтения Excel: $e");
    }
  }

  void _showResultsDialog(
    BuildContext context,
    Map<String, List<dynamic>> allAddedData,
    int count,
    String manager,
    String lot,
    String supplier,
    String specNumber,
    String specDate,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Результаты загрузки (Обновлено: $count)",
            style: TextStyle(
              fontFamily: 'TT Days Sans',
              fontSize: 16,
              color: mainBlue,
            ),
          ),
          content: SingleChildScrollView(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 40,
                        runSpacing: 10,
                        children: [
                          _buildInfoRow("Менеджер", manager),
                          _buildInfoRow("Lot", lot),
                          _buildInfoRow("Поставщик", supplier),
                          _buildInfoRow("Спецификация", "#$specNumber"),
                          _buildInfoRow("Дата", specDate),
                        ],
                      ),
                      const Divider(height: 30),
                    ],
                  ),

                  DataTable(
                    columns: const [
                      DataColumn(label: Text("Артикул")),
                      DataColumn(label: Text("Название на русском")),
                      DataColumn(label: Text("Название на английском")),

                      DataColumn(label: Text("ТН ВЭД")),
                      DataColumn(label: Text("Цена")),
                      DataColumn(label: Text("Количество")),
                      DataColumn(label: Text("Сумма")),
                      DataColumn(label: Text("Бренд")),
                      DataColumn(label: Text("Производитель")),
                    ],
                    rows: allAddedData.entries.map((entry) {
                      String article = entry.key;
                      List<dynamic> values = entry.value;

                      return DataRow(
                        cells: [
                          DataCell(Text(article)),
                          ...values
                              .map((val) => DataCell(Text(val.toString())))
                              .toList(),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Закрыть"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text.rich(
        TextSpan(
          style: TextStyle(
            fontFamily: 'TT Days Sans',
            fontSize: 14,
            color: mainBlue,
          ),
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }
}
