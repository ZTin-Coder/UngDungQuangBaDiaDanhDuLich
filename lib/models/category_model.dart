class CategoryModel {
  final int? categoryId;
  final String name;
  final String? iconPath;
  final String? description;
  final String status; // 'ACTIVE' | 'INACTIVE'

  const CategoryModel({
    this.categoryId,
    required this.name,
    this.iconPath,
    this.description,
    this.status = 'ACTIVE',
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      categoryId: map['CategoryID'] as int?,
      name: (map['Name'] ?? '') as String,
      iconPath: map['IconPath'] as String?,
      description: map['Description'] as String?,
      status: (map['Status'] ?? 'ACTIVE') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (categoryId != null) 'CategoryID': categoryId,
      'Name': name,
      'IconPath': iconPath,
      'Description': description,
      'Status': status,
    };
  }
}
