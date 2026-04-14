import 'package:flutter/material.dart';
import 'package:myapp/services/database/db_helper.dart';
import 'package:myapp/style/colors.dart';
import 'package:myapp/models/products.dart';
import 'package:myapp/widgets/database_widgets/filter_row_widget.dart';
import 'package:myapp/widgets/database_widgets/table_header_row_widget.dart';

class DatabaseArticlesWidget extends StatefulWidget {
  final ValueChanged<Map<String, String>> onArticleSelected;
  final List<String> selectedIds;

  const DatabaseArticlesWidget({
    super.key,
    required this.onArticleSelected,
    required this.selectedIds,
  });

  @override
  State<DatabaseArticlesWidget> createState() => _DatabaseArticlesWidgetState();
}

class _DatabaseArticlesWidgetState extends State<DatabaseArticlesWidget> {
  final TextEditingController _searchController = TextEditingController();
  final DbHelper _dbHelper = DbHelper();
  List<Map<String, String>> _foundArticles = [];
  bool _isLoading = false;

  Future<void> _handleSearch() async {
    List<String> ids = _searchController.text
        .split(RegExp(r'[,\n\s]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (ids.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final results = await _dbHelper.getProductsByList(ids);

      setState(() {
        _foundArticles = results.values.map((prod) {
          return {
            'id': prod.article, // Твой артикул из модели
            'product_name_ru': prod.nameRu,
            'brand': prod.brand,
            'hs_code': prod.hsCode,
            'last_price': prod.price?.toString() ?? '0',
          };
        }).toList();
      });
    } catch (e) {
      debugPrint("Ошибка поиска: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double containerHeight = constraints.maxHeight;
        final double borderRadius = containerHeight * 0.01;
        final double blurRadius = containerHeight * 0.01;
        final double spreadRadius = containerHeight * 0.005;

        return Column(
          children: [
            // 1. Зона поиска/фильтров (Flex 1)
            // Здесь мы используем твой TextField, но вставляем его в структуру
            Expanded(
              flex: 1, 
              child: FilterRowWidet(), // Если хочешь общие фильтры
            ),

            // 2. Шапка таблицы (Flex 1)
            const Expanded(
              flex: 1,
              child: TableHeaderRowWidget(),
            ),

            // 3. Тело таблицы (Flex 10)
            Expanded(
              flex: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: addGreyLight,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: blurRadius,
                      spreadRadius: spreadRadius,
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(borderRadius),
                    bottomRight: Radius.circular(borderRadius),
                  ),
                ),
                child: Column(
                  children: [
                    // Поле ввода артикулов внутри контента (если нужно)
                    // Или можно заменить FilterRowWidet на этот блок
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              maxLines: 1, // Уменьшил до 1 для компактности в таблице
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: "Вставьте артикулы...",
                                fillColor: Colors.white,
                                filled: true,
                                isDense: true,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _handleSearch,
                            style: ElevatedButton.styleFrom(backgroundColor: mainBlue),
                            child: _isLoading 
                                ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                                : const Text("Поиск", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                    
                    // Список найденных товаров
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(borderRadius),
                          bottomRight: Radius.circular(borderRadius),
                        ),
                        child: _foundArticles.isEmpty
                            ? Center(child: Text(_isLoading ? "Ищем..." : "Введите артикулы"))
                            : ListView.builder(
                                itemExtent:containerHeight * 0.085,
                                itemCount: _foundArticles.length,
                                itemBuilder: (context, index) {
                                  final articleMap = _foundArticles[index];
                                  bool isSelected = widget.selectedIds.contains(articleMap['id']);
                                  return _buildRow(articleMap, isSelected, index);
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(Map<String, String> article, bool isSelected, int index) {

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double containerHeight = constraints.maxHeight;
        final double blurRadius = containerHeight * 0.1;
        final double spreadRadius = containerHeight * 0.05;

        TextStyle rowStyle = TextStyle(
      fontSize: containerHeight * 0.25,
      fontFamily: 'TT Days Sans',
      color: mainBlue,
    );
        return Container(
          decoration: BoxDecoration(
            color: addGreyLight,
            border: Border(
              bottom: BorderSide(color: Colors.grey.withOpacity(0.3)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: blurRadius,
                spreadRadius: spreadRadius,
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: Checkbox(
                  value: isSelected,
                  activeColor: mainBlue,
                  onChanged: (_) => widget.onArticleSelected(article),
                ),
              ),
              Expanded(
                flex: 2,
                child: Center(child: Text("${index + 1}", style: rowStyle)),
              ),
              // Теперь article['id'] содержит твой артикул
              Expanded(
                flex: 8,
                child: Center(
                  child: Text(
                    article['id'] ?? '—',
                    style: rowStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Expanded(
                flex: 30,
                child: Text(
                  article['product_name_ru'] ?? 'Без названия',
                  style: rowStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 8,
                child: Center(
                  child: Text(article['brand'] ?? '—', style: rowStyle),
                ),
              ),
              Expanded(
                flex: 10,
                child: Center(
                  child: Text(article['hs_code'] ?? '—', style: rowStyle),
                ),
              ),
              Expanded(
                flex: 6,
                child: Center(
                  child: Text("${article['last_price']} ¥", style: rowStyle),
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        );
      },
    );
  }
}
