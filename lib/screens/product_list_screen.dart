import 'package:ecommerce_app/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/product_bloc.dart';
import '../blocs/product_event.dart';
import '../blocs/product_state.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_placeholder.dart';
import 'product_details_screen.dart';

class ProductListScreen extends StatefulWidget {
  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  int _page = 1;  // For pagination, but API doesn't support, so simulate load more if needed
  int _currentLimit = 10;  // Start with 10 products
  bool _hasMore = true;
  int _displayCount = 10;          // Start with 10 products

  @override
  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(FetchProducts());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent &&
          !_isLoadingMore &&
          _hasMore) {
        setState(() {
          _isLoadingMore = true;
          _currentLimit += 10;
        });

        // Simulate delay
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            _isLoadingMore = false;
            if (_currentLimit >= 20) _hasMore = false;  // Fake Store has ~20 products
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('E-Commerce App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              );
            },
          ),
          const SizedBox(width: 8), // Small padding
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: const BorderSide(color: Colors.blue, width: 2.0),
                ),
              ),
              onChanged: (value) => context.read<ProductBloc>().add(SearchProducts(value)),
            ),
          ),
          BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
              if (state is ProductLoaded) {
                final categories = ['All', ...state.categories];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: FilterChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() => _selectedCategory = category);
                              if (category == 'All') {
                                context.read<ProductBloc>().add(FetchProducts());
                              } else {
                                context.read<ProductBloc>().add(FilterByCategory(category));
                              }
                            },
                            selectedColor: Colors.blue[100],
                            checkmarkColor: Colors.blue,
                            backgroundColor: Colors.grey[200],
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.blue[800] : Colors.black87,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.0),
                              side: BorderSide(color: isSelected ? Colors.blue : Colors.transparent),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }
              return const SizedBox(height: 8.0); // Small space if not loaded
            },
          ),


          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 8,
                    itemBuilder: (_, __) =>  ShimmerPlaceholder(),
                  );
                }

                if (state is ProductError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'No Internet Connection',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please check your connection and try again',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          onPressed: () => context.read<ProductBloc>().add(FetchProducts()),
                        ),
                      ],
                    ),
                  );
                }

                if (state is ProductLoaded) {
                  final allProducts = state.products;
                  final displayedProducts = allProducts.take(_displayCount).toList();
                  final hasMore = _displayCount < allProducts.length;

                  return NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200 &&
                          !_isLoadingMore &&
                          hasMore) {
                        setState(() {
                          _isLoadingMore = true;
                        });

                        // Simulate loading delay
                        Future.delayed(const Duration(milliseconds: 1000), () {
                          if (mounted) {
                            setState(() {
                              _displayCount += 8;
                              if (_displayCount > allProducts.length) {
                                _displayCount = allProducts.length;
                              }
                              _isLoadingMore = false;
                            });
                          }
                        });
                      }
                      return false;
                    },
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: displayedProducts.length + (_isLoadingMore ? 4 : 0),
                      itemBuilder: (context, index) {
                        if (index < displayedProducts.length) {
                          final product = displayedProducts[index];
                          return ProductCard(
                            product: product,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailsScreen(product: product),
                              ),
                            ),
                          );
                        }
                        // Loading shimmer cards at bottom
                        return ShimmerPlaceholder();
                      },
                    ),
                  );
                }

                return const Center(child: Text('No products'));
              },
            ),
          ),
        ],
      ),
    );
  }
}