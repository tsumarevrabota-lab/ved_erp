import 'package:flutter/material.dart';
import 'package:myapp/screens/excel_loading_screens/excel_loading_check_screen.dart';


class ExcelLoadingCheck extends StatelessWidget {
  const ExcelLoadingCheck({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Используем Material, чтобы InkWell мог рисовать эффекты
    return Material(
      color: Colors.transparent, // Чтобы не перекрывать оформление контейнера
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ExcelDataReviewScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15), // Закругление эффекта нажатия
        child: Container(
          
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.search, size: 150, color: Colors.black54),
              SizedBox(height: 5),
              Text(
                "Проверка корректности заполнения Базы Данных",
                style: TextStyle(
                  fontFamily: 'TT Days Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
