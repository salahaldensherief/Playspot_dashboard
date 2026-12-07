import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;
  final String iconKey;
  final String? imageUrl;

  const CategoryEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.iconKey,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, nameAr, nameEn, iconKey, imageUrl];
}
