import 'package:flutter/material.dart';
import 'package:myapp/style/colors.dart';

class CounterpartiesPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const CounterpartiesPage({
    super.key, 
    this.title = "Раздел в разработке", 
    this.icon = Icons.hourglass_empty_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Растягиваем на всё доступное пространство
      width: double.infinity,
      height: double.infinity,
      color: mainGrey, // Твой системный серый фон
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.black12, // Очень бледный цвет для эстетики
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.black26,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}