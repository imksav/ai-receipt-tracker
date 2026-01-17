import 'dart:io';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import '../models/receipt.dart';

// Note: Add to pubspec.yaml:
// dependencies:
//   flutter_tesseract_ocr: ^0.4.24

class AIService {
  // NO API KEY NEEDED - Tesseract runs on device!
  // 100% FREE and works OFFLINE

  /// Analyzes a receipt image using Tesseract OCR (FREE & OFFLINE)
  static Future<Receipt> analyzeReceipt(String imagePath) async {
    try {
      // Extract text from image using Tesseract
      final text = await FlutterTesseractOcr.extractText(
        imagePath,
        language: 'eng',
        args: {
          "psm": "6", // Assume uniform block of text
          "preserve_interword_spaces": "1",
        },
      );

      // Parse the extracted text
      return _parseReceiptText(text, imagePath);
    } catch (e) {
      print('Error analyzing receipt: $e');
      return Receipt(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        merchantName: 'Manual Entry',
        amount: 0.0,
        date: DateTime.now(),
        category: 'Other',
        imagePath: imagePath,
      );
    }
  }

  /// Parse OCR text to extract receipt information
  static Receipt _parseReceiptText(String text, String imagePath) {
    final lines =
        text.split('\n').where((line) => line.trim().isNotEmpty).toList();

    // Extract merchant name (first meaningful line)
    String merchantName = 'Unknown Merchant';
    if (lines.isNotEmpty) {
      merchantName = lines.first.trim();
    }

    // Extract total amount
    double amount = _extractAmount(lines);

    // Extract date
    DateTime date = _extractDate(lines);

    // Extract items
    final items = _extractItems(lines);

    // Categorize
    final category = categorizeTransaction(merchantName, text);

    return Receipt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      merchantName: merchantName,
      amount: amount,
      date: date,
      category: category,
      imagePath: imagePath,
      items: items,
      paymentMethod: 'Credit Card',
    );
  }

  static double _extractAmount(List<String> lines) {
    // Look for "TOTAL", "AMOUNT", "BALANCE" followed by number
    final patterns = [
      RegExp(r'(?:total|amount|balance|sum)[\s:]*\$?\s*(\d+[.,]\d{2})',
          caseSensitive: false),
      RegExp(r'\$\s*(\d+[.,]\d{2})'),
      RegExp(r'(\d+[.,]\d{2})\s*(?:total|amount)', caseSensitive: false),
    ];

    for (final line in lines.reversed) {
      for (final pattern in patterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          final amountStr = match.group(1)?.replaceAll(',', '.') ?? '0';
          final amount = double.tryParse(amountStr);
          if (amount != null && amount > 0) return amount;
        }
      }
    }

    return 0.0;
  }

  static DateTime _extractDate(List<String> lines) {
    final datePatterns = [
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})'),
      RegExp(r'(\d{2,4})[/-](\d{1,2})[/-](\d{1,2})'),
    ];

    for (final line in lines.take(5)) {
      for (final pattern in datePatterns) {
        final match = pattern.firstMatch(line);
        if (match != null) {
          try {
            int a = int.parse(match.group(1)!);
            int b = int.parse(match.group(2)!);
            int c = int.parse(match.group(3)!);

            int year, month, day;
            if (c > 31) {
              year = c < 100 ? c + 2000 : c;
              month = a;
              day = b;
            } else {
              year =
                  a > 31 ? (a < 100 ? a + 2000 : a) : (c < 100 ? c + 2000 : c);
              month = a <= 12 ? a : b;
              day = b <= 31 ? b : c;
            }

            return DateTime(year, month, day);
          } catch (e) {
            continue;
          }
        }
      }
    }

    return DateTime.now();
  }

  static List<ReceiptItem> _extractItems(List<String> lines) {
    final items = <ReceiptItem>[];
    final itemPattern = RegExp(r'(.+?)\s+\$?\s*(\d+[.,]\d{2})');

    for (final line in lines) {
      if (line.toLowerCase().contains('total') ||
          line.toLowerCase().contains('subtotal')) continue;

      final match = itemPattern.firstMatch(line);
      if (match != null) {
        final name = match.group(1)?.trim() ?? '';
        final priceStr = match.group(2)?.replaceAll(',', '.') ?? '0';
        final price = double.tryParse(priceStr) ?? 0.0;

        if (name.length > 2 && price > 0 && price < 500) {
          items.add(ReceiptItem(
            name: name,
            price: price,
            quantity: 1,
          ));
        }
      }
    }

    return items.take(15).toList();
  }

  static String categorizeTransaction(
      String merchantName, String? description) {
    final text =
        '${merchantName.toLowerCase()} ${description?.toLowerCase() ?? ''}';

    final categories = {
      'Groceries': [
        'grocery',
        'supermarket',
        'walmart',
        'target',
        'costco',
        'market'
      ],
      'Dining': [
        'restaurant',
        'cafe',
        'coffee',
        'food',
        'pizza',
        'burger',
        'diner'
      ],
      'Transportation': [
        'gas',
        'fuel',
        'uber',
        'lyft',
        'taxi',
        'transit',
        'parking'
      ],
      'Entertainment': [
        'movie',
        'theater',
        'cinema',
        'game',
        'netflix',
        'spotify'
      ],
      'Healthcare': [
        'doctor',
        'hospital',
        'pharmacy',
        'medical',
        'clinic',
        'health'
      ],
      'Utilities': [
        'electric',
        'water',
        'internet',
        'phone',
        'utility',
        'cable'
      ],
      'Shopping': ['store', 'shop', 'amazon', 'mall', 'retail'],
    };

    for (final entry in categories.entries) {
      if (entry.value.any((keyword) => text.contains(keyword))) {
        return entry.key;
      }
    }

    return 'Other';
  }

  static List<String> getCategories() {
    return [
      'Groceries',
      'Dining',
      'Shopping',
      'Transportation',
      'Entertainment',
      'Healthcare',
      'Utilities',
      'Other',
    ];
  }
}
