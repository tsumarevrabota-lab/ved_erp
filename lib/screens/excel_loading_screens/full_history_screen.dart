import 'package:flutter/material.dart';
import 'package:myapp/main.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart'; // Для доступа к классу Document

class FullLoadingHistoryScreen extends StatefulWidget {
  const FullLoadingHistoryScreen({super.key});

  @override
  State<FullLoadingHistoryScreen> createState() =>
      _FullLoadingHistoryScreenState();
}

class _FullLoadingHistoryScreenState extends State<FullLoadingHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Document> _records = []; // Тип изменен с DocumentSnapshot на Document
  bool _isLoading = false;
  bool _hasMore = true;
  String? _lastDocumentId; // В Appwrite для курсора используем ID последнего документа
  static const int _limit = 20;

  // Инициализируем сервисы (предполагаем, что клиент настроен глобально)
  late Databases _databases;
  final String databaseId = '69dcd7a20000311af9c7'; 
  final String collectionId = 'upload_history';

  @override
  void initState() {
    super.initState();
    _databases = Databases(client); 
    
    _fetchRecords(); 
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _fetchRecords();
      }
    });
  }

  Future<void> _fetchRecords() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      List<String> queries = [
        Query.orderDesc('timestamp'), // Сортировка по времени
        Query.limit(_limit),          // Лимит
      ];

      // Если есть ID последнего документа, начинаем после него
      if (_lastDocumentId != null) {
        queries.add(Query.cursorAfter(_lastDocumentId!));
      }

      final response = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionId,
        queries: queries,
      );

      if (response.documents.length < _limit) {
        _hasMore = false; 
      }

      if (response.documents.isNotEmpty) {
        _lastDocumentId = response.documents.last.$id; // Сохраняем ID для следующей пачки
        setState(() {
          _records.addAll(response.documents);
        });
      }
    } catch (e) {
      debugPrint("Ошибка загрузки истории: $e");
      // Можно добавить вывод Snackbar для пользователя
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Полная история загрузок"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      backgroundColor: Colors.grey[50],
      body: _records.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: _records.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _records.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final item = _records[index].data; // В Appwrite данные в поле .data

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.table_chart, color: Colors.green[700]),
                    title: Text(
                      item['name'] ?? 'Без имени',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      "${item['date'] ?? ''} • ${item['size'] ?? ''}",
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 16),
                  ),
                );
              },
            ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}