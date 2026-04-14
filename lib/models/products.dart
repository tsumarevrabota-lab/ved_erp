

class ProductModel {
  String article;
  String nameRu;
  String nameEn;
  String brand;
  String lowerCaseBrand;
  String producer;
  String hsCode;
  double? price;
  double? weightNet;
  double? weightGross;
  int? barcode;
  double? length;
  double? width;
  double? height;

  ProductModel({
    required this.article,
    this.nameRu = "",
    this.nameEn = "",
    this.brand = "",
    this.lowerCaseBrand = "",
    this.producer = "",
    this.hsCode = "",
    this.price,
    this.weightNet,
    this.weightGross,
    this.barcode,
    this.length,
    this.width,
    this.height,
  });

  factory ProductModel.fromAppwrite(Map<String, dynamic> data) {
    return ProductModel(
      // В Appwrite ID документа обычно передается отдельно или лежит в '$id'
      article: data['\$id'] ?? "", 
      nameRu: data['product_name_ru'] ?? "",
      nameEn: data['product_name_en'] ?? "",
      brand: data['brand'] ?? "",
      lowerCaseBrand: data['lower_case_brand'] ?? "",
      producer: data['producer'] ?? "",
      hsCode: data['hs_code'] ?? "",
      price: (data['last_price'] as num?)?.toDouble(),
      weightNet: (data['weight_net'] as num?)?.toDouble(),
      weightGross: (data['weight_gross'] as num?)?.toDouble(),
      barcode: (data['barcode'] as num?)?.toInt(),
      length: (data['length'] as num?)?.toDouble(),
      width: (data['width'] as num?)?.toDouble(),
      height: (data['height'] as num?)?.toDouble(),
    );
  }

  ProductModel copyWith({
    String? article,
    String? nameRu,
    String? nameEn,
    String? brand,
    String? lowerCaseBrand,
    String? producer,
    String? hsCode,
    double? price,
    double? weightNet,
    double? weightGross,
    int? barcode,
    double? length,
    double? width,
    double? height,
  }) {
    return ProductModel(
      article: article ?? this.article,
      nameRu: nameRu ?? this.nameRu,
      nameEn: nameEn ?? this.nameEn,
      brand: brand ?? this.brand,
      lowerCaseBrand: lowerCaseBrand ?? this.lowerCaseBrand,
      producer: producer ?? this.producer,
      hsCode: hsCode ?? this.hsCode,
      price: price ?? this.price,
      weightNet: weightNet ?? this.weightNet,
      weightGross: weightGross ?? this.weightGross,
      barcode: barcode ?? this.barcode,
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  Map<String, Map<String, dynamic>> getChanges(ProductModel other) {
    Map<String, Map<String, dynamic>> changes = {};

    void check<T>(String key, T? oldVal, T? newVal) {
      if (oldVal == null) return;
      if (oldVal == newVal) return;

      if (oldVal is double && newVal is double) {
        if ((oldVal - newVal).abs() < 0.001) return;
      }

      changes[key] = {'old': oldVal, 'new': newVal};
    }

    check<String>('product_name_ru', nameRu, other.nameRu);
    check<String>('product_name_en', nameEn, other.nameEn);
    check<String>('brand', brand, other.brand);
    check<String>('lower_case_brand', lowerCaseBrand, other.lowerCaseBrand);
    check<String>('producer', producer, other.producer);
    check<String>('hs_code', hsCode, other.hsCode);
    check<double>('last_price', price, other.price);
    check<double>('weight_net', weightNet, other.weightNet);
    check<double>('weight_gross', weightGross, other.weightGross);
    check<int>('barcode', barcode, other.barcode);
    check<double>('length', length, other.length);
    check<double>('width', width, other.width);
    check<double>('height', height, other.height);

    return changes;
  }

  Map<String, dynamic> toAppwrite() {
    Map<String, dynamic> data = {
      'product_name_ru': nameRu,
      'product_name_en': nameEn,
      'brand': brand,
      'lower_case_brand': lowerCaseBrand,
      'producer': producer,
      'hs_code': hsCode,
      // В Appwrite используем ISO строку вместо serverTimestamp
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (price != null) data['last_price'] = price;
    if (weightNet != null) data['weight_net'] = weightNet;
    if (weightGross != null) data['weight_gross'] = weightGross;
    if (barcode != null) data['barcode'] = barcode;
    if (length != null) data['length'] = length;
    if (width != null) data['width'] = width;
    if (height != null) data['height'] = height;

    return data;
  }
}