import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

enum ProductCategory {
  caldo,
  freddo,
  snack,
  dpi,
  utensili,
}

extension ProductCategoryX on ProductCategory {
  String get label {
    switch (this) {
      case ProductCategory.caldo:
        return 'Caldo';
      case ProductCategory.freddo:
        return 'Freddo';
      case ProductCategory.snack:
        return 'Snack';
      case ProductCategory.dpi:
        return 'DPI';
      case ProductCategory.utensili:
        return 'Utensili';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductCategory.caldo:
        return Icons.coffee;
      case ProductCategory.freddo:
        return Icons.local_drink;
      case ProductCategory.snack:
        return Icons.cookie;
      case ProductCategory.dpi:
        return Icons.health_and_safety;
      case ProductCategory.utensili:
        return Icons.handyman;
    }
  }

  Color get color {
    switch (this) {
      case ProductCategory.caldo:
        return CosolaColors.catCaldo;
      case ProductCategory.freddo:
        return CosolaColors.catFreddo;
      case ProductCategory.snack:
        return CosolaColors.catSnack;
      case ProductCategory.dpi:
        return CosolaColors.catDpi;
      case ProductCategory.utensili:
        return CosolaColors.catUtensili;
    }
  }

  /// Indica se la categoria rientra nelle quote gratis (entro il limite del giorno)
  bool get hasFreeQuota {
    return this == ProductCategory.caldo ||
        this == ProductCategory.freddo ||
        this == ProductCategory.snack;
  }
}

class Product {
  final String id;
  final String name;
  final ProductCategory category;
  final double price;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.icon = Icons.inventory_2,
  });
}

