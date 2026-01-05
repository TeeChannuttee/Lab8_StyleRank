class FashionItem {
  final String id;
  final String name;
  final String brand;
  final String imagePath;
  final String categoryId;
  final bool isNetworkImage; // เพิ่มบรรทัดนี้

  FashionItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.imagePath,
    required this.categoryId,
    this.isNetworkImage = false, // เพิ่มบรรทัดนี้
  });
}