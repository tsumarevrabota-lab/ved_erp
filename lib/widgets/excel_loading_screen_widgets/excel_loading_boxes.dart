import 'dart:typed_data';
import 'dart:ui';
import 'package:myapp/main.dart';
import 'package:appwrite/appwrite.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/services/excel/excel_packing_service.dart';
import 'package:myapp/style/colors.dart';
import 'package:myapp/widgets/excel_loading_screen_widgets/excel_loading_cloud.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:vector_math/vector_math_64.dart' show Vector4;

class ExcelBoxesDecoration extends StatefulWidget {
  const ExcelBoxesDecoration({super.key});

  @override
  State<ExcelBoxesDecoration> createState() => _ExcelBoxesDecorationState();
}

class _ExcelBoxesDecorationState extends State<ExcelBoxesDecoration> {
  final ExcelPackingService excelPackingService = ExcelPackingService();
  bool _isDragEntered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Задаем фиксированную ширину или убираем для растяжения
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
      child: Stack(
        children: [
          Column(
            children: [
              // Шапка карточки
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Text(
                  "Загрузка упковочного листа",
                  style: TextStyle(
                    fontFamily: 'TT Days Sans',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ),

              // Зона для Drag-and-Drop (пока просто серый блок)
              DropTarget(
                onDragDone: (detail) async {
                  if (detail.files.isNotEmpty) {
                    if (detail.files.isNotEmpty) {
                      final file = detail.files.first;
                      final bytes = await file.readAsBytes();
                      print("Файл принят: ${file.name}, путь: ${file.path}");

                      _processFile(file.name, await file.length(), bytes);
                    }
                  }
                },
                onDragEntered: (detail) {
                  setState(() => _isDragEntered = true);
                },
                onDragExited: (detail) {
                  setState(() => _isDragEntered = false);
                },
                child: Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(15),
                    child: Stack(
                      children: [
                        DottedBorder(
                          // Возвращаем структуру с options, как того требует твоя библиотека
                          options: RoundedRectDottedBorderOptions(
                            color: _isDragEntered
                                ? mainBlue.withOpacity(0.4)
                                : Colors
                                      .grey
                                      .shade400, // Интегрируем переменную сюда
                            strokeWidth: 2,
                            dashPattern: const [8, 4],
                            radius: const Radius.circular(10),
                            padding: const EdgeInsets.all(2),
                          ),
                          child: AnimatedContainer(
                            width: double.infinity,
                            height: double.infinity,
                            duration: const Duration(milliseconds: 200),
                            // Теперь использует переменную состояния для фона
                            decoration: BoxDecoration(
                              color: _isDragEntered
                                  ? mainBlue.withOpacity(0.4)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 50),

                                Text(
                                  "Перетащите файл сюда или нажмите для выбора",
                                  style: TextStyle(
                                    // Текст тоже слегка подсвечивается
                                    color: _isDragEntered
                                        ? mainBlue
                                        : Colors.grey,
                                    fontFamily: 'TT Days Sans',
                                  ),
                                ),

                                const SizedBox(height: 20),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: mainBlue,
                                    foregroundColor: Colors.white,
                                    fixedSize: const Size(200, 40),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () async {
                                    FilePickerResult? result = await FilePicker
                                        .platform
                                        .pickFiles(
                                          type: FileType.custom,
                                          allowedExtensions: ['xlsx', 'xls'],
                                        );

                                    if (result != null) {
                                      final file = result.files.first;

                                      print(
                                        "Файл выбран через кнопку: ${file.name}",
                                      );

                                      _processFile(
                                        file.name,
                                        file.size,
                                        file.bytes!,
                                      );
                                    }
                                    ;
                                  },
                                  child: const Center(
                                    child: Text(
                                      "Выбрать файл",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'TT Days Sans',
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -3,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 60,
                              height: 7,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: -5,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              ".xls .xlsx",
                              style: TextStyle(
                                color: Colors.black87,
                                fontFamily: 'TT Days Sans',
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            top: 66,
            left: 1, // Растягиваем от левого края...
            right: 0, // ...до правого края карточки
            child: Align(
              alignment: Alignment
                  .topCenter, // Теперь Align видит всю ширину и может отцентровать
              child: Container(width: 85, height: 7, color: Colors.white),
            ),
          ),

          Positioned(
            top: 40,
            left: 0, // Растягиваем от левого края...
            right: 0, // ...до правого края карточки
            child: Align(
              alignment: Alignment
                  .topCenter, // Теперь Align видит всю ширину и может отцентровать
              child: IgnorePointer(
                child: SizedBox(
                  height: 120,
                  width: 400, // Явно задаем высоту для расчета Stack
                  child: Column(
                    children: [
                      InventoryScene(width: 100),

                      // Линия
                      FadingLine(
                        height: 2,
                        width: 120,
                        color: Colors.black,
                        centerOpacity: 0.5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processFile(
    String name,
    int sizeInBytes,
    Uint8List fileBytes,
  ) async {
    // Инициализируем сервис баз данных Appwrite
    final databases = Databases(client);

    try {
      // 2. Укажи свои ID из консоли Appwrite
      const String databaseId = '69dcd7a20000311af9c7'; 
      const String collectionId = 'upload_history';

      // Создаем документ
      // ID.unique() генерирует уникальный идентификатор автоматически
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: ID.unique(),
        data: {
          'name': name,
          'size': "${(sizeInBytes / 1024).toStringAsFixed(2)} KB",
          'date': DateFormat('dd.MM.yyyy').format(DateTime.now()),
          // Appwrite сам проставит $createdAt, но если нужно кастомное поле:
          'timestamp': DateTime.now().toIso8601String(), 
          'type': 'packing_list',
          // 'id' в данных часто не нужен, так как есть системный $id, 
          // но если твоя логика требует дублирования:
        },
      );

      print("Данные успешно сохранены в Appwrite! ID: ${response.$id}");
    } catch (e) {
      print("Ошибка при записи в Appwrite: $e");
      return;
    }

    final mainContext = context;
    excelPackingService.readPackingList(mainContext, fileBytes);
  }
}

class InventoryScene extends StatelessWidget {
  final double width;

  const InventoryScene({Key? key, this.width = 400}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const double aspectRatio = 1.3;

    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRect(
          // Обрезаем всё, что выйдет за границы
          child: CustomPaint(painter: InventoryScenePainter()),
        ),
      ),
    );
  }
}

class InventoryScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Увеличиваем масштаб (делим на меньшее число, например 240 вместо 300)
    final double scale = size.width / 240;

    final Matrix4 matrix = Matrix4.identity()
      ..scale(scale)
      ..translate(-30.0, -10.0); // Сдвигаем всё влево на 30 и ВВЕРХ на 10

    const colorBrownLight = Color(0xFFD4A36A);
    const colorBrownDark = Color(0xFFB57F45);
    const colorBlueClip = Color(0xFF4A80C0);
    const colorLines = Color(0xFFD1D9E6);
    const colorCheck = Color(0xFF5C8A8A);

    // 1. ПЛАНШЕТКА
    _drawStyledPath(
      canvas: canvas,
      matrix: matrix,
      pathData:
          "M140 20 h100 a10 10 0 0 1 10 10 v150 a10 10 0 0 1 -10 10 h-100 a10 10 0 0 1 -10 -10 v-150 a10 10 0 0 1 10 -10 Z",
      fillColor: colorBrownLight,
      scale: scale,
    );

    // 2. БЕЛЫЙ ЛИСТ
    final sheetPath = parseSvgPathData(
      "M150 35 h80 v135 h-80 Z",
    ).transform(matrix.storage);
    canvas.drawPath(sheetPath, Paint()..color = Colors.white);

    // 3. СИНИЙ ЗАЖИМ
    _drawStyledPath(
      canvas: canvas,
      matrix: matrix,
      pathData: "M175 15 h30 v15 h-30 Z",
      fillColor: colorBlueClip,
      scale: scale,
    );

    // 4. ТЕКСТ-ПОЛОСКИ
    final linePaint = Paint()
      ..color = colorLines
      ..strokeWidth = 2 * scale
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 7; i++) {
      double y = (55 + i * 12); // Координаты внутри матрицы
      canvas.drawLine(
        _applyMat(Offset(160, y), matrix),
        _applyMat(Offset(220, y), matrix),
        linePaint,
      );
    }

    // 5. ГАЛОЧКА
    final checkPath = parseSvgPathData(
      "M210 145 l8 8 l15 -18",
    ).transform(matrix.storage);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = colorCheck
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * scale
        ..strokeCap = StrokeCap.round,
    );

    // 6. КОРОБКА
    _drawStyledPath(
      canvas: canvas,
      matrix: matrix,
      pathData: "M40 100 h70 v60 h-70 Z",
      fillColor: colorBrownDark,
      scale: scale,
    );
    _drawStyledPath(
      canvas: canvas,
      matrix: matrix,
      pathData: "M40 100 l20 -25 h70 l-20 25 Z",
      fillColor: colorBrownLight,
      scale: scale,
    );
    _drawStyledPath(
      canvas: canvas,
      matrix: matrix,
      pathData: "M110 100 l20 -25 v60 l-20 25 Z",
      fillColor: const Color(0xFF996B3D),
      scale: scale,
    );

    final holeRect = _applyRect(Rect.fromLTWH(50, 120, 10, 20), matrix);
    canvas.drawRect(holeRect, Paint()..color = const Color(0xFF855A2E));
  }

  // Вспомогательные функции для корректной трансформации при translate
  Offset _applyMat(Offset o, Matrix4 m) {
    final Vector4 v = m.transform(Vector4(o.dx, o.dy, 0, 1));
    return Offset(v.x, v.y);
  }

  Rect _applyRect(Rect r, Matrix4 m) {
    final Offset tl = _applyMat(r.topLeft, m);
    final Offset br = _applyMat(r.bottomRight, m);
    return Rect.fromPoints(tl, br);
  }

  void _drawStyledPath({
    required Canvas canvas,
    required Matrix4 matrix,
    required String pathData,
    required Color fillColor,
    required double scale,
  }) {
    final Path path = parseSvgPathData(pathData).transform(matrix.storage);
    canvas.drawShadow(path, Colors.black.withOpacity(0.15), 4.0 * scale, true);
    canvas.drawPath(path, Paint()..color = fillColor);

    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * scale
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
