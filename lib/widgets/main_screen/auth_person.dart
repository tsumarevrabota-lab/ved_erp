import 'dart:convert';
import 'dart:typed_data';
import 'package:appwrite/appwrite.dart'; // Импорт Appwrite
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/main.dart'; // Предполагаем, что здесь инициализирован client
import 'package:myapp/style/colors.dart';

class AuthPerson extends StatefulWidget {
  final Map<String, dynamic>? managerData;

  const AuthPerson({super.key, required this.managerData});

  @override
  State<AuthPerson> createState() => _AuthPersonState();
}

class _AuthPersonState extends State<AuthPerson> {
  String? _localImagePath;
  final ImagePicker _picker = ImagePicker();
  
  // Инициализируем сервисы Appwrite
  late Account account;
  late Databases databases;

  @override
  void initState() {
    super.initState();
    account = Account(client);
    databases = Databases(client);
    _loadLocalImage();
  }

  Future<void> _loadLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _localImagePath = prefs.getString('local_avatar_path');
      });
    }
  }

  Future<void> _pickAndSaveImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 150,
        imageQuality: 60,
      );

      if (image != null) {
        final Uint8List bytes = await image.readAsBytes();
        String base64Image = base64Encode(bytes);

        // В Appwrite для получения ID текущего пользователя используем account.get()
        final user = await account.get();
        final String uid = user.$id;

        // 4. Сохраняем в Appwrite Databases
        await databases.updateDocument(
          databaseId: '69dcd7a20000311af9c7',
          collectionId: 'managers',
          documentId: uid,
          data: {'photoUrl': base64Image},
        );

        // 5. Локальное сохранение
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('local_avatar_path', base64Image);

        if (mounted) {
          setState(() {
            _localImagePath = base64Image;
          });
        }
        debugPrint("Фото успешно обновлено в Appwrite и локально");
      }
    } catch (e) {
      debugPrint("Ошибка при сохранении фото: $e");
    }
  }

  ImageProvider _getAvatarImage(String? photoData) {
    if (photoData == null || photoData.isEmpty) {
      return const AssetImage('assets/default_avatar.png') as ImageProvider;
    }

    if (photoData.startsWith('http')) {
      return NetworkImage(photoData);
    }

    try {
      return MemoryImage(base64Decode(photoData));
    } catch (e) {
      return const AssetImage('assets/default_avatar.png') as ImageProvider;
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double scale = screenWidth / 1920;
    if (scale < 0.8) scale = 0.8;

    final double avatarRadius = 22 * scale;

    return Container(
      color: mainGrey,
      padding: EdgeInsets.symmetric(horizontal: 40 * scale),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Spacer(),
          PopupMenuButton<int>(
            offset: const Offset(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tooltip: "Меню профиля",
            onSelected: (value) async {
              if (value == 1) {
                await _pickAndSaveImage();
              } else if (value == 0) {
                // Выход из аккаунта Appwrite
                await account.deleteSession(sessionId: 'current');
                // Здесь обычно следует навигация на экран логина
              }
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${widget.managerData?['firstName'] ?? ''} ${widget.managerData?['lastName'] ?? ''}",
                    style: TextStyle(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(width: 15 * scale),
                  CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: mainBlue.withOpacity(0.1),
                    backgroundImage: _localImagePath != null
                        ? MemoryImage(base64Decode(_localImagePath!))
                        : (widget.managerData?['photoUrl'] != null &&
                                widget.managerData!['photoUrl'].isNotEmpty)
                            ? _getAvatarImage(widget.managerData!['photoUrl'])
                            : null,
                    child: (_localImagePath == null &&
                            (widget.managerData?['photoUrl'] == null ||
                                widget.managerData!['photoUrl'].isEmpty))
                        ? Icon(
                            Icons.person,
                            color: mainBlue,
                            size: avatarRadius * 1.2,
                          )
                        : null,
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    Icon(Icons.photo_camera_outlined, color: mainBlue, size: 20 * scale),
                    SizedBox(width: 12 * scale),
                    Text("Изменить фото", style: TextStyle(fontSize: 14 * scale)),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.redAccent, size: 20 * scale),
                    SizedBox(width: 12 * scale),
                    Text("Выйти", style: TextStyle(fontSize: 14 * scale)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}