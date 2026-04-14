import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart'; 
import 'package:myapp/screens/calculating.dart';
import 'package:myapp/screens/counterparties.dart';
import 'package:myapp/screens/database.dart';
import 'package:myapp/screens/excel_loading_screens/excel_loadings.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/screens/settings.dart';
import 'package:myapp/screens/stats.dart';
import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/main_screen/auth_person.dart';
import 'package:myapp/main.dart'; // Импортируем, чтобы достать глобальный 'client'

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late List<Widget> _pages;
  int _selectedIndex = 0;

  Map<String, dynamic>? _managerData;
  bool _isLoading = true;

  // Инициализируем сервисы Appwrite
  late Account _account;
  late Databases _databases;

  @override
  void initState() {
    super.initState();
    
    // Подключаем сервисы к глобальному клиенту
    _account = Account(client);
    _databases = Databases(client);

    _loadManagerData();

    _pages = [
      HomePage(title: "Мои проекты", icon: Icons.home),
      DataBasePage(),
      const StatsPage(title: "Мои проекты", icon: Icons.work_outline),
      ExcelLoadingsPage(),
      const CalculatingPage(title: "Настройки системы", icon: Icons.settings_outlined),
      const CounterpartiesPage(title: "Настройки системы", icon: Icons.settings_outlined),
      const SettingsPage(title: "Настройки системы", icon: Icons.settings_outlined),
    ];
  }

  Future<void> _loadManagerData() async {
    try {
      // 1. Получаем текущего пользователя из сессии
      final user = await _account.get();
      
      // 2. Читаем документ из коллекции Managers по ID пользователя ($id в Appwrite)
      final doc = await _databases.getDocument(
        databaseId: '69dcd7a20000311af9c7', // Твой ID базы данных
        collectionId: 'Managers', // Твой ID коллекции (обычно маленькими буквами)
        documentId: user.$id,
      );

      if (mounted) {
        setState(() {
          _managerData = doc.data; // В Appwrite это просто .data
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Ошибка при загрузке данных менеджера (Appwrite): $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Весь твой UI (Scaffold, AppBar, Sidebar) остается без изменений, 
    // так как он завязан на _managerData и _selectedIndex
    return Scaffold(
      backgroundColor: mainGrey,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            height: 80,
            decoration: BoxDecoration(
              color: mainGrey,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(color: mainBlue),
                    child: Center(child: Image.asset('assets/images/log.png', fit: BoxFit.contain)),
                  ),
                ),
                Expanded(
                  flex: 5, 
                  child: _isLoading 
                    ? const Center(child: CircularProgressIndicator()) 
                    : AuthPerson(managerData: _managerData)
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // Твой Sidebar с SidebarButton остается прежним
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          mainBlue,
                          Color.lerp(mainBlue, Colors.black, 0.2)!,
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(child: CustomPaint(painter: TrianglePatternPainter())),
                        Column(
                          children: [
                            const SizedBox(height: 8),
                            SidebarButton(
                              icon: Icons.home,
                              label: "Главная",
                              isSelected: _selectedIndex == 0,
                              onTap: () => setState(() => _selectedIndex = 0),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.dataset,
                              label: "База Данных",
                              isSelected: _selectedIndex == 1,
                              onTap: () => setState(() => _selectedIndex = 1),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.query_stats,
                              label: "Статистика",
                              isSelected: _selectedIndex == 2,
                              onTap: () => setState(() => _selectedIndex = 2),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.file_upload,
                              label: "Загрузка Excel",
                              isSelected: _selectedIndex == 3,
                              onTap: () => setState(() => _selectedIndex = 3),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.calculate,
                              label: "Расчеты",
                              isSelected: _selectedIndex == 4,
                              onTap: () => setState(() => _selectedIndex = 4),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.work,
                              label: "Контрагенты",
                              isSelected: _selectedIndex == 5,
                              onTap: () => setState(() => _selectedIndex = 5),
                            ),
                            _buildDivider(),
                            SidebarButton(
                              icon: Icons.settings,
                              label: "Настройки",
                              isSelected: _selectedIndex == 6,
                              onTap: () => setState(() => _selectedIndex = 6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(flex: 5, child: _pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Вспомогательный метод для линий в сайдбаре, чтобы код был чище
  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
    );
  }
}

class TrianglePatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Настройки кисти: цвет белый с очень низкой прозрачностью
    final paint = Paint()
      ..color = Colors.white
          .withValues(alpha: 0.04) // Всего 4% непрозрачности
      ..style = PaintingStyle.fill;

    final path = Path();

    // --- Рисуем первый треугольник (снизу слева) ---
    path.moveTo(0, size.height * 0.7); // Стартовая точка на левом краю
    path.lineTo(size.width * 0.6, size.height); // Точка на нижнем краю
    path.lineTo(0, size.height); // Угол внизу слева
    path.close(); // Замыкаем треугольник
    canvas.drawPath(path, paint);

    // --- Рисуем второй, пересекающийся треугольник (снизу справа) ---
    path.reset(); // Сбрасываем путь
    path.moveTo(
      size.width,
      size.height * 0.8,
    ); // Стартовая точка на правом краю
    path.lineTo(size.width * 0.3, size.height); // Точка на нижнем краю
    path.lineTo(size.width, size.height); // Угол внизу справа
    path.close();
    canvas.drawPath(path, paint);

    // --- Добавим третий легкий акцент посередине ---
    paint.color = Colors.white.withValues(alpha: 0.02); // Еще прозрачнее
    path.reset();
    path.moveTo(size.width * 0.2, size.height);
    path.lineTo(size.width * 0.5, size.height * 0.85);
    path.lineTo(size.width * 0.8, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SidebarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected; // Главный флаг: активна кнопка или нет
  final VoidCallback onTap;

  const SidebarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          // Если true — рисуем рамку и легкий фон, если false — всё прозрачное
          color: isSelected
              ? selectedButton.withOpacity(0.5)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10), // Скругление углов
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.5)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 30,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
