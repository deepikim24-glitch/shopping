import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../screens/cart_screen.dart';

/// App bar cart icon with a live item-count badge.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) => IconButton(
        tooltip: 'Cart',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CartScreen()),
        ),
        icon: Badge(
          isLabelVisible: state.totalCount > 0,
          label: Text('${state.totalCount}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}
