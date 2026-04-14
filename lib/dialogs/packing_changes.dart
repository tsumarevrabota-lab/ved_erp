import 'package:flutter/material.dart';
import 'package:myapp/models/products.dart';
import 'package:myapp/style/colors.dart';

Future<List<Map<String, dynamic>>?> showPackingChanges({
  required BuildContext context,
  required List<Map<String, dynamic>> specChanges,
  required List<Map<String, dynamic>> excelRows,
}) {
  return showDialog<List<Map<String, dynamic>>>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setStateInternal) {
          return AlertDialog(
            title: Text("Изменения весогабаритов (${specChanges.length})"),
            content: SizedBox(
              width: 1000,
              height: 600,
              child: specChanges.isEmpty
                  ? const Center(child: Text("Все изменения обработаны"))
                  : Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        child: DataTable(
                          horizontalMargin: 10, // Как в спецификации
                          columnSpacing: 20,    // Как в спецификации
                          columns: const [
                            DataColumn(label: Text('Артикул')),
                            DataColumn(label: Text('Параметр')),
                            DataColumn(label: Text('Было → Стало')),
                            DataColumn(label: Text('Действие')),
                          ],
                          rows: specChanges.expand((item) {
                            Map<String, Map<String, dynamic>> changes =
                                item['changes'];

                            return changes.entries.map((entry) {
                              String fieldName = entry.key;
                              dynamic oldValue = entry.value['old'];
                              dynamic newValue = entry.value['new'];

                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      item['article'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      fieldName,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      "$oldValue → $newValue",
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        acceptAction(
                                          onDone: () {
                                            setStateInternal(() {
                                              changes.remove(fieldName);
                                              if (changes.isEmpty) {
                                                specChanges.remove(item);
                                              }
                                            });
                                          },
                                        ),
                                        const SizedBox(width: 10), // Унифицировано 10
                                        rejectAction(
                                          onDone: () {
                                            int index = excelRows.indexWhere(
                                              (row) =>
                                                  row['article'] ==
                                                  item['article'],
                                            );
                                            if (index != -1) {
                                              setStateInternal(() {
                                                ProductModel model =
                                                    excelRows[index]['productModel'];
                                                
                                                _rollbackField(
                                                  model,
                                                  fieldName,
                                                  oldValue,
                                                );
                                                
                                                changes.remove(fieldName);
                                                if (changes.isEmpty) {
                                                  specChanges.remove(item);
                                                }
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            });
                          }).toList(),
                        ),
                      ),
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, excelRows),
                child: const Text("ЗАКРЫТЬ"), // Привел к стилю первого окна
              ),
            ],
          );
        },
      );
    },
  );
}

// Вспомогательный метод и экшены остаются без изменений, 
// так как они уже используют нужные стили и цвета
void _rollbackField(ProductModel model, String field, dynamic value) {
  switch (field) {
    case 'weight_net': model.weightNet = value; break;
    case 'weight_gross': model.weightGross = value; break;
    case 'barcode': model.barcode = value; break;
    case 'length': model.length = value; break;
    case 'width': model.width = value; break;
    case 'height': model.height = value; break;
  }
}

Widget acceptAction({required VoidCallback onDone}) {
  return SizedBox(
    height: 32,
    child: Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF311B92),
              shape: const StadiumBorder(),
              elevation: 0,
              minimumSize: const Size(100, 32),
              padding: const EdgeInsets.only(left: 25, right: 12),
            ),
            onPressed: onDone,
            child: const Text(
              "Принять",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        Positioned(
          left: 0,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 20),
          ),
        ),
      ],
    ),
  );
}

Widget rejectAction({required VoidCallback onDone}) {
  return SizedBox(
    height: 32,
    child: Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: mainBlue,
              shape: const StadiumBorder(),
              elevation: 0,
              minimumSize: const Size(100, 32),
              padding: const EdgeInsets.only(left: 25, right: 12),
            ),
            onPressed: onDone,
            child: const Text(
              "Отклонить",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
        Positioned(
          left: 0,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 20),
          ),
        ),
      ],
    ),
  );
}