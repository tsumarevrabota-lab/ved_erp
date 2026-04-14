import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:myapp/main.dart'; // Чтобы достать глобальный client

class AuthService {
  late final Account _account;
  late final Databases _db;

  // Замени на свои реальные ID из консоли
  final String databaseId = '69dcd7a20000311af9c7'; 
  final String managersCollectionId = 'managers';
  final String settingsCollectionId = 'settings';

  AuthService() {
    _account = Account(client);
    _db = Databases(client);
  }

  // Главный метод: Вход или Регистрация
  Future<String?> handleAuth({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? role,
    String? inviteCode,
    required bool isLogin,
  }) async {
    try {
      if (isLogin) {
        // --- ВХОД (Создание сессии) ---
        await _account.createEmailPasswordSession(
          email: email, 
          password: password,
        );
        return null;
      } else {
        // --- РЕГИСТРАЦИЯ ---
        
        // 1. Проверка инвайт-кода
        final settingsDoc = await _db.getDocument(
          databaseId: databaseId,
          collectionId: settingsCollectionId,
          documentId: '69ddf314001baa3a8671',
        );

        if (inviteCode != settingsDoc.data['invite_code']) {
          return "Неверный инвайт-код";
        }

        // 2. Создание аккаунта пользователя (ID генерируем уникальный)
        final user = await _account.create(
          userId: ID.unique(),
          email: email,
          password: password,
          name: '$firstName $lastName',
        );

        // 3. Сразу создаем сессию, чтобы пользователь вошел
        await _account.createEmailPasswordSession(
          email: email, 
          password: password,
        );

        // 4. Сохранение данных профиля в коллекцию Managers
        // Используем user.$id, чтобы ID документа в базе совпадал с ID в Auth
        await _db.createDocument(
          databaseId: databaseId,
          collectionId: managersCollectionId,
          documentId: user.$id, 
          data: {
            'firstName': firstName,
            'lastName': lastName,
            'email': email,
            'role': role,
            'photoUrl': '',
            'createdAt': DateTime.now().toIso8601String(), // Appwrite любит ISO строки
          },
        );
        return null;
      }
    } on AppwriteException catch (e) {
      return _handleAppwriteError(e);
    } catch (e) {
      return e.toString();
    }
  }

  // Сброс пароля с предварительной проверкой инвайт-кода
  Future<String?> resetPasswordWithInviteCheck({
    required String email,
    required String enteredInviteCode,
  }) async {
    try {
      // 1. Проверяем инвайт-код
      final settingsDoc = await _db.getDocument(
        databaseId: databaseId,
        collectionId: settingsCollectionId,
        documentId: '69ddf314001baa3a8671',
      );

      if (enteredInviteCode != settingsDoc.data['invite_code']) {
        return "Неверный инвайт-код. Сброс пароля запрещен.";
      }

      // 2. Отправка письма для восстановления (recovery)
      // В Appwrite нужно указать URL страницы в приложении, куда вернется юзер
      await _account.createRecovery(
        email: email,
        url: 'https://yourapp.com/reset-password', // Нужно настроить в консоли Appwrite
      );
      
      return null;
    } on AppwriteException catch (e) {
      return _handleAppwriteError(e);
    } catch (e) {
      return "Ошибка: ${e.toString()}";
    }
  }

  // Обработка ошибок Appwrite
  String _handleAppwriteError(AppwriteException e) {
    switch (e.code) {
      case 401: return 'Неверный логин или пароль';
      case 404: return 'Пользователь не найден';
      case 409: return 'Эта почта уже занята';
      case 400: return 'Некорректные данные или слабый пароль';
      default: return e.message ?? 'Произошла ошибка на сервере';
    }
  }

  // Метод для выхода
  Future<void> logout() async {
    await _account.deleteSession(sessionId: 'current');
  }
}