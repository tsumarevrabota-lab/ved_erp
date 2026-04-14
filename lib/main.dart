import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:myapp/screens/main_screen.dart';
import 'package:myapp/screens/auth_screen.dart';
import 'package:myapp/config/environment.dart';

Client client = Client();
Account? account;

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация Appwrite
  client
      .setEndpoint(Environment.appwritePublicEndpoint)
      .setProject(Environment.appwriteProjectId)
      .setSelfSigned(status: true);

  account = Account(client);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Вместо StreamBuilder используем FutureBuilder для проверки сессии
  late Future<bool> _checkAuth;

  @override
  void initState() {
    super.initState();
    _checkAuth = _isLoggedIn();
  }

  // Функция проверки: залогинен ли пользователь?
  Future<bool> _isLoggedIn() async {
    try {
      await account!.get(); // Пытаемся получить данные текущего юзера
      return true;
    } catch (e) {
      return false; // Если ошибка — значит сессии нет
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: FutureBuilder<bool>(
        future: _checkAuth,
        builder: (context, snapshot) {
          // Пока проверяем сессию — показываем индикатор загрузки
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Если залогинен — идем в MainPage, если нет — на экран входа
          if (snapshot.data == true) {
            return const MainPage();
          } else {
            return const AuthScreen();
          }
        },
      ),
    );
  }
}

class UploadPage extends StatelessWidget {
  const UploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ERP Система: Appwrite V1')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_done_outlined, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              "Сервер подключен",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text("Endpoint: https://erp.truenergy.by/v1"),
          ],
        ),
      ),
    );
  }
}
