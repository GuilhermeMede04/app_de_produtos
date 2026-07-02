import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import '../data/product_model.dart';

const int productsPerPage = 8;

const cosmeticCategories = <String, String>{
  'Todos': 'all',
  'Maquiagem': 'beauty',
  'Perfumes': 'fragrances',
  'Skincare': 'skin-care',
  'Cabelo': 'hair',
  'Corpo': 'body',
};

final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');
final searchQueryProvider = StateProvider<String>((ref) => '');
final catalogPageProvider = StateProvider<int>((ref) => 1);

final productsProvider = FutureProvider.family<List<Product>, String>((ref, categoryLabel) async {
  final category = cosmeticCategories[categoryLabel] ?? 'all';

  final fetched = category == 'all'
      ? await _fetchAllCosmeticProducts()
      : await _fetchCategoryOrFallback(category);

  final byId = <int, Product>{};
  for (final product in [...fetched, ...localCosmeticProducts]) {
    final matchesCategory = category == 'all' ||
        product.category == category ||
        (category == 'hair' && product.category == 'hair') ||
        (category == 'body' && product.category == 'body');
    if (matchesCategory) {
      byId[product.id] = product;
    }
  }

  final products = byId.values.toList()
    ..sort((a, b) => a.title.compareTo(b.title));
  return products;
});

final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final asyncProducts = ref.watch(productsProvider(selectedCategory));

  return asyncProducts.whenData((products) {
    if (query.isEmpty) return products;
    return products.where((product) {
      return product.title.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();
  });
});

final totalCatalogPagesProvider = Provider<int>((ref) {
  final asyncProducts = ref.watch(filteredProductsProvider);
  return asyncProducts.maybeWhen(
    data: (products) {
      if (products.isEmpty) return 1;
      return (products.length / productsPerPage).ceil();
    },
    orElse: () => 1,
  );
});

final pagedProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final page = ref.watch(catalogPageProvider);
  final totalPages = ref.watch(totalCatalogPagesProvider);
  final safePage = page.clamp(1, totalPages);
  final asyncProducts = ref.watch(filteredProductsProvider);

  return asyncProducts.whenData((products) {
    final start = (safePage - 1) * productsPerPage;
    final end = (start + productsPerPage).clamp(0, products.length);
    if (start >= products.length) return <Product>[];
    return products.sublist(start, end);
  });
});

Future<List<Product>> _fetchAllCosmeticProducts() async {
  final results = await Future.wait([
    _fetchCategoryOrFallback('beauty'),
    _fetchCategoryOrFallback('fragrances'),
    _fetchCategoryOrFallback('skin-care'),
  ]);
  return results.expand((group) => group).toList();
}

