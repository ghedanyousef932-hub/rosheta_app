import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../data/local_store.dart';

class FavoritesState extends Equatable {
  const FavoritesState({required this.ids, this.loaded = false});

  final List<String> ids;
  final bool loaded;

  bool contains(String id) => ids.contains(id);

  FavoritesState copyWith({List<String>? ids, bool? loaded}) {
    return FavoritesState(ids: ids ?? this.ids, loaded: loaded ?? this.loaded);
  }

  @override
  List<Object?> get props => [ids, loaded];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(const FavoritesState(ids: [])) {
    _load();
  }

  Future<void> _load() async {
    final raw = await LocalStore.readList(StorageKeys.favorites);
    final ids = raw.map((e) => e['id'] as String).toList();
    if (!isClosed) emit(state.copyWith(ids: ids, loaded: true));
  }

  Future<void> _persist() async {
    await LocalStore.saveList(
      StorageKeys.favorites,
      state.ids.map((id) => {'id': id}).toList(),
    );
  }

  Future<void> toggle(String productId) async {
    final ids = state.contains(productId)
        ? state.ids.where((id) => id != productId).toList()
        : [...state.ids, productId];
    emit(state.copyWith(ids: ids));
    await _persist();
  }

  Future<void> remove(String productId) async {
    emit(state.copyWith(
      ids: state.ids.where((id) => id != productId).toList(),
    ));
    await _persist();
  }
}
