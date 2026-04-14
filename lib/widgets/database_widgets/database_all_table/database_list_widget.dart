import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:myapp/main.dart'; // Доступ к глобальному клиенту Appwrite
import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/database_widgets/filter_row_widget.dart';
import 'package:myapp/widgets/database_widgets/table_header_row_widget.dart';

class DatabaseListWidget extends StatefulWidget {
  final ValueChanged<Map<String, String>> onArticleSelected;
  final List<String> selectedIds;

  const DatabaseListWidget({
    super.key,
    required this.onArticleSelected,
    required this.selectedIds,
  });

  @override
  State<DatabaseListWidget> createState() => _DatabaseListWidgetState();
}

class _DatabaseListWidgetState extends State<DatabaseListWidget> {
  final ScrollController _scrollController = ScrollController();
  late final Databases _databases;
  
  List<Map<String, String>> _articles = [];
  bool _isLoading = false;
  bool _hasMore = true;
  
  // Параметры для Appwrite
  final String databaseId = '69dcd7a20000311af9c7';
  final String productsCol = 'products';
  int _currentOffset = 0;
  final int _limit = 25; // Увеличил лимит для более плавной прокрутки

  @override
  void initState() {
    super.initState();
    _databases = Databases(client);
    _loadMoreData();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMoreData();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreData() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final response = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: productsCol,
        queries: [
          Query.limit(_limit),
          Query.offset(_currentOffset),
          Query.orderAsc('\$id'), // Аналог orderBy(documentId)
        ],
      );

      final docs = response.documents;

      if (docs.length < _limit) {
        _hasMore = false;
      }

      if (docs.isNotEmpty) {
        final newArticles = docs.map((doc) {
          final data = doc.data;
          // Собираем мапу, экранируя системный ID
          Map<String, String> map = {'id': doc.$id};
          data.forEach((key, value) {
            if (value != null) {
              map[key] = value.toString();
            }
          });
          return map;
        }).toList();

        setState(() {
          _articles.addAll(newArticles);
          _currentOffset += _limit;
        });
      }
    } catch (e) {
      debugPrint("Ошибка загрузки Appwrite: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_articles.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double containerHeight = constraints.maxHeight;
        final double borderRadius = containerHeight * 0.01;
        final double blurRadius = containerHeight * 0.01;
        final double spreadRadius = containerHeight * 0.005;

        return Column(
          children: [
            const Expanded(flex: 1, child: FilterRowWidet()),
            const Expanded(flex: 1, child: TableHeaderRowWidget()),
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
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(borderRadius),
                    bottomRight: Radius.circular(borderRadius),
                  ),
                  child: ListView.builder(
                    controller: _scrollController,
                    itemExtent: containerHeight * 0.085,
                    itemCount: _articles.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _articles.length) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      final article = _articles[index];
                      bool isSelected = widget.selectedIds.contains(article['id']);
                      return _buildRow(article, isSelected, index);
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(Map<String, String> article, bool isSelected, int index) {
    Widget rowSpacer = const Expanded(flex: 1, child: SizedBox());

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
              bottom: BorderSide(
                color: index != (_articles.length - 1)
                    ? Colors.grey.withOpacity(0.3)
                    : Colors.transparent,
              ),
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
              const Expanded(flex: 1, child: SizedBox()),
              // Чекбокс
              Expanded(
                flex: 1,
                child: InkWell(
                  onTap: () => widget.onArticleSelected(article),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? mainBlue : Colors.transparent,
                          border: Border.all(color: mainBlue, width: 1.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 14)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              const Expanded(flex: 1, child: SizedBox()),
              Expanded(
                flex: 2,
                child: Center(child: Text("${index + 1}", style: rowStyle)),
              ),
              rowSpacer,
              Expanded(
                flex: 6,
                child: Center(
                  child: Text(
                    article['id'] ?? 'N/A',
                    style: rowStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              rowSpacer,
              Expanded(
                flex: 40,
                child: Center(
                  child: Text(
                    article['product_name_ru'] ?? '',
                    style: rowStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              rowSpacer,
              Expanded(
                flex: 8,
                child: Center(
                  child: Text(
                    article['brand'] ?? '',
                    style: rowStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              rowSpacer,
              Expanded(
                flex: 10,
                child: Center(child: Text(article['hs_code'] ?? '', style: rowStyle)),
              ),
              rowSpacer,
              Expanded(
                flex: 4,
                child: Center(
                  child: Text(
                    "${article['last_price'] ?? '0'} ¥",
                    style: rowStyle,
                  ),
                ),
              ),
              const Expanded(flex: 1, child: SizedBox()),
            ],
          ),
        );
      },
    );
  }
}