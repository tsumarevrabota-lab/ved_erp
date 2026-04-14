import 'package:flutter/material.dart';
import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/database_widgets/article_history/articles_history_widget.dart';
import 'package:myapp/widgets/database_widgets/articles_table/database_articles_widget.dart';
import 'package:myapp/widgets/database_widgets/database_all_table/database_list_widget.dart';
import 'package:myapp/widgets/database_widgets/filter_row_widget.dart';
import 'package:myapp/widgets/database_widgets/table_header_row_widget.dart';

class DataBasePage extends StatefulWidget {
  const DataBasePage({super.key});

  @override
  State<DataBasePage> createState() => _DataBaseState();
}

class _DataBaseState extends State<DataBasePage> {
  List<Map<String, String>> selectedFromDatabase = [];
  int dataBaseType = 0;

  void _toggleArticle(Map<String, String> article) {
    setState(() {
      int index = selectedFromDatabase.indexWhere(
        (item) => item['id'] == article['id'],
      );

      if (index != -1) {
        selectedFromDatabase.removeAt(index);
        print("Удалено: ${article['id']}");
      } else {
        selectedFromDatabase.add(article);
        print("Добавлено: ${article['id']}");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Формируем список актуальных ID для передачи в виджеты
    final List<String> currentSelectedIds = 
        selectedFromDatabase.map((e) => e['id']!).toList();

    // Пересоздаем список виджетов при каждом билде, чтобы они видели изменения selectedIds
    final List<Widget> dataBaseWidgets = [
      DatabaseListWidget(
        onArticleSelected: _toggleArticle,
        selectedIds: currentSelectedIds,
      ),
      DatabaseArticlesWidget(
        onArticleSelected: _toggleArticle,
        selectedIds: currentSelectedIds,
      ),
      ArticleHistoryWidget(),
    ];

    TextStyle nonSelectedTextStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontFamily: 'TT Days Sans',
      fontWeight: FontWeight.w600,
    );

    TextStyle selectedTextStyle = TextStyle(
      color: mainBlue,
      fontSize: 16,
      fontFamily: 'TT Days Sans',
      fontWeight: FontWeight.w600,
    );

    return Column(
      children: [
        // Шапка с вкладками
        Expanded(
          flex: 1,
          child: Container(
            color: addGreyLight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(flex: 1, child: SizedBox()),
                
                // Вкладка: Общая таблица
                _buildTabButton("Общая таблица", 0, dataBaseType == 0),
                
                // Вкладка: Артикул
                _buildTabButton("Артикул", 1, dataBaseType == 1),
                
                // Вкладка: Поставщики
                _buildTabButton("История заказов", 2, dataBaseType == 2),

                const Expanded(flex: 8, child: SizedBox()),

                // Инфо панель с датой
                Expanded(
                  flex: 12,
                  child: FractionallySizedBox(
                    heightFactor: 0.2,
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: BoxDecoration(
                        color: mainGrey,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          "Дата от: 01.04.2026 ~ Дата до: 24.04.2026",
                          style: nonSelectedTextStyle,
                        ),
                      ),
                    ),
                  ),
                ),
                const Expanded(flex: 1, child: SizedBox()),
              ],
            ),
          ),
        ),

        // Основной контент
        Expanded(
          flex: 5,
          child: Container(
            decoration: BoxDecoration(
              color: mainGrey,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double radius = constraints.maxHeight * 0.01;
                return Center(
                  child: Container(
                    width: constraints.maxWidth * 0.95,
                    height: constraints.maxHeight * 0.9,
                    decoration: BoxDecoration(
                      color: addGreyLight,
                      borderRadius: BorderRadius.all(Radius.circular(radius)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: dataBaseWidgets[dataBaseType],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Вспомогательный метод для отрисовки кнопки вкладки
  Widget _buildTabButton(String label, int index, bool isActive) {
  return Expanded(
    flex: 8,
    child: FractionallySizedBox(
      heightFactor: 0.2,
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Выносим скругление в переменную, чтобы использовать в двух местах
          const borderRadius = BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(8),
          );

          return Container(
            decoration: BoxDecoration(
              color: isActive ? mainBlue : Colors.white,
              borderRadius: borderRadius,
            ),
            child: TextButton(
              onPressed: () => setState(() => dataBaseType = index),
              style: TextButton.styleFrom(
                // Убираем стандартные отступы, чтобы текст центрировался корректно
                padding: EdgeInsets.zero, 
                // Задаем форму кнопки точно такую же, как у контейнера
                shape: const RoundedRectangleBorder(
                  borderRadius: borderRadius,
                ),
                // Цвет всплеска (эффект нажатия)
                foregroundColor: isActive ? Colors.white.withOpacity(0.2) : mainBlue.withOpacity(0.1),
              ),
              child: Center( // Центрируем текст явно
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : mainBlue,
                    fontSize: constraints.maxHeight * 0.45, // Чуть уменьшил, чтобы не впритык
                    fontFamily: 'TT Days Sans',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
}