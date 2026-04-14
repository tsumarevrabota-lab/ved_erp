import 'package:flutter/material.dart';
import 'package:myapp/style/colors.dart'; // Твой файл с mainBlue

class ExcelUploadRulesPanel extends StatelessWidget {
  const ExcelUploadRulesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 800,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Шапка панели
          Row(
            children: [
              // Иконка документа с зеленой галочкой
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Icon(Icons.description, color: mainBlue, size: 32),
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 8,
                    child: Icon(Icons.check_circle, color: Colors.green, size: 16),
                  ),
                ],
              ),
              const SizedBox(width: 15),
              Text(
                "Инструкция по подготовке Excel",
                style: TextStyle(
                  fontFamily: 'TT Days Sans',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: mainBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),

          // Список правил
          Expanded(
            child: ListView(
              children: [
                _buildRule(
                  "1. Правило «Первой строки»",
                  "Весь файл должен начинаться со слова «Спецификация» (в ячейках A1, B1 или C1).\n"
                  "• Номер и дата должны стоять в разных (соседних) ячейках.\n"
                  "• Ошибка: не пишите всё в одну ячейку (Спецификация №5 от...), система их не разделит.",
                ),
                _buildRule(
                  "2. Заголовки таблицы",
                  "Чтение товаров начнется только после того, как будет найдена ячейка «Артикул».\n"
                  "• Названия колонок должны быть без опечаток (Количество, Цена, Сумма).\n"
                  "• Если назвать колонку «Price» вместо «Цена», она будет проигнорирована.",
                ),
                _buildRule(
                  "3. Остановка чтения (Total)",
                  "Как только в колонке Артикул встретятся слова «Total», «Итого» или знаки «//», импорт завершится.\n"
                  "• Важно: не используйте эти слова внутри самих названий артикулов.",
                ),
                _buildRule(
                  "4. Информация о продавце",
                  "Для определения поставщика создайте ячейку «Seller» или «Продавец».\n"
                  "• Название компании должно быть написано строго в ячейке СРАЗУ ПОД этим словом.",
                ),
                _buildRule(
                  "5. Формат данных",
                  "• Дата: стандартный формат (ДД.ММ.ГГГГ).\n"
                  "• Числа: в колонках Цены и Количества только цифры (без 'руб.', 'шт.', и т.д.).\n"
                  "• Листы: считывается только самая первая (левая) вкладка файла.",
                ),
                _buildRule(
                  "6. Форматы файлов",
                  "Разрешены только расширения .xlsx и .xls.\n"
                  "• Файлы .pdf, .csv или текстовые документы не поддерживаются.",
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRule(String title, String description, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'TT Days Sans',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontFamily: 'TT Days Sans',
              fontSize: 14,
              height: 1.4,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}