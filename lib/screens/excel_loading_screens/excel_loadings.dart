import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_boxes.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_check.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_cloud.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_history.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_notes.dart';

class ExcelLoadingsPage extends StatefulWidget {
  const ExcelLoadingsPage({super.key});

  @override
  State<ExcelLoadingsPage> createState() => _ExcelLoadingsPageState();
}

class _ExcelLoadingsPageState extends State<ExcelLoadingsPage> {
  List<Map<String, dynamic>> historyRecords = [];

  void _handleNewFile(Map<String, dynamic> newFile) {
    setState(() {
      historyRecords.insert(0, newFile); // Добавляем в начало списка
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20),

          Expanded(
            flex: 1,
            child: Text(
              "Загрузка EXCEL",
              style: TextStyle(
                fontFamily: 'TT Days Sans',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: mainBlue,
              ),
            ),
          ),

          SizedBox(height: 20),

          // Карточка загрузки
          Expanded(
            flex: 7,
            child: Row(
              children: [
                Expanded(child: ExcelCloudDecoration()),

                SizedBox(width: 30),

                Expanded(child: ExcelBoxesDecoration()),
              ],
            ),
          ),

          SizedBox(height: 20),

          Expanded(
            flex: 1,
            child: Text(
              "Недавние загрузки",
              style: TextStyle(
                fontFamily: 'TT Days Sans',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainBlue,
              ),
            ),
          ),

          SizedBox(height: 20),

          Expanded(
            flex: 7,
            child: Row(
              children: [
                Expanded(flex: 5, child: ExcelLoadingHistory()),

                SizedBox(width: 30),

                Expanded(flex: 3, child: ExcelLoadingCheck()),
              ],
            ),
          ),

          SizedBox(height: 50),

          Expanded(flex: 5, child: ExcelLoadingNotes()),

          SizedBox(height: 30),
        ],
      ),
    );
  }
}
