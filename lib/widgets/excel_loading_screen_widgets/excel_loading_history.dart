import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models; // Чтобы избежать конфликтов имен
import 'package:flutter/material.dart';
import 'package:myapp/main.dart'; // Предполагаем, что здесь ваш 'client'
import 'package:myapp/screens/excel_loading_screens/full_history_screen.dart';
import 'package:myapp/style/colors.dart';

class ExcelLoadingHistory extends StatefulWidget {
  const ExcelLoadingHistory({super.key});

  @override
  State<ExcelLoadingHistory> createState() => _ExcelLoadingHistoryState();
}

class _ExcelLoadingHistoryState extends State<ExcelLoadingHistory> {
  late Databases databases;
  late Realtime realtime;
  RealtimeSubscription? subscription;
  List<models.Document> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    databases = Databases(client);
    realtime = Realtime(client);
    _loadInitialData();
    _subscribeToChanges();
  }

  // Первичная загрузка последних 5 записей
  Future<void> _loadInitialData() async {
    try {
      final result = await databases.listDocuments(
        databaseId: '69dcd7a20000311af9c7',
        collectionId: 'upload_history',
        queries: [
          Query.orderDesc('timestamp'),
          Query.limit(5),
        ],
      );
      if (mounted) {
        setState(() {
          _items = result.documents;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Ошибка загрузки данных Appwrite: $e");
    }
  }

  // Подписка на обновления в реальном времени
  void _subscribeToChanges() {
    subscription = realtime.subscribe([
      'databases.your_database_id.collections.upload_history.documents'
    ]);

    subscription!.stream.listen((event) {
      // При любом изменении в коллекции переподгружаем топ-5
      // Это самый надежный способ сохранить порядок и лимит
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    subscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Column(
          children: [
            // Шапка таблицы (Дата, Имя файла, Размер)
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                ),
                child: const Row(
                  children: [
                    SizedBox(width: 15),
                    Expanded(flex: 2, child: HeaderText("Дата")),
                    Expanded(flex: 2, child: HeaderText("Имя файла")),
                    Expanded(flex: 2, child: HeaderText("Размер")),
                  ],
                ),
              ),
            ),

            // Список данных
            Expanded(
              flex: 3,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? const Center(
                          child: Text(
                            'Здесь появится история ваших загрузок',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index].data;
                            return HistoryRow(item: item);
                          },
                        ),
            ),

            // Кнопка "Смотреть все"
            Expanded(
              flex: 1,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FullLoadingHistoryScreen(),
                    ),
                  );
                },
                child: Text(
                  "Смотреть все >",
                  style: TextStyle(
                    color: mainBlue,
                    fontFamily: 'TT Days Sans',
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Вспомогательный виджет для строк
class HistoryRow extends StatelessWidget {
  final Map<String, dynamic> item;
  const HistoryRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 15),
          Expanded(
            flex: 2,
            child: Text(item['date'] ?? '---', style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(Icons.table_chart, color: Colors.green[700], size: 18),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item['name'] ?? 'файл',
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(item['size'] ?? '0 KB', style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class HeaderText extends StatelessWidget {
  final String text;
  const HeaderText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'TT Days Sans',
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.black54,
      ),
    );
  }
}