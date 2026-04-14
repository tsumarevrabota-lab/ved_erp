import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:myapp/main.dart'; // Путь к твоему глобальному client

class AddLotDialog extends StatefulWidget {
  final Function(String lotNumber, String managerName) onConfirm;

  const AddLotDialog({super.key, required this.onConfirm});

  @override
  State<AddLotDialog> createState() => _AddLotDialogState();
}

class _AddLotDialogState extends State<AddLotDialog> {
  final TextEditingController _lotController = TextEditingController();
  String? _selectedManager;
  
  // Создаем экземпляр базы данных
  late final Databases _databases;

  @override
  void initState() {
    super.initState();
    _databases = Databases(client);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Данные лота"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _lotController,
            decoration: const InputDecoration(
              labelText: "Номер Lot",
              hintText: "Например, 25",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 20),

          // Заменяем StreamBuilder на FutureBuilder
          FutureBuilder(
            future: _databases.listDocuments(
              databaseId: '69dcd7a20000311af9c7', // Твой ID базы
              collectionId: 'Managers',          // Твой ID коллекции
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Ошибка доступа: ${snapshot.error}');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              // В Appwrite данные лежат в snapshot.data.documents
              var managerItems = snapshot.data!.documents.map((doc) {
                final data = doc.data;
                
                // Склеиваем имя и фамилию, если они есть
                String displayName = (data['firstName'] != null || data['lastName'] != null)
                    ? '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim()
                    : doc.$id; // Если пусто, используем ID документа

                return DropdownMenuItem<String>(
                  value: doc.$id, // В Appwrite ID документа доступен через .$id
                  child: Text(displayName),
                );
              }).toList();

              if (managerItems.isEmpty) {
                return const Text("Список менеджеров пуст");
              }

              return DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Выберите менеджера",
                  border: OutlineInputBorder(),
                ),
                value: _selectedManager,
                items: managerItems,
                onChanged: (value) {
                  setState(() {
                    _selectedManager = value;
                  });
                },
              );
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Отмена", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: (_selectedManager != null && _lotController.text.trim().isNotEmpty)
              ? () {
                  widget.onConfirm(
                    _lotController.text.trim(),
                    _selectedManager!,
                  );
                }
              : null,
          child: const Text("Подтвердить"),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _lotController.dispose();
    super.dispose();
  }
}