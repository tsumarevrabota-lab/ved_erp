import 'package:flutter/material.dart';
import 'package:myapp/style/colors.dart'; // Твои цвета

class ExcelDataReviewScreen extends StatefulWidget {
  const ExcelDataReviewScreen({super.key});

  @override
  State<ExcelDataReviewScreen> createState() => _ExcelDataReviewScreenState();
}

class _ExcelDataReviewScreenState extends State<ExcelDataReviewScreen> {
  // Тут будут храниться выбранные фильтры
  String? selectedLot;
  String? selectedSupplier;
  
  // Метод для загрузки данных (замени на свой вызов БД)
  Future<List<Map<String, dynamic>>> fetchLatestSpecData() async {
    // Твоя логика: 
    // 1. Найти последнюю спецификацию в БД.
    // 2. Получить все строки, связанные с ней.
    // Пример структуры данных:
    return [
      {
        'article': 'A100', 'brand': 'Nike', 'tnved': '6403', 'supplier': 'LLC Sport',
        'nameRu': 'Кроссовки', 'nameEn': 'Sneakers', 'date': '2024-05-20',
        'lot': 'LOT-001', 'price': 50.0, 'qty': 100, 'sum': 5000.0, 'spec': '№5 от 10.05.2024'
      },
      // ... еще данные
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Проверка внесенных данных", style: TextStyle(color: Colors.white)),
        backgroundColor: mainBlue,
      ),
      body: Column(
        children: [
          _buildFilterPanel(),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchLatestSpecData(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Данные не найдены"));
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: MaterialStateProperty.all(mainGrey.withOpacity(0.5)),
                      columnSpacing: 20,
                      columns: const [
                        DataColumn(label: Text('Артикул', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Бренд')),
                        DataColumn(label: Text('ТН ВЭД')),
                        DataColumn(label: Text('Поставщик')),
                        DataColumn(label: Text('Название (RU)')),
                        DataColumn(label: Text('Название (EN)')),
                        DataColumn(label: Text('Дата внес.')),
                        DataColumn(label: Text('LOT')),
                        DataColumn(label: Text('Цена')),
                        DataColumn(label: Text('Кол-во')),
                        DataColumn(label: Text('Сумма')),
                        DataColumn(label: Text('Спецификация')),
                      ],
                      rows: snapshot.data!.map((item) {
                        return DataRow(cells: [
                          DataCell(Text(item['article'], style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text(item['brand'])),
                          DataCell(Text(item['tnved'])),
                          DataCell(Text(item['supplier'])),
                          DataCell(Text(item['nameRu'])),
                          DataCell(Text(item['nameEn'])),
                          DataCell(Text(item['date'])),
                          DataCell(Text(item['lot'])),
                          DataCell(Text(item['price'].toString())),
                          DataCell(Text(item['qty'].toString())),
                          DataCell(Text(item['sum'].toString())),
                          DataCell(Text(item['spec'], style: const TextStyle(color: Colors.blue))),
                        ]);
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Панель фильтров
  Widget _buildFilterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt, color: mainBlue),
          const SizedBox(width: 10),
          _dropDownFilter("Лот", ["LOT-001", "LOT-002"], selectedLot, (v) => setState(() => selectedLot = v)),
          const SizedBox(width: 15),
          _dropDownFilter("Поставщик", ["Vendor A", "Vendor B"], selectedSupplier, (v) => setState(() => selectedSupplier = v)),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: () => setState(() {}), // Обновить данные
            icon: const Icon(Icons.refresh),
            label: const Text("Обновить"),
            style: ElevatedButton.styleFrom(backgroundColor: mainBlue, foregroundColor: Colors.white),
          )
        ],
      ),
    );
  }

  Widget _dropDownFilter(String hint, List<String> items, String? selected, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(hint),
          value: selected,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}