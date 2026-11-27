import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';

// ---------- Events ----------
abstract class CartEvent {}

/// Adds the product, or increases its quantity if it is already in the cart.
class CartItemAdded extends CartEvent {
  final Product product;
  CartItemAdded(this.product);
}

/// Decreases quantity. Never goes below 1 (use CartItemRemoved to remove).
class CartItemDecremented extends CartEvent {
  final Product product;
  CartItemDecremented(this.product);
}

class CartItemRemoved extends CartEvent {
  final Product product;
  CartItemRemoved(this.product);
}

class CartCleared extends CartEvent {}

// ---------- State ----------
class CartState {
  final List<CartItem> items;
  const CartState({this.items = const []});

  int get totalCount => items.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => items.fold(0.0, (sum, i) => sum + i.total);

  int quantityOf(Product p) {
    final index = items.indexWhere((i) => i.product == p);
    return index == -1 ? 0 : items[index].quantity;
  }
}

// ---------- Bloc ----------
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<CartItemAdded>(_onAdded);
    on<CartItemDecremented>(_onDecremented);
    on<CartItemRemoved>(_onRemoved);
    on<CartCleared>((_, emit) => emit(const CartState()));
  }

  void _onAdded(CartItemAdded event, Emitter<CartState> emit) {
    final items = [...state.items];
    final i = items.indexWhere((it) => it.product == event.product);
    if (i == -1) {
      items.add(CartItem(product: event.product));
    } else {
      items[i] = items[i].copyWith(quantity: items[i].quantity + 1);
    }
    emit(CartState(items: items));
  }

  void _onDecremented(CartItemDecremented event, Emitter<CartState> emit) {
    final items = [...state.items];
    final i = items.indexWhere((it) => it.product == event.product);
    if (i == -1 || items[i].quantity <= 1) return;
    items[i] = items[i].copyWith(quantity: items[i].quantity - 1);
    emit(CartState(items: items));
  }

  void _onRemoved(CartItemRemoved event, Emitter<CartState> emit) {
    emit(CartState(
        items:
            state.items.where((it) => it.product != event.product).toList()));
  }
}