Future<List<Product>> _fetchCategoryOrFallback(String category) async {
  if (category == 'hair' || category == 'body') {
    return localCosmeticProducts.where((product) => product.category == category).toList();
  }

  try {
    final response = await http.get(
      Uri.parse('https://dummyjson.com/products/category/$category?limit=30'),
    );

    if (response.statusCode != 200) {
      throw Exception('Falha ao carregar produtos (${response.statusCode})');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> productsJson = data['products'] as List<dynamic>;

    return productsJson
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return localCosmeticProducts.where((product) {
      if (category == 'beauty') return product.category == 'beauty';
      if (category == 'fragrances') return product.category == 'fragrances';
      if (category == 'skin-care') return product.category == 'skin-care';
      return false;
    }).toList();
  }
}

const localCosmeticProducts = <Product>[
  Product(id: 1001, title: 'Base Líquida Natural', description: 'Base leve para acabamento natural.', price: 54.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Base', category: 'beauty'),
  Product(id: 1002, title: 'Corretivo Alta Cobertura', description: 'Corretivo cremoso para olheiras e manchas.', price: 39.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Corretivo', category: 'beauty'),
  Product(id: 1003, title: 'Paleta de Sombras Nude', description: 'Tons neutros para maquiagem diária.', price: 79.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Sombras', category: 'beauty'),
  Product(id: 1004, title: 'Blush Rosado', description: 'Blush compacto com textura fina.', price: 34.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Blush', category: 'beauty'),
  Product(id: 1005, title: 'Máscara de Cílios Volume', description: 'Máscara para alongar e dar volume.', price: 42.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Mascara', category: 'beauty'),
  Product(id: 1006, title: 'Batom Matte Vermelho', description: 'Batom matte de longa duração.', price: 29.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Batom', category: 'beauty'),
  Product(id: 1007, title: 'Delineador Preto', description: 'Delineador líquido com ponta precisa.', price: 32.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Delineador', category: 'beauty'),
  Product(id: 1008, title: 'Pó Compacto Translúcido', description: 'Pó fino para selar a maquiagem.', price: 45.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Po', category: 'beauty'),
  Product(id: 1009, title: 'Perfume Floral Suave', description: 'Fragrância floral para uso diário.', price: 119.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Floral', category: 'fragrances'),
  Product(id: 1010, title: 'Perfume Amadeirado', description: 'Fragrância elegante com notas amadeiradas.', price: 139.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Perfume', category: 'fragrances'),
  Product(id: 1011, title: 'Body Splash Frutas', description: 'Body splash refrescante.', price: 49.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Splash', category: 'fragrances'),
  Product(id: 1012, title: 'Colônia Lavanda', description: 'Colônia leve com lavanda.', price: 59.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Lavanda', category: 'fragrances'),
  Product(id: 1013, title: 'Perfume Cítrico Fresh', description: 'Fragrância cítrica e fresca.', price: 99.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Fresh', category: 'fragrances'),
  Product(id: 1014, title: 'Sérum Vitamina C', description: 'Sérum antioxidante para luminosidade.', price: 89.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Serum+C', category: 'skin-care'),
  Product(id: 1015, title: 'Hidratante Facial Gel', description: 'Hidratante leve para pele oleosa.', price: 64.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Gel', category: 'skin-care'),
  Product(id: 1016, title: 'Protetor Solar FPS 60', description: 'Protetor solar facial sem oleosidade.', price: 74.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=FPS60', category: 'skin-care'),
  Product(id: 1017, title: 'Água Micelar', description: 'Remove maquiagem e impurezas.', price: 38.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Micelar', category: 'skin-care'),
  Product(id: 1018, title: 'Sabonete Facial', description: 'Limpeza diária suave.', price: 35.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Sabonete', category: 'skin-care'),
  Product(id: 1019, title: 'Creme Anti-idade', description: 'Creme facial para rotina noturna.', price: 96.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Antiidade', category: 'skin-care'),
  Product(id: 1020, title: 'Esfoliante Facial', description: 'Esfoliante suave para renovação.', price: 44.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Esfoliante', category: 'skin-care'),
  Product(id: 1021, title: 'Shampoo Nutritivo', description: 'Shampoo para limpeza e nutrição.', price: 31.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Shampoo', category: 'hair'),
  Product(id: 1022, title: 'Condicionador Reparador', description: 'Condicionador para fios danificados.', price: 33.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Condicionador', category: 'hair'),
  Product(id: 1023, title: 'Máscara Capilar', description: 'Tratamento intensivo semanal.', price: 52.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Capilar', category: 'hair'),
  Product(id: 1024, title: 'Óleo Reparador', description: 'Finalizador para brilho e controle de frizz.', price: 41.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Oleo', category: 'hair'),
  Product(id: 1025, title: 'Leave-in Termoprotetor', description: 'Proteção térmica para escova e prancha.', price: 47.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Leave-in', category: 'hair'),
  Product(id: 1026, title: 'Creme para Pentear', description: 'Definição e hidratação para os fios.', price: 28.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Pentear', category: 'hair'),
  Product(id: 1027, title: 'Hidratante Corporal', description: 'Loção hidratante para o corpo.', price: 46.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Corporal', category: 'body'),
  Product(id: 1028, title: 'Óleo Corporal', description: 'Óleo para hidratação e brilho.', price: 56.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Oleo+Corp', category: 'body'),
  Product(id: 1029, title: 'Sabonete Líquido', description: 'Sabonete corporal perfumado.', price: 27.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Sabonete', category: 'body'),
  Product(id: 1030, title: 'Esfoliante Corporal', description: 'Esfoliante para pele macia.', price: 48.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Esfoliante', category: 'body'),
  Product(id: 1031, title: 'Creme para Mãos', description: 'Creme hidratante para mãos ressecadas.', price: 24.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Maos', category: 'body'),
  Product(id: 1032, title: 'Desodorante Roll-on', description: 'Proteção diária suave.', price: 19.90, thumbnail: 'https://dummyjson.com/image/400x400/bae6fd/0f172a?text=Desodorante', category: 'body'),
];
