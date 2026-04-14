import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvatarService {
  final ImagePicker _picker = ImagePicker();

  // Сохраняем путь к фото локально
  Future<String?> pickAndSaveAvatarLocal() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        imageQuality: 80,
      );

      if (image == null) return null;

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('local_avatar_path', image.path);

      return image.path; // Возвращаем путь для мгновенного обновления
    } catch (e) {
      return null;
    }
  }

  // Загружаем путь при старте
  Future<String?> getLocalAvatarPath() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('local_avatar_path');
  }
}