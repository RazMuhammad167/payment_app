import '../../core/utils/parsers.dart';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
    required this.highlights,
    required this.accentHex,
    required this.secondaryHex,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final int stock;
  final List<String> highlights;
  final String accentHex;
  final String secondaryHex;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'stock': stock,
      'highlights': highlights,
      'accentHex': accentHex,
      'secondaryHex': secondaryHex,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      price: parseDouble(map['price']),
      stock: parseInt(map['stock']),
      highlights: parseStringList(map['highlights']),
      accentHex: map['accentHex']?.toString() ?? '#101726',
      secondaryHex: map['secondaryHex']?.toString() ?? '#16C6A5',
    );
  }
}
