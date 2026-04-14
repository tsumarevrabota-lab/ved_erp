import 'dart:typed_data';
import 'package:myapp/main.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:myapp/dialogs/new_spec_adding.dart';
import 'package:myapp/services/excel/excel_spec_service.dart';
import 'package:myapp/style/colors.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:appwrite/appwrite.dart';

class ExcelCloudDecoration extends StatefulWidget {
  const ExcelCloudDecoration({super.key});

  @override
  State<ExcelCloudDecoration> createState() => _ExcelCloudDecorationState();
}

class _ExcelCloudDecorationState extends State<ExcelCloudDecoration> {
  final ExcelService excelService = ExcelService();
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
                  "Загрузка спецификации",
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
                    final file = detail.files.first;
                    final bytes = await file.readAsBytes();
                    print("Файл принят: ${file.name}, путь: ${file.path}");

                    _processFile(file.name, await file.length(), bytes);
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
                    width: double.infinity,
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
              child: Container(width: 144, height: 7, color: Colors.white),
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
                      ExactCorelCloudScene(width: 170),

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

          // Внутри Stack, после Column с основным контентом:
        ],
      ),
    );
  }

  // Создай этот метод внутри _ExcelCloudDecorationState
 Future<void> _processFile(
    String name,
    int sizeInBytes,
    Uint8List fileBytes,
  ) async {
    // 1. Инициализируем Databases (предполагается, что client доступен глобально)
    final databases = Databases(client);

    // Константы для вашего проекта
    const String databaseId = '69dcd7a20000311af9c7'; 
    const String collectionId = 'upload_history';

    // Генерируем ID заранее, чтобы передать его в excelService, если это необходимо
    final String uniqueId = ID.unique();

    try {
      // 2. Создаем документ в Appwrite
      await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: uniqueId,
        data: {
          'name': name,
          'size': "${(sizeInBytes / 1024).toStringAsFixed(2)} KB",
          'date': DateFormat('dd.MM.yyyy').format(DateTime.now()),
          // Используем ISO строку для Datetime атрибута
          'timestamp': DateTime.now().toIso8601String(),
          // Если в коллекции есть поле id для ручного поиска:
          'id': uniqueId,
        },
      );
      print("Данные успешно сохранены в Appwrite!");
    } catch (e) {
      debugPrint("Ошибка при записи в Appwrite: $e");
      return;
    }

    final mainContext = context;

    // 2. Показать диалог и запустить сервис
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => AddLotDialog(
        onConfirm: (lot, manager) {
          Navigator.pop(dialogContext);
          excelService.readExcel(
            mainContext,
            lot,
            manager,
            fileBytes,
            uniqueId, // Передаем сгенерированный ID
          );
        },
      ),
    );
  }
}

class ExactCorelCloudScene extends StatelessWidget {
  final double width;

  const ExactCorelCloudScene({Key? key, this.width = 500}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Пропорции viewBox из твоего SVG: 2624.66 / 1185.32 ≈ 2.21
    const double aspectRatio = 2624.66 / 1185.32;

    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: CustomPaint(painter: _CorelExactPainter()),
      ),
    );
  }
}

