import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.iconKey,
    super.imageUrl,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawImg = json['image_url']?.toString().trim();
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      nameEn: json['name_en']?.toString() ?? '',
      iconKey: json['icon_key']?.toString() ?? '',
      imageUrl: rawImg != null && rawImg.isNotEmpty ? rawImg : null,
    );
  }

  Map<String, dynamic> toJson() {
    final name = nameEn.isNotEmpty
        ? nameEn
        : (nameAr.isNotEmpty ? nameAr : 'Category');
    final trimmedImg = imageUrl?.trim();
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'name_ar': nameAr,
      'name_en': nameEn,
      'icon_key': iconKey.isNotEmpty ? iconKey : 'category',
      'image_url': trimmedImg != null && trimmedImg.isNotEmpty
          ? trimmedImg
          : null,
    };
  }
}
