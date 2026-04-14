import 'package:flutter/material.dart';
import 'package:myapp/style/colors.dart';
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
  int dataBaseType = 0; // 0 - Общая, 1 - По артикулам, 2 - Поставщики

  void _toggleArticle(Map<String, String> article) {
    setState(() {
      int index = selectedFromDatabase.indexWhere(
        (item) => item['id'] == article['id'],
      );
      if (index != -1) {
        selectedFromDatabase.removeAt(index);
      } else {
        selectedFromDatabase.add(article);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    TextStyle tabTextStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontFamily: 'TT Days Sans',
      fontWeight: FontWeight.w600,
    );

    // Выбираем виджет в зависимости от активной вкладки
    Widget currentContent;
    switch (dataBaseType) {
      case 0:
        currentContent = DatabaseListWidget(
          onArticleSelected: _toggleArticle,
          selectedIds: selectedFromDatabase.map((e) => e['id']!).toList(),
        );
        break;
      case 1:
        currentContent = DatabaseArticlesWidget(
          onArticleSelected: _toggleArticle,
          selectedIds: selectedFromDatabase.map((e) => e['id']!).toList(),
        );
        break;
      default:
        currentContent = const Center(child: Text("Вкладка в разработке"));
    }

    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            color: mainGrey,
            padding: const EdgeInsets.all(20),
            // Мы убрали внутренний Column и Expanded,
            // так как currentContent сам управляет своими пропорциями 1:1:10
            child: currentContent,
          ),
        ),
      ],
    );
  }

  Widget _buildTab(String label, int index, TextStyle style) {
    bool isActive = dataBaseType == index;
    return Expanded(
      flex: 8,
      child: GestureDetector(
        onTap: () => setState(() => dataBaseType = index),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? mainBlue : mainGrey,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Center(child: Text(label, style: style)),
        ),
      ),
    );
  }

  Widget _buildDateInfo(TextStyle style) {
    return Expanded(
      flex: 12,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: mainGrey,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(8),
          ),
        ),
        child: Center(child: Text("01.04.2026 ~ 24.04.2026", style: style)),
      ),
    );
  }
}
