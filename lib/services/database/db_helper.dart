import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:myapp/models/products.dart';
import 'package:myapp/main.dart'; // Путь к твоему глобальному client

class DbHelper {
  late final Databases _db;

  // Твои ID из консоли Appwrite
  final String databaseId = '69dcd7a20000311af9c7';
  final String productsCol = 'products';
  final String ordersCol = 'orders';
  final String orderItemsCol = 'order_items'; // Создай эту коллекцию отдельно

  DbHelper() {
    _db = Databases(client);
  }

  /// Получение товаров по списку артикулов
  Future<Map<String, ProductModel>> getProductsByList(List<String> articles) async {
    if (articles.isEmpty) return {};

    Map<String, ProductModel> results = {};
    
    // В Appwrite лимит listDocuments обычно 100, а не 30
    for (var i = 0; i < articles.length; i += 100) {
      var chunk = articles.sublist(
        i,
        i + 100 > articles.length ? articles.length : i + 100,
      );

      final response = await _db.listDocuments(
        databaseId: databaseId,
        collectionId: productsCol,
        queries: [
          Query.equal('\$id', chunk), // Поиск по массиву ID
        ],
      );

      for (var doc in response.documents) {
        results[doc.$id] = ProductModel.fromAppwrite(doc.data);
      }
    }
    return results;
  }

  /// Сохранение спецификации из Excel
  Future<void> saveExcelSpecData({
    required String lot,
    required List<Map<String, dynamic>> excelRows,
    required Map<String, ProductModel> dbCache,
    required String supplier,
    required int specNUm,
    required DateTime date,
    required double totalSum,
  }) async {
    print("--- Начинаем сохранение в Appwrite ---");

    // 1. Создаем или обновляем основной документ заказа (Lot)
    await _upsertDocument(
      ordersCol, 
      lot, 
      {
        'supplier': supplier,
        'spec_num': specNUm,
        'date': date.toIso8601String(),
        'total_sum': totalSum,
        'last_updated': DateTime.now().toIso8601String(),
      }
    );

    // 2. Подготавливаем параллельные запросы для позиций заказа и товаров
    List<Future> operations = [];

    for (var rowData in excelRows) {
      String artStr = rowData['article'];
      ProductModel excelProd = rowData['productModel'];
      Map<String, dynamic> orderData = rowData['orderData'];

      // Связываем айтем с заказом через ID (так как нет вложенных коллекций)
      orderData['orderId'] = lot;

      // Операция: Сохранение позиции заказа (ID делаем составным: LOT_ARTICLE)
      operations.add(_upsertDocument(orderItemsCol, '${lot}_$artStr', orderData));

      // Операция: Обновление данных о самом товаре (если есть изменения)
      ProductModel? cached = dbCache[artStr];
      if (cached == null || cached.getChanges(excelProd).isNotEmpty) {
        operations.add(_upsertDocument(productsCol, artStr, excelProd.toAppwrite()));
      }

      // Чтобы не перегрузить сетевой канал, выполняем пачками по 25 штук
      if (operations.length >= 25) {
        await Future.wait(operations);
        operations.clear();
      }
    }

    // Дожидаемся остатки
    if (operations.isNotEmpty) {
      await Future.wait(operations);
    }
    print("--- Данные успешно обновлены ---");
  }

  /// Вспомогательный метод: Обновить если есть, создать если нет (Аналог merge: true)
  Future<void> _upsertDocument(String collectionId, String docId, Map<String, dynamic> data) async {
    try {
      await _db.updateDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: docId,
        data: data,
      );
    } on AppwriteException catch (e) {
      if (e.code == 404) { // Если документ не найден — создаем
        await _db.createDocument(
          databaseId: databaseId,
          collectionId: collectionId,
          documentId: docId,
          data: data,
        );
      } else {
        rethrow;
      }
    }
  }


  Future<void> savePackingListData({
    required List<Map<String, dynamic>> excelRows,
    required Map<String, ProductModel> dbCache,
  }) async {
    print("🚀 Начинаем обновление Packing List в Appwrite");
    
    List<Future> operations = [];
    int updatedCount = 0;

    for (var row in excelRows) {
      final String art = row['article'];
      final ProductModel excelModel = row['productModel'];
      final ProductModel? dbModel = dbCache[art];

      // В твоем исходном коде была проверка: если товара нет в базе, пропускаем.
      // Сохраняем эту логику.
      if (dbModel == null) {
        print("[$art]: Пропуск, так как товара нет в базе");
        continue;
      }

      // Добавляем операцию обновления данных товара
      // Используем метод _upsertDocument, который мы написали выше
      operations.add(
        _upsertDocument(
          productsCol, 
          art, 
          excelModel.toAppwrite()
        ).then((_) => updatedCount++)
      );

      // Ограничиваем пачку параллельных запросов, чтобы не забить пул соединений
      if (operations.length >= 25) {
        await Future.wait(operations);
        operations.clear();
      }
    }

    // Дожидаемся завершения последних операций
    if (operations.isNotEmpty) {
      await Future.wait(operations);
    }

    print("✅ Успешно обновлено $updatedCount товаров в реестре");
  }
}
