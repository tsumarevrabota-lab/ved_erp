import 'package:flutter/material.dart';
import 'package:myapp/dialogs/new_spec_adding.dart';
import 'package:myapp/services/excel/excel_spec_service.dart';

class HomePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final ExcelService excelService = ExcelService();

  HomePage({
    super.key,
    this.title = "Раздел в разработке",
    this.icon = Icons.hourglass_empty_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Text("Кнопка");
  }
}

class UploadPage extends StatelessWidget {
  const UploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ВЭД Система: V3 (ПРОВЕРКА)')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.upload_file, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
