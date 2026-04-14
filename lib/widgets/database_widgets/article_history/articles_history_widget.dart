import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:myapp/main.dart'; // Доступ к глобальному клиенту
import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/database_widgets/articles_history_header_row_widget.dart';
import 'package:myapp/widgets/database_widgets/filter_row_widget.dart';

class ArticleHistoryWidget extends StatefulWidget {
  const ArticleHistoryWidget({super.key});

  @override
  State<ArticleHistoryWidget> createState() => _ArticleHistoryWidgetState();
}

class _ArticleHistoryWidgetState extends State<ArticleHistoryWidget> {
  final TextEditingController _searchController = TextEditingController();
  late final Databases _databases;

  // ID из твоей консоли Appwrite
  final String databaseId = '69dcd7a20000311af9c7';
  final String orderItemsCol = 'order_items';

  List<models.Document> _orders = [];
  bool _isLoading = false;
  bool _hasMore = true;
  String _currentSearchArticle = "";
  
  // Для пагинации в Appwrite используется offset или после id
  int _currentOffset = 0;
  final int _limit = 25;

  @override
  void initState() {
    super.initState();
    _databases = Databases(client);
  }

  Future<void> _startNewSearch() async {
    final article = _searchController.text.trim();
    if (article.isEmpty) return;

    setState(() {
      _orders = [];
      _currentOffset = 0;
      _hasMore = true;
      _currentSearchArticle = article;
    });

    await _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    if (!_hasMore || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      print("Appwrite: Ищу историю по артикулу: '$_currentSearchArticle'");

      final result = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: orderItemsCol,
        queries: [
          Query.equal('article', _currentSearchArticle),
          Query.limit(_limit),
          Query.offset(_currentOffset),
          Query.orderDesc('\$createdAt'), // Сортировка по дате создания (новые сверху)
        ],
      );

      setState(() {
        _orders.addAll(result.documents);
        _currentOffset += _limit;
        
        // Если пришло меньше документов, чем лимит, значит данных больше нет
        if (result.documents.length < _limit) {
          _hasMore = false;
        }
      });

      print("Найдено записей: ${result.total}");
    } catch (e) {
      print("Ошибка Appwrite (History): $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ошибка загрузки истории: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double containerHeight = constraints.maxHeight;
        final double borderRadius = containerHeight * 0.01;

        return Container(
          decoration: BoxDecoration(
            color: addGreyLight,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(borderRadius),
              bottomRight: Radius.circular(borderRadius),
            ),
          ),
          child: Column(
            children: [
              const Expanded(flex: 1, child: FilterRowWidet()),
              const Expanded(flex: 1, child: ArticlesHistoryHeaderRowWidget()),

              // Поисковая строка
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: "Введите артикул (например, светильник ELEMENT)...",
                            fillColor: Colors.white,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onSubmitted: (_) => _startNewSearch(),
                        ),
                      ),
                      const SizedBox(width: 15),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _startNewSearch,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainBlue,
                          minimumSize: const Size(120, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("История", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),

              // Список результатов
              Expanded(
                flex: 8,
                child: _orders.isEmpty && !_isLoading
                    ? const Center(child: Text("История заказов не найдена"))
                    : NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200 &&
                              !_isLoading && _hasMore) {
                            _fetchOrders();
                          }
                          return true;
                        },
                        child: ListView.builder(
                          itemExtent: containerHeight * 0.085,
                          itemCount: _orders.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _orders.length) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            return _buildOrderRow(_orders[index].data, index);
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderRow(Map<String, dynamic> data, int index) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double containerHeight = constraints.maxHeight;
        TextStyle rowStyle = TextStyle(
          fontSize: containerHeight * 0.25,
          fontFamily: 'TT Days Sans',
          color: mainBlue,
        );

        return Container(
          height: 50,
          decoration: BoxDecoration(
            color: addGreyLight,
            border: Border(bottom: BorderSide(color: Colors.black.withOpacity(0.05))),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Row(
            children: [
              Expanded(flex: 1, child: Container()),
              Expanded(flex: 2, child: Text("${index + 1}", style: rowStyle)),
              Expanded(flex: 1, child: Container()),
              Expanded(flex: 6, child: Text("${data['orderId'] ?? '—'}", style: rowStyle)), // В Appwrite храним как orderId
              Expanded(flex: 1, child: Container()),
              Expanded(
                flex: 40,
                child: Text(
                  "${data['supplier_name'] ?? 'Нет данных'}",
                  style: rowStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(flex: 1, child: Container()),
              Expanded(flex: 8, child: Text("${data['brand'] ?? '—'}", style: rowStyle)),
              Expanded(flex: 1, child: Container()),
              Expanded(flex: 10, child: Text("${data['quantity'] ?? 0} шт", style: rowStyle)),
              Expanded(flex: 1, child: Container()),
              Expanded(
                flex: 4,
                child: Text(
                  "${data['price'] ?? 0} ¥",
                  style: rowStyle.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(flex: 1, child: Container()),
              Expanded(
                flex: 10,
                child: Text(
                  "${data['spec_date'] ?? '—'}",
                  style: rowStyle,
                ),
              ),
              Expanded(flex: 1, child: Container()),
            ],
          ),
        );
      },
    );
  }
}