import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../data/catalog.dart';
import '../data/local_store.dart';
import '../data/models.dart';

class CartState extends Equatable {
  const CartState({required this.items, this.loaded = false});

  final List<CartItem> items;
  final bool loaded;

  int get count => items.fold(0, (sum, i) => sum + i.qty);
  double get subtotal => items.fold(0.0, (sum, i) => sum + i.total);
  bool get freeDelivery => subtotal >= AppConfig.freeDeliveryAbove;
  double get deliveryFee => freeDelivery ? 0 : AppConfig.deliveryFee;
  double get total => subtotal + deliveryFee;

  double get savings {
    var sum = 0.0;
    for (final i in items) {
      final p = Catalog.productById(i.productId);
      if (p.hasDiscount) {
        sum += (p.oldPrice! - p.price) * i.qty;
      }
    }
    return sum;
  }

  double get remainingForFreeDelivery {
    final left = AppConfig.freeDeliveryAbove - subtotal;
    return left > 0 ? left : 0;
  }

  CartItem? byId(String id) {
    for (final i in items) {
      if (i.productId == id) return i;
    }
    return null;
  }

  CartState copyWith({List<CartItem>? items, bool? loaded}) {
    return CartState(items: items ?? this.items, loaded: loaded ?? this.loaded);
  }

  @override
  List<Object?> get props => [items, loaded];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState(items: [])) {
    _load();
  }

  Future<void> _load() async {
    final raw = await LocalStore.readList(StorageKeys.cart);
    final items = raw.map(CartItem.fromJson).toList();
    if (!isClosed) emit(state.copyWith(items: items, loaded: true));
  }

  Future<void> _persist() async {
    await LocalStore.saveList(
      StorageKeys.cart,
      state.items.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> add(Product product, {int qty = 1}) async {
    final existing = state.byId(product.id);
    final List<CartItem> updated;
    if (existing != null) {
      updated = [
        for (final i in state.items)
          if (i.productId == product.id)
            i.copyWith(qty: i.qty + qty)
          else
            i,
      ];
    } else {
      updated = [
        ...state.items,
        CartItem(
          productId: product.id,
          name: product.name,
          emoji: product.emoji,
          price: product.price,
          unit: product.unit,
          isRx: product.isRx,
          qty: qty,
        ),
      ];
    }
    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> setQty(String productId, int qty) async {
    if (qty <= 0) return remove(productId);
    final updated = [
      for (final i in state.items)
        if (i.productId == productId) i.copyWith(qty: qty) else i,
    ];
    emit(state.copyWith(items: updated));
    await _persist();
  }

  Future<void> increment(String productId) async {
    final item = state.byId(productId);
    if (item == null) return;
    await setQty(productId, item.qty + 1);
  }

  Future<void> decrement(String productId) async {
    final item = state.byId(productId);
    if (item == null) return;
    if (item.qty <= 1) return remove(productId);
    await setQty(productId, item.qty - 1);
  }

  Future<void> remove(String productId) async {
    emit(state.copyWith(
      items: state.items.where((i) => i.productId != productId).toList(),
    ));
    await _persist();
  }

  Future<void> clear() async {
    emit(state.copyWith(items: []));
    await LocalStore.remove(StorageKeys.cart);
  }
}
