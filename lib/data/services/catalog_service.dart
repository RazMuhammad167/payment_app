import '../models/product.dart';
import 'local_storage_service.dart';

class CatalogService {
  CatalogService({
    required LocalStorageService storage,
  }) : _storage = storage;

  final LocalStorageService _storage;

  static const List<Product> _seedProducts = <Product>[
    Product(
      id: 'p1',
      title: 'Aurora Earbuds',
      description: 'Noise-cancelling earbuds with a bright travel case.',
      category: 'Audio',
      price: 129.99,
      stock: 24,
      highlights: <String>['Wireless charging', 'Spatial audio', '30-hour case'],
      accentHex: '#101726',
      secondaryHex: '#16C6A5',
    ),
    Product(
      id: 'p2',
      title: 'Atlas Smartwatch',
      description: 'Fitness-first watch with premium health tracking.',
      category: 'Wearables',
      price: 189.50,
      stock: 18,
      highlights: <String>['AMOLED face', '7-day battery', 'GPS tracking'],
      accentHex: '#F45D48',
      secondaryHex: '#FDBE63',
    ),
    Product(
      id: 'p3',
      title: 'Nebula Speaker',
      description: 'Portable party speaker with textured ambient lighting.',
      category: 'Home Tech',
      price: 149.00,
      stock: 16,
      highlights: <String>['360 sound', 'IPX7 water resistant', 'Party sync'],
      accentHex: '#3B82F6',
      secondaryHex: '#6EE7F9',
    ),
    Product(
      id: 'p4',
      title: 'Pulse Keyboard',
      description: 'Mechanical keyboard tuned for gaming and daily work.',
      category: 'Gaming',
      price: 99.90,
      stock: 30,
      highlights: <String>['Hot-swappable', 'RGB scenes', 'Low-latency USB-C'],
      accentHex: '#6D28D9',
      secondaryHex: '#F472B6',
    ),
  ];

  Future<List<Product>> fetchProducts() {
    return _storage.loadProducts(fallbackProducts: _seedProducts);
  }
}
