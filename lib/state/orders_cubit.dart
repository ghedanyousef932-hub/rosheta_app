import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../data/local_store.dart';
import '../data/models.dart';

class OrdersState extends Equatable {
  const OrdersState({required this.orders, this.loaded = false});

  final List<Order> orders;
  final bool loaded;

  OrdersState copyWith({List<Order>? orders, bool? loaded}) {
    return OrdersState(
      orders: orders ?? this.orders,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [orders, loaded];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(const OrdersState(orders: [])) {
    _load();
  }

  Future<void> _load() async {
    final raw = await LocalStore.readList(StorageKeys.orders);
    final orders = raw.map(Order.fromJson).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (!isClosed) emit(state.copyWith(orders: orders, loaded: true));
  }

  Future<void> _persist() async {
    await LocalStore.saveList(
      StorageKeys.orders,
      state.orders.map((e) => e.toJson()).toList(),
    );
  }

  Future<Order> addOrder(Order order) async {
    emit(state.copyWith(orders: [order, ...state.orders]));
    await _persist();
    return order;
  }

  Future<void> updateStatus(String orderId, String status) async {
    emit(state.copyWith(
      orders: [
        for (final o in state.orders)
          if (o.id == orderId)
            Order(
              id: o.id,
              createdAt: o.createdAt,
              items: o.items,
              name: o.name,
              phone: o.phone,
              address: o.address,
              notes: o.notes,
              paymentMethod: o.paymentMethod,
              status: status,
              hasPrescription: o.hasPrescription,
              paymentRef: o.paymentRef,
            )
          else
            o,
      ],
    ));
    await _persist();
  }
}

class UserProfile extends Equatable {
  const UserProfile({
    this.name = '',
    this.phone = '',
    this.address = '',
  });

  final String name;
  final String phone;
  final String address;

  UserProfile copyWith({String? name, String? phone, String? address}) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toJson() =>
      {'name': name, 'phone': phone, 'address': address};

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
      );

  @override
  List<Object?> get props => [name, phone, address];
}

class ProfileCubit extends Cubit<UserProfile> {
  ProfileCubit() : super(const UserProfile()) {
    _load();
  }

  Future<void> _load() async {
    final raw = await LocalStore.readMap(StorageKeys.profile);
    if (raw != null && !isClosed) emit(UserProfile.fromJson(raw));
  }

  Future<void> update({String? name, String? phone, String? address}) async {
    emit(state.copyWith(name: name, phone: phone, address: address));
    await LocalStore.saveMap(StorageKeys.profile, state.toJson());
  }
}