class MockProductCatalog {
  static final List<Product> all = [
    // CALDO (10)
    const Product(id: 'c01', name: 'Caffè espresso', category: ProductCategory.caldo, price: 0.50, icon: Icons.coffee),
    const Product(id: 'c02', name: 'Caffè macchiato', category: ProductCategory.caldo, price: 0.60, icon: Icons.coffee),
    const Product(id: 'c03', name: 'Caffè decaffeinato', category: ProductCategory.caldo, price: 0.50, icon: Icons.coffee),
    const Product(id: 'c04', name: 'Cappuccino', category: ProductCategory.caldo, price: 0.80, icon: Icons.coffee_maker),
    const Product(id: 'c05', name: 'Latte caldo', category: ProductCategory.caldo, price: 0.70, icon: Icons.coffee_maker),
    const Product(id: 'c06', name: 'Tè al limone', category: ProductCategory.caldo, price: 0.50, icon: Icons.emoji_food_beverage),
    const Product(id: 'c07', name: 'Tè verde', category: ProductCategory.caldo, price: 0.50, icon: Icons.emoji_food_beverage),
    const Product(id: 'c08', name: 'Cioccolata calda', category: ProductCategory.caldo, price: 0.90, icon: Icons.coffee_maker),
    const Product(id: 'c09', name: 'Orzo', category: ProductCategory.caldo, price: 0.50, icon: Icons.coffee),
    const Product(id: 'c10', name: 'Ginseng', category: ProductCategory.caldo, price: 0.70, icon: Icons.coffee),

    // FREDDO (10)
    const Product(id: 'f01', name: 'Acqua naturale 0.5L', category: ProductCategory.freddo, price: 0.50, icon: Icons.water_drop),
    const Product(id: 'f02', name: 'Acqua frizzante 0.5L', category: ProductCategory.freddo, price: 0.50, icon: Icons.water_drop),
    const Product(id: 'f03', name: 'Coca Cola 33cl', category: ProductCategory.freddo, price: 1.50, icon: Icons.local_drink),
    const Product(id: 'f04', name: 'Aranciata 33cl', category: ProductCategory.freddo, price: 1.50, icon: Icons.local_drink),
    const Product(id: 'f05', name: 'Tè freddo pesca', category: ProductCategory.freddo, price: 1.20, icon: Icons.local_drink),
    const Product(id: 'f06', name: 'Tè freddo limone', category: ProductCategory.freddo, price: 1.20, icon: Icons.local_drink),
    const Product(id: 'f07', name: 'Succo ACE', category: ProductCategory.freddo, price: 1.30, icon: Icons.local_drink),
    const Product(id: 'f08', name: 'Energy drink', category: ProductCategory.freddo, price: 2.00, icon: Icons.bolt),
    const Product(id: 'f09', name: 'Latte freddo', category: ProductCategory.freddo, price: 1.00, icon: Icons.local_drink),
    const Product(id: 'f10', name: 'Limonata', category: ProductCategory.freddo, price: 1.30, icon: Icons.local_drink),

    // SNACK (10)
    const Product(id: 's01', name: 'Patatine classiche', category: ProductCategory.snack, price: 1.50, icon: Icons.fastfood),
    const Product(id: 's02', name: 'Patatine paprika', category: ProductCategory.snack, price: 1.50, icon: Icons.fastfood),
    const Product(id: 's03', name: 'Crackers', category: ProductCategory.snack, price: 0.80, icon: Icons.cookie),
    const Product(id: 's04', name: 'Biscotti al cioccolato', category: ProductCategory.snack, price: 1.20, icon: Icons.cookie),
    const Product(id: 's05', name: 'Barretta cereali', category: ProductCategory.snack, price: 1.00, icon: Icons.cookie),
    const Product(id: 's06', name: 'Cioccolato fondente', category: ProductCategory.snack, price: 1.30, icon: Icons.cookie),
    const Product(id: 's07', name: 'Caramelle gommose', category: ProductCategory.snack, price: 1.00, icon: Icons.cookie),
    const Product(id: 's08', name: 'Mandorle salate', category: ProductCategory.snack, price: 1.80, icon: Icons.cookie),
    const Product(id: 's09', name: 'Tarallini', category: ProductCategory.snack, price: 1.20, icon: Icons.cookie),
    const Product(id: 's10', name: 'Wafer alla nocciola', category: ProductCategory.snack, price: 1.10, icon: Icons.cookie),

    // DPI (10)
    const Product(id: 'd01', name: 'Guanti lavoro M', category: ProductCategory.dpi, price: 2.50, icon: Icons.front_hand),
    const Product(id: 'd02', name: 'Guanti lavoro L', category: ProductCategory.dpi, price: 2.50, icon: Icons.front_hand),
    const Product(id: 'd03', name: 'Guanti antitaglio', category: ProductCategory.dpi, price: 4.50, icon: Icons.front_hand),
    const Product(id: 'd04', name: 'Mascherina FFP2', category: ProductCategory.dpi, price: 1.00, icon: Icons.masks),
    const Product(id: 'd05', name: 'Mascherina FFP3', category: ProductCategory.dpi, price: 1.80, icon: Icons.masks),
    const Product(id: 'd06', name: 'Occhiali protezione', category: ProductCategory.dpi, price: 5.00, icon: Icons.visibility),
    const Product(id: 'd07', name: 'Tappi auricolari', category: ProductCategory.dpi, price: 0.50, icon: Icons.hearing),
    const Product(id: 'd08', name: 'Cuffie antirumore', category: ProductCategory.dpi, price: 12.00, icon: Icons.hearing),
    const Product(id: 'd09', name: 'Casco protettivo', category: ProductCategory.dpi, price: 18.00, icon: Icons.health_and_safety),
    const Product(id: 'd10', name: 'Giubbino alta visibilità', category: ProductCategory.dpi, price: 8.50, icon: Icons.checkroom),

    // UTENSILI (10)
    const Product(id: 'u01', name: 'Punte trapano set 5pz', category: ProductCategory.utensili, price: 6.00, icon: Icons.handyman),
    const Product(id: 'u02', name: 'Lama seghetto', category: ProductCategory.utensili, price: 3.50, icon: Icons.handyman),
    const Product(id: 'u03', name: 'Disco taglio metalli', category: ProductCategory.utensili, price: 4.00, icon: Icons.album),
    const Product(id: 'u04', name: 'Disco taglio cemento', category: ProductCategory.utensili, price: 6.50, icon: Icons.album),
    const Product(id: 'u05', name: 'Carta vetrata pacco', category: ProductCategory.utensili, price: 3.00, icon: Icons.layers),
    const Product(id: 'u06', name: 'Cacciavite croce', category: ProductCategory.utensili, price: 4.50, icon: Icons.handyman),
    const Product(id: 'u07', name: 'Cacciavite taglio', category: ProductCategory.utensili, price: 4.50, icon: Icons.handyman),
    const Product(id: 'u08', name: 'Metro 5m', category: ProductCategory.utensili, price: 5.50, icon: Icons.straighten),
    const Product(id: 'u09', name: 'Livella 30cm', category: ProductCategory.utensili, price: 8.00, icon: Icons.straighten),
    const Product(id: 'u10', name: 'Nastro isolante', category: ProductCategory.utensili, price: 1.50, icon: Icons.circle),
  ];

  static List<Product> byCategory(ProductCategory cat) =>
      all.where((p) => p.category == cat).toList();

  static Product? findById(String id) {
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
