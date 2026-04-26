import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'product.dart';

class Transaction {
  final String id;
  final String employeeId;
  final String productId;
  final String productName;
  final ProductCategory category;
  final double amount; // 0.0 se gratis
  final bool isFree;
  final DateTime timestamp;

  Transaction({
    required this.id,
    required this.employeeId,
    required this.productId,
    required this.productName,
    required this.category,
    required this.amount,
    required this.isFree,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeId': employeeId,
        'productId': productId,
        'productName': productName,
        'category': category.name,
        'amount': amount,
        'isFree': isFree,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        employeeId: json['employeeId'] as String,
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        category: ProductCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => ProductCategory.snack,
        ),
        amount: (json['amount'] as num).toDouble(),
        isFree: json['isFree'] as bool,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

/// Servizio storico transazioni in locale (SharedPreferences).
/// Sprint 4: sostituire con Drift + sync Firestore.
class TransactionStore {
  static const _key = 'cosola_transactions';

  static Future<List<Transaction>> all() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((s) => Transaction.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> add(Transaction tx) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(json.encode(tx.toJson()));
    await prefs.setStringList(_key, raw);
  }

  static Future<List<Transaction>> forEmployee(String employeeId) async {
    final list = await all();
    return list.where((t) => t.employeeId == employeeId).toList();
  }

  static Future<List<Transaction>> forEmployeeInMonth(
      String employeeId, DateTime ref) async {
    final list = await forEmployee(employeeId);
    return list
        .where((t) =>
            t.timestamp.year == ref.year && t.timestamp.month == ref.month)
        .toList();
  }

  static Future<List<Transaction>> forEmployeeInYear(
      String employeeId, int year) async {
    final list = await forEmployee(employeeId);
    return list.where((t) => t.timestamp.year == year).toList();
  }

  /// Conta consumi giornalieri per categoria (per logica quote)
  static Future<int> countTodayInCategory(
      String employeeId, ProductCategory cat) async {
    final list = await forEmployee(employeeId);
    final now = DateTime.now();
    return list
        .where((t) =>
            t.category == cat &&
            t.isFree &&
            t.timestamp.year == now.year &&
            t.timestamp.month == now.month &&
            t.timestamp.day == now.day)
        .length;
  }
}
