import 'package:flutter/material.dart';
import 'package:myapp/screens/excel_loading_screens/excel_loading_notes.dart';
import 'package:myapp/style/colors.dart';
// Предположим, что ExcelUploadRulesPanel импортирован корректно

class ExcelLoadingNotes extends StatelessWidget {
  const ExcelLoadingNotes({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Убрал жесткую высоту или увеличил её, чтобы 3 ряда текста влезли
      constraints: const BoxConstraints(minHeight: 150),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center, // Выравнивание иконок по центру высоты
        children: [
          // Левая иконка
          Icon(Icons.assignment_turned_in, color: Colors.green, size: 30),

          const SizedBox(width: 16), // Фиксированный отступ вместо flex
          // Центральный блок с текстом
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Требования к файлам",
                  style: TextStyle(
                    fontFamily: 'TT Days Sans',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: mainBlue,
                  ),
                ),
                const SizedBox(height: 8),
                _buildCompactRow(
                  "• Вначале файла должно быть слово «Спецификация»",
                  "• Название поставщика должно быть под ячейкой со словом «Продавец»",
                ),
                _buildCompactRow(
                  "• Поиск товаров в файле начинается с «Артикул»",
                  "• Желательно соблюдать формат дат ДД.ММ.ГГГГ",
                ),
                _buildCompactRow(
                  "• Считывание товаров останавливается на слове «Total»",
                  "• Принимаемые форматы - .xlsx и .xls",
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Правая иконка (кнопка)
          IconButton(
            style: IconButton.styleFrom(
              foregroundColor: mainBlue, // Это принудительно покрасит иконку
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ExcelUploadRulesPanel(),
                ),
              );
            },
            icon: Icon(Icons.sticky_note_2),
          ),
        ],
      ),
    );
  }

  // Вспомогательный метод для строк текста, чтобы не дублировать Expanded flex
  Widget _buildCompactRow(String left, String right) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              style: const TextStyle(
                fontFamily: 'TT Days Sans',
                fontSize: 11,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              right,
              style: const TextStyle(
                fontFamily: 'TT Days Sans',
                fontSize: 11,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
