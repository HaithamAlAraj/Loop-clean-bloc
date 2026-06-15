import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/category_model.dart';
import '../data/models/store_model.dart';

sealed class StoresState {
  const StoresState();
}

class StoresInitial extends StoresState {
  const StoresInitial();
}

class StoresLoading extends StoresState {
  const StoresLoading();
}

class StoresLoaded extends StoresState {
  final List<StoreModel> stores;
  const StoresLoaded(this.stores);
}

class StoresError extends StoresState {
  final String message;
  const StoresError(this.message);
}

class StoresCubit extends Cubit<StoresState> {
  StoresCubit() : super(const StoresInitial());

  void setStores(List<StoreModel> stores) {
    emit(StoresLoaded(stores));
  }

  void addStores(List<StoreModel> stores) {
    final current = state;
    if (current is StoresLoaded) {
      emit(StoresLoaded([...current.stores, ...stores]));
    } else {
      emit(StoresLoaded(stores));
    }
  }

  void updateStore(StoreModel store) {
    final current = state;
    if (current is! StoresLoaded) return;
    final index = current.stores.indexWhere((s) => s.id == store.id);
    if (index == -1) return;
    final updated = [...current.stores];
    updated[index] = store;
    emit(StoresLoaded(updated));
  }

  StoreModel? storeById(String id) {
    final current = state;
    if (current is! StoresLoaded) return null;
    try {
      return current.stores.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  StoreModel? storeByName(String name) {
    final current = state;
    if (current is! StoresLoaded) return null;
    try {
      return current.stores.firstWhere(
        (s) => s.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  String storeName(String? storeId) {
    if (storeId == null) return 'Store';
    return storeById(storeId)?.name ?? 'Store';
  }

  List<StoreModel> getFilteredStores(
    String query, {
    List<CategoryModel> selectedCategories = const [],
  }) {
    final current = state;
    if (current is! StoresLoaded) return [];
    final lowerQuery = query.trim().toLowerCase();
    return current.stores.where((store) {
      final matchesQuery =
          lowerQuery.isEmpty ||
          store.name.toLowerCase().contains(lowerQuery) ||
          (store.categoryName?.toLowerCase().contains(lowerQuery) ?? false);
      final matchesCategory =
          selectedCategories.isEmpty ||
          selectedCategories.every(
            (cat) =>
                store.categoryName?.toLowerCase() == cat.name.toLowerCase(),
          );
      return matchesQuery && matchesCategory;
    }).toList();
  }

  void setLoading() => emit(const StoresLoading());

  void setError(String message) => emit(StoresError(message));

  void clearStores() => emit(const StoresInitial());
}
