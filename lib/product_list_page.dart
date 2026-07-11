import 'package:flutter/material.dart';
import 'add_product.dart';
import 'product_service.dart';
import 'product.dart';

final ProductService service = ProductService();

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = service.getProducts();
  }

  void _reloadProducts() {
    setState(() {
      _productsFuture = service.getProducts();
    });
  }

  void _goToAddProduct() async {
    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddProductPage(service: service)),
    );

    if (added == true) {
      _reloadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product List')),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No products'));
          }

          final products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (_, i) {
              final p = products[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text(
                  'Final: ${p.finalPrice.toStringAsFixed(2)}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    bool success = await service.deleteProduct(p.id);
                    if (success) {
                      _reloadProducts();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddProduct,
        child: const Icon(Icons.add),
      ),
    );
  }
}