import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/items.dart';

class BarcodeLookupResult {
  final String name;
  final ProductType type;

  BarcodeLookupResult({required this.name, required this.type});
}

class BarcodeLookupService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';

  /// Looks up a product by barcode.
  /// Returns [BarcodeLookupResult] if found, or null if not found or on error.
  static Future<BarcodeLookupResult?> lookupProduct(String barcode, {String langCode = 'en'}) async {
    try {
      // Open Food Facts API URL
      final url = Uri.parse('$_baseUrl/$barcode.json?fields=product_name,product_name_ar,product_name_en,categories,categories_tags');
      
      final response = await http.get(url).timeout(const Duration(seconds: 8));
      
      if (response.statusCode != 200) {
        return null;
      }
      
      final data = json.decode(response.body);
      if (data == null || data['status'] != 1 || data['product'] == null) {
        return null;
      }
      
      final product = data['product'] as Map<String, dynamic>;
      
      // Determine the product name based on language preference
      String name = '';
      if (langCode == 'ar') {
        name = product['product_name_ar'] as String? ?? product['product_name'] as String? ?? product['product_name_en'] as String? ?? '';
      } else {
        name = product['product_name_en'] as String? ?? product['product_name'] as String? ?? product['product_name_ar'] as String? ?? '';
      }
      
      name = name.trim();
      if (name.isEmpty) {
        name = 'Barcode: $barcode';
      }
      
      // Map category to ProductType
      final categories = (product['categories'] as String? ?? '').toLowerCase();
      final tags = (product['categories_tags'] as List<dynamic>? ?? [])
          .map((t) => t.toString().toLowerCase())
          .toList();
          
      final type = _mapCategoriesToProductType(categories, tags);
      
      return BarcodeLookupResult(name: name, type: type);
    } catch (e) {
      // In production, we could log this error
      return null;
    }
  }

  static ProductType _mapCategoriesToProductType(String categories, List<String> tags) {
    // Helper to check if any keyword is in categories or tags
    bool containsAny(List<String> keywords) {
      for (final keyword in keywords) {
        if (categories.contains(keyword)) return true;
        for (final tag in tags) {
          if (tag.contains(keyword)) return true;
        }
      }
      return false;
    }

    // 1. Medicine / Drugs
    if (containsAny(['medicine', 'drug', 'pharma', 'health', 'supplement', 'vitamin', 'pill', 'tablet'])) {
      return ProductType.medicine;
    }

    // 2. Cosmetics / Personal Care
    if (containsAny(['cosmetics', 'beauty', 'shampoo', 'soap', 'cream', 'skin', 'makeup', 'hygiene', 'perfume', 'deodorant', 'hair'])) {
      return ProductType.cosmetics;
    }

    // 3. Household / Cleaning
    if (containsAny(['household', 'cleaner', 'detergent', 'laundry', 'dishwashing', 'disinfectant'])) {
      return ProductType.household;
    }

    // 4. Dairy / Milk / Cheese
    if (containsAny(['dairy', 'milk', 'cheese', 'yogurt', 'butter', 'cream', 'lactose', 'kefir'])) {
      return ProductType.dairy;
    }

    // 5. Meat / Poultry / Fish
    if (containsAny(['meat', 'poultry', 'chicken', 'beef', 'pork', 'fish', 'seafood', 'shrimp', 'salmon', 'tuna', 'sausage'])) {
      return ProductType.meat;
    }

    // 6. Vegetables / Fruits
    if (containsAny(['vegetable', 'fruit', 'salad', 'greens', 'plant', 'potato', 'tomato', 'onion', 'garlic'])) {
      return ProductType.vegetables;
    }

    // 7. General Food (if found on Open Food Facts, it's highly likely food)
    if (containsAny(['food', 'beverage', 'drink', 'snack', 'candy', 'chocolate', 'biscuit', 'cereal', 'bread', 'bakery', 'sauce', 'spice', 'oil', 'pasta', 'rice', 'groceries'])) {
      return ProductType.food;
    }

    // If it's in categories at all, default to food for Open Food Facts, otherwise other
    if (categories.isNotEmpty || tags.isNotEmpty) {
      return ProductType.food;
    }

    return ProductType.other;
  }
}
