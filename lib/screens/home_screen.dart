import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/product/product_bloc.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isGrid = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final bloc = context.read<ProductBloc>();
    final completer = Completer<void>();
    bloc.add(ProductsRefreshed(completer));
    await completer.future;
    if (!mounted) return;
    if (bloc.state.refreshFailed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text("Couldn't refresh. Showing previous results."),
        ));
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // updates the clear button
    context.read<ProductBloc>().add(ProductSearchChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            tooltip: _isGrid ? 'Show as list' : 'Show as grid',
            onPressed: () => setState(() => _isGrid = !_isGrid),
            icon: Icon(_isGrid
                ? Icons.view_list_outlined
                : Icons.grid_view_outlined),
          ),
          const CartButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products by name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: _buildContent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProductState state) {
    switch (state.status) {
      case ProductStatus.initial:
      case ProductStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case ProductStatus.failure:
        return _MessageView(
          icon: Icons.cloud_off_outlined,
          title: 'Something went wrong',
          subtitle: state.errorMessage,
          actionLabel: 'Retry',
          onAction: () => context.read<ProductBloc>().add(ProductsRequested()),
          onRefresh: _refresh,
        );

      case ProductStatus.success:
        final items = state.filtered;
        if (items.isEmpty) {
          final searching = state.query.trim().isNotEmpty;
          return _MessageView(
            icon: searching ? Icons.search_off : Icons.inventory_2_outlined,
            title: searching ? 'No products found' : 'No products available',
            subtitle: searching
                ? 'Nothing matches "${state.query.trim()}". Try another name.'
                : 'Pull down to refresh.',
            onRefresh: _refresh,
          );
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: _isGrid
              ? GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) =>
                      ProductCard(product: items[i], isGrid: true),
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, i) =>
                      ProductCard(product: items[i], isGrid: false),
                ),
        );
    }
  }
}

/// Centered message (error / empty) that still supports pull-to-refresh.
class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Future<void> Function() onRefresh;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.onRefresh,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: constraints.maxHeight,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(title,
                          style: Theme.of(context).textTheme.titleMedium),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!, textAlign: TextAlign.center),
                      ],
                      if (actionLabel != null) ...[
                        const SizedBox(height: 16),
                        FilledButton(
                            onPressed: onAction, child: Text(actionLabel!)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
