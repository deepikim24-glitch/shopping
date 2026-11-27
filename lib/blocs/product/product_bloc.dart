import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/product_repository.dart';
import '../../models/product.dart';

// ---------- Events ----------
abstract class ProductEvent {}

/// First load (shows a full-screen spinner).
class ProductsRequested extends ProductEvent {}

/// Pull-to-refresh. The completer lets RefreshIndicator know when to stop.
class ProductsRefreshed extends ProductEvent {
  final Completer<void> completer;
  ProductsRefreshed(this.completer);
}

class ProductSearchChanged extends ProductEvent {
  final String query;
  ProductSearchChanged(this.query);
}

// ---------- State ----------
enum ProductStatus { initial, loading, success, failure }

class ProductState {
  final ProductStatus status;
  final List<Product> products;
  final String query;
  final String? errorMessage;
  final bool refreshFailed;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.query = '',
    this.errorMessage,
    this.refreshFailed = false,
  });

  /// Search by product name (case-insensitive).
  List<Product> get filtered {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products.where((p) => p.title.toLowerCase().contains(q)).toList();
  }

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    String? query,
    String? errorMessage,
    bool clearError = false,
    bool? refreshFailed,
  }) =>
      ProductState(
        status: status ?? this.status,
        products: products ?? this.products,
        query: query ?? this.query,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        refreshFailed: refreshFailed ?? this.refreshFailed,
      );
}

// ---------- Bloc ----------
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  ProductBloc(this.repository) : super(const ProductState()) {
    on<ProductsRequested>(_onRequested);
    on<ProductsRefreshed>(_onRefreshed);
    on<ProductSearchChanged>((e, emit) => emit(state.copyWith(query: e.query)));
  }

  Future<void> _onRequested(
      ProductsRequested event, Emitter<ProductState> emit) async {
    emit(state.copyWith(status: ProductStatus.loading, clearError: true));
    try {
      final products = await repository.fetchProducts();
      emit(state.copyWith(status: ProductStatus.success, products: products));
    } catch (e) {
      emit(state.copyWith(
          status: ProductStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onRefreshed(
      ProductsRefreshed event, Emitter<ProductState> emit) async {
    emit(state.copyWith(refreshFailed: false));
    try {
      final products = await repository.fetchProducts();
      emit(state.copyWith(
        status: ProductStatus.success,
        products: products,
        clearError: true,
      ));
    } catch (e) {
      if (state.products.isEmpty) {
        emit(state.copyWith(
            status: ProductStatus.failure, errorMessage: e.toString()));
      } else {
        // Keep showing the previous list and let the UI show a snackbar.
        emit(state.copyWith(refreshFailed: true));
      }
    } finally {
      if (!event.completer.isCompleted) event.completer.complete();
    }
  }
}
