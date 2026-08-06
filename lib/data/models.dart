import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../core/constants.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      colorValue: json['colorValue'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'emoji': emoji, 'colorValue': colorValue};
  }

  @override
  List<Object?> get props => [id, name, emoji, colorValue];
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    this.oldPrice,
    required this.unit,
    required this.description,
    this.isRx = false,
    required this.emoji,
    this.tags = const [],
  });

  final String id;
  final String name;
  final String categoryId;
  final double price;
  final double? oldPrice;
  final String unit;
  final String description;
  final bool isRx;
  final String emoji;
  final List<String> tags;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      price: (json['price'] as num).toDouble(),
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      unit: json['unit'] as String,
      description: json['description'] as String,
      isRx: json['isRx'] as bool? ?? false,
      emoji: json['emoji'] as String,
      tags: (json['tags'] as List<dynamic>? ?? []).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'oldPrice': oldPrice,
      'unit': unit,
      'description': description,
      'isRx': isRx,
      'emoji': emoji,
      'tags': tags,
    };
  }

  @override
  List<Object?> get props =>
      [id, name, categoryId, price, oldPrice, unit, description, isRx, emoji, tags];
}

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.name,
    required this.emoji,
    required this.price,
    required this.unit,
    required this.isRx,
    required this.qty,
  });

  final String productId;
  final String name;
  final String emoji;
  final double price;
  final String unit;
  final bool isRx;
  final int qty;

  double get total => price * qty;

  bool get requiresRx => isRx;

  CartItem copyWith({int? qty}) {
    return CartItem(
      productId: productId,
      name: name,
      emoji: emoji,
      price: price,
      unit: unit,
      isRx: isRx,
      qty: qty ?? this.qty,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
      isRx: json['isRx'] as bool? ?? false,
      qty: json['qty'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'emoji': emoji,
      'price': price,
      'unit': unit,
      'isRx': isRx,
      'qty': qty,
    };
  }

  @override
  List<Object?> get props =>
      [productId, name, emoji, price, unit, isRx, qty];
}

class Order extends Equatable {
  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.name,
    required this.phone,
    required this.address,
    this.notes = '',
    required this.paymentMethod,
    required this.status,
    this.hasPrescription = false,
    this.paymentRef,
  });

  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final String name;
  final String phone;
  final String address;
  final String notes;
  final String paymentMethod;
  final String status;
  final bool hasPrescription;
  final String? paymentRef;

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.total);

  bool get freeDelivery => subtotal >= AppConfig.freeDeliveryAbove;

  double get deliveryFee => freeDelivery ? 0 : AppConfig.deliveryFee;

  double get total => subtotal + deliveryFee;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      notes: json['notes'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String,
      status: json['status'] as String,
      hasPrescription: json['hasPrescription'] as bool? ?? false,
      paymentRef: json['paymentRef'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
      'name': name,
      'phone': phone,
      'address': address,
      'notes': notes,
      'paymentMethod': paymentMethod,
      'status': status,
      'hasPrescription': hasPrescription,
      'paymentRef': paymentRef,
    };
  }

  @override
  List<Object?> get props => [
        id, createdAt, items, name, phone, address, notes,
        paymentMethod, status, hasPrescription, paymentRef,
      ];
}

class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.phone,
    this.hours = '',
    this.is24h = false,
    required this.lat,
    required this.lng,
    required this.emoji,
  });

  final String id;
  final String name;
  final String area;
  final String address;
  final String phone;
  final String hours;
  final bool is24h;
  final double lat;
  final double lng;
  final String emoji;

  @override
  List<Object?> get props =>
      [id, name, area, address, phone, hours, is24h, lat, lng, emoji];
}

Map<String, dynamic> decode(String source) =>
    jsonDecode(source) as Map<String, dynamic>;

List<Map<String, dynamic>> decodeList(String source) =>
    (jsonDecode(source) as List<dynamic>).cast<Map<String, dynamic>>();
