import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/receipt.dart';

class StorageService {
  static SharedPreferences? _prefs;
  static const String _receiptsKey = 'receipts';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Saves a receipt to local storage
  static Future<void> saveReceipt(Receipt receipt) async {
    final receipts = await getAllReceipts();

    // Check if receipt with same ID exists and update, otherwise add
    final index = receipts.indexWhere((r) => r.id == receipt.id);
    if (index != -1) {
      receipts[index] = receipt;
    } else {
      receipts.add(receipt);
    }

    // Sort by date (newest first)
    receipts.sort((a, b) => b.date.compareTo(a.date));

    await _saveReceipts(receipts);
  }

  /// Gets all receipts from local storage
  static Future<List<Receipt>> getAllReceipts() async {
    final String? receiptsJson = _prefs?.getString(_receiptsKey);

    if (receiptsJson == null || receiptsJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> receiptsList = jsonDecode(receiptsJson);
      return receiptsList
          .map((json) => Receipt.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading receipts: $e');
      return [];
    }
  }

  /// Deletes a receipt by ID
  static Future<void> deleteReceipt(String id) async {
    final receipts = await getAllReceipts();
    receipts.removeWhere((receipt) => receipt.id == id);
    await _saveReceipts(receipts);
  }

  /// Gets a single receipt by ID
  static Future<Receipt?> getReceiptById(String id) async {
    final receipts = await getAllReceipts();
    try {
      return receipts.firstWhere((receipt) => receipt.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Filters receipts by date range
  static Future<List<Receipt>> getReceiptsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final receipts = await getAllReceipts();
    return receipts.where((receipt) {
      return receipt.date
              .isAfter(startDate.subtract(const Duration(days: 1))) &&
          receipt.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// Filters receipts by category
  static Future<List<Receipt>> getReceiptsByCategory(String category) async {
    final receipts = await getAllReceipts();
    return receipts.where((receipt) => receipt.category == category).toList();
  }

  /// Gets total spending for a category
  static Future<double> getTotalByCategory(String category) async {
    final receipts = await getReceiptsByCategory(category);
    return receipts.fold(0.0, (sum, receipt) => sum + receipt.amount);
  }

  /// Gets total spending for a date range
  static Future<double> getTotalByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final receipts = await getReceiptsByDateRange(startDate, endDate);
    return receipts.fold(0.0, (sum, receipt) => sum + receipt.amount);
  }

  /// Gets spending grouped by category
  static Future<Map<String, double>> getSpendingByCategory() async {
    final receipts = await getAllReceipts();
    final Map<String, double> categoryTotals = {};

    for (final receipt in receipts) {
      categoryTotals[receipt.category] =
          (categoryTotals[receipt.category] ?? 0.0) + receipt.amount;
    }

    return categoryTotals;
  }

  /// Gets spending grouped by month
  static Future<Map<String, double>> getSpendingByMonth() async {
    final receipts = await getAllReceipts();
    final Map<String, double> monthTotals = {};

    for (final receipt in receipts) {
      final monthKey =
          '${receipt.date.year}-${receipt.date.month.toString().padLeft(2, '0')}';
      monthTotals[monthKey] = (monthTotals[monthKey] ?? 0.0) + receipt.amount;
    }

    return monthTotals;
  }

  /// Searches receipts by merchant name or notes
  static Future<List<Receipt>> searchReceipts(String query) async {
    final receipts = await getAllReceipts();
    final lowerQuery = query.toLowerCase();

    return receipts.where((receipt) {
      return receipt.merchantName.toLowerCase().contains(lowerQuery) ||
          (receipt.notes?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Clears all receipts (for testing or reset)
  static Future<void> clearAllReceipts() async {
    await _prefs?.remove(_receiptsKey);
  }

  // Private helper method to save receipts
  static Future<void> _saveReceipts(List<Receipt> receipts) async {
    final receiptsJson = jsonEncode(
      receipts.map((receipt) => receipt.toJson()).toList(),
    );
    await _prefs?.setString(_receiptsKey, receiptsJson);
  }
}

extension on FutureOr<double> {
  FutureOr<double> operator +(double other) {
    return this;
  }
}