class _CorelExactPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Коэффициент масштабирования из координат Corel (viewBox) в размер экрана
    final double scale = size.width / 2624.66;
    final Matrix4 matrix = Matrix4.identity()..scale(scale);

    // Параметры внутренней тени (общие для всех)
    const double innerShadowBlur = 4.0; // Размытие тени (blur)
    final double innerShadowWidth =
        12.0 * scale; // Ширина внутренней тени (в пикселях Corel)
    final Color innerShadowColor = Colors.black; // Черный, 25%

    // --- СЛОЙ 1: Левое фоновое облако (самое прозрачное) ---
    _drawCloudWithInnerShadow(
      canvas: canvas,
      matrix: matrix,
      pathData:
          "M521.19 244.77c129.82,0 242.56,71.48 299.48,176.43 26.3,-17.48 58.03,-27.69 92.2,-27.69 90.9,0 164.59,72.29 164.59,161.46 0,24.95 -5.78,48.57 -16.08,69.67 57.13,40.43 93.9,103.64 93.9,174.69 0,118.21 -101.79,214.75 -229.82,220.74l0 0.99 -662.04 0 -0.06 0 -0.05 0 -10.51 0 0 -0.23c-115.29,-4.87 -207.07,-89.11 -207.07,-192.33 0,-83.58 60.18,-154.72 144.29,-181.35 -5.03,-22.74 -7.71,-46.35 -7.71,-70.57 0,-183.25 151.73,-331.81 338.88,-331.81z",
      fillColor: const Color(
        0xFFDEE1DF,
      ).withOpacity(0.08), // Очень легкая заливка
      outerShadowBlur: 15.0, // Наружная тень для объема
      outerShadowColor: const Color(0xFFC0C9C3).withOpacity(0.1),
      innerShadowBlur: innerShadowBlur,
      innerShadowWidth: innerShadowWidth,
      innerShadowColor: innerShadowColor,
    );

    // --- СЛОЙ 2: Центральное зеленое облако ---
    final mainCloudPathData =
        "M1356.2 16.19c182.14,0 340.33,100.3 420.18,247.55 36.91,-24.52 81.43,-38.85 129.36,-38.85 127.54,0 230.93,101.42 230.93,226.53 0,35.01 -8.1,68.15 -22.55,97.75 80.14,56.73 131.73,145.42 131.73,245.09 0,165.87 -142.81,301.32 -322.43,309.72l0 1.39 -928.88 0 -0.09 0 -0.07 0 -14.74 0 0 -0.32c-161.76,-6.84 -290.53,-125.04 -290.53,-269.86 0,-117.26 84.44,-217.07 202.44,-254.43 -7.06,-31.91 -10.81,-65.03 -10.81,-99.02 0,-257.11 212.87,-465.55 475.46,-465.55z";

    // Рисуем зеленое облако с градиентом и внутренней тенью
    _drawCloudWithInnerShadow(
      canvas: canvas,
      matrix: matrix,
      pathData: mainCloudPathData,
      // Заменяем цвет на градиент для зеленого облака
      fillShader: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF66BB6A), // Светлый верх
          Color(0xFF2E7D32), // Темный низ
        ],
      ),
      outerShadowBlur: 25.0,
      outerShadowColor: const Color(0xFF1B5E20).withOpacity(0.6),
      innerShadowBlur: innerShadowBlur,
      innerShadowWidth: innerShadowWidth,
      innerShadowColor: innerShadowColor,
    );

    // --- СЛОЙ 3: Правое фоновое облако (менее прозрачное) ---
    _drawCloudWithInnerShadow(
      canvas: canvas,
      matrix: matrix,
      pathData:
          "M2102.93 316.44c-131.82,0 -246.31,72.59 -304.1,179.16 -26.71,-17.75 -58.93,-28.12 -93.62,-28.12 -92.31,0 -167.14,73.41 -167.14,163.95 0,25.34 5.87,49.33 16.33,70.75 -58.01,41.06 -95.35,105.24 -95.35,177.38 0,120.04 103.36,218.08 233.36,224.15l0 1.01 672.27 0 0.06 0 0.05 0 10.67 0 0 -0.23c117.07,-4.95 210.27,-90.49 210.27,-195.31 0,-84.87 -61.11,-157.1 -146.52,-184.14 5.11,-23.1 7.83,-47.07 7.83,-71.66 0,-186.09 -154.07,-336.94 -344.11,-336.94z",
      fillColor: const Color(0xFFDEE1DF).withOpacity(0.15), // Заливка плотнее
      outerShadowBlur: 20.0,
      outerShadowColor: const Color(0xFFC0C9C3).withOpacity(0.2),
      innerShadowBlur: innerShadowBlur,
      innerShadowWidth: innerShadowWidth,
      innerShadowColor: innerShadowColor,
    );

    // --- СЛОЙ 4: Белая стрелка загрузки ---
    final arrowPathData =
        "M1471.51 356.52l106 117.12 101.81 112.5c1.48,1.63 1.83,3.84 0.94,5.85 -0.89,2.01 -2.77,3.23 -4.97,3.23l-114.64 0c-6.9,0 -12.53,5.62 -12.53,12.53l0 146.55c0,6.9 -5.63,12.53 -12.53,12.53l-136.94 0c-6.9,0 -12.53,-5.63 -12.53,-12.53l0 -146.55c0,-6.91 -5.63,-12.53 -12.53,-12.53l-113.92 0c-2.2,0 -4.08,-1.22 -4.97,-3.23 -0.89,-2.01 -0.53,-4.22 0.94,-5.85l101.81 -112.5 106 -117.12c1.07,-1.18 2.44,-1.79 4.03,-1.79 1.59,0 2.96,0.61 4.03,1.79z";
    final arrowPath = parseSvgPathData(arrowPathData).transform(matrix.storage);

    // Легкая тень стрелки для объема
    canvas.drawShadow(arrowPath, Colors.black.withOpacity(0.2), 8.0, true);

    // Чистая белая заливка
    canvas.drawPath(arrowPath, Paint()..color = const Color(0xFFFEFEFE));
  }

  // Универсальная функция для отрисовки облака с НАРУЖНОЙ и ВНУТРЕННЕЙ тенью
  void _drawCloudWithInnerShadow({
    required Canvas canvas,
    required Matrix4 matrix,
    required String pathData,
    Color? fillColor,
    LinearGradient? fillShader,
    required double outerShadowBlur,
    required Color outerShadowColor,
    required double innerShadowBlur,
    required double innerShadowWidth,
    required Color innerShadowColor,
  }) {
    final Path path = parseSvgPathData(pathData).transform(matrix.storage);

    // 1. Наружная тень для объема (оставляем как есть)
    canvas.drawShadow(path, outerShadowColor, outerShadowBlur, true);

    // 2. Заливка облака
    final Paint fillPaint = Paint();
    if (fillShader != null) {
      fillPaint.shader = fillShader.createShader(path.getBounds());
    } else {
      fillPaint.color = fillColor!;
    }
    canvas.drawPath(path, fillPaint);

    // 3. РИСУЕМ ТЕМНЫЙ КАНТ (Внутренняя тень)
    canvas.save();
    canvas.clipPath(path); // Ограничиваем рисование только внутри облака

    // Рисуем тень в два прохода для максимальной глубины

    // Проход А: Глубокое мягкое размытие
    final Paint softShadow = Paint()
      ..color = innerShadowColor
          .withOpacity(0.3) // 30% черного
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerShadowWidth * 1.5
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, innerShadowBlur * 1.5);
    canvas.drawPath(path, softShadow);

    // Проход Б: Плотный темный кант у самого края
    final Paint darkEdge = Paint()
      ..color = Colors.black
          .withOpacity(0.4) // Более плотный черный на краю
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          innerShadowWidth *
          0.5 // Тонкая линия у края
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, innerShadowBlur * 0.3);
    canvas.drawPath(path, darkEdge);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FadingLine extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final double centerOpacity;

  const FadingLine({
    super.key,
    this.width = double.infinity,
    this.height = 2.0,
    this.color = Colors.white,
    this.centerOpacity = 0.6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            color.withOpacity(0.0),
            color.withOpacity(centerOpacity),
            color.withOpacity(centerOpacity),
            color.withOpacity(0.0),
          ],
          stops: const [0.0, 0.4, 0.6, 1.0],
        ),
      ),
    );
  }
}
