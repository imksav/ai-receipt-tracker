class Receipt {
  final String id;
  final String merchantName;
  final double amount;
  final DateTime date;
  final String category;
  final String? imagePath;
  final List<ReceiptItem> items;
  final String? notes;
  final String paymentMethod;

  Receipt({
    required this.id,
    required this.merchantName,
    required this.amount,
    required this.date,
    required this.category,
    this.imagePath,
    this.items = const [],
    this.notes,
    this.paymentMethod = 'Cash',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchantName': merchantName,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
      'imagePath': imagePath,
      'items': items.map((item) => item.toJson()).toList(),
      'notes': notes,
      'paymentMethod': paymentMethod,
    };
  }

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'] as String,
      merchantName: json['merchantName'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String,
      imagePath: json['imagePath'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => ReceiptItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      notes: json['notes'] as String?,
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
    );
  }

  Receipt copyWith({
    String? id,
    String? merchantName,
    double? amount,
    DateTime? date,
    String? category,
    String? imagePath,
    List<ReceiptItem>? items,
    String? notes,
    String? paymentMethod,
  }) {
    return Receipt(
      id: id ?? this.id,
      merchantName: merchantName ?? this.merchantName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class ReceiptItem {
  final String name;
  final double price;
  final int quantity;

  ReceiptItem({
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    return ReceiptItem(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int? ?? 1,
    );
  }
}
