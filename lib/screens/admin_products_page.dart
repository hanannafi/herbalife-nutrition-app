
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'admin_orders_page.dart';
class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() =>
      _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  List<Product> products = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getProducts();

      if (!mounted) return;

      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> showProductForm({Product? product}) async {
    final formKey = GlobalKey<FormState>();

    final nameController =
    TextEditingController(text: product?.name ?? '');
    final categoryController =
    TextEditingController(text: product?.category ?? '');
    final descriptionController =
    TextEditingController(text: product?.description ?? '');
    final priceController =
    TextEditingController(text: product?.price.toString() ?? '');
    final stockController =
    TextEditingController(text: product?.stock.toString() ?? '');
    final imageController =
    TextEditingController(text: product?.image ?? '');

    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                product == null ? 'Tambah Produk' : 'Edit Produk',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      buildField(nameController, 'Nama Produk'),
                      buildField(categoryController, 'Kategori'),
                      buildField(
                        descriptionController,
                        'Deskripsi',
                        maxLines: 3,
                      ),
                      buildField(
                        priceController,
                        'Harga',
                        isNumber: true,
                      ),
                      buildField(
                        stockController,
                        'Stok',
                        isNumber: true,
                      ),
                      buildField(imageController, 'URL Gambar'),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    setDialogState(() => isSaving = true);

                    try {
                      final name = nameController.text.trim();
                      final category =
                      categoryController.text.trim();
                      final description =
                      descriptionController.text.trim();
                      final price =
                      int.parse(priceController.text.trim());
                      final stock =
                      int.parse(stockController.text.trim());
                      final image =
                      imageController.text.trim().isEmpty
                          ? null
                          : imageController.text.trim();

                      if (product == null) {
                        await ApiService.createProduct(
                          name: name,
                          category: category,
                          description: description,
                          price: price,
                          stock: stock,
                          image: image,
                        );
                      } else {
                        await ApiService.updateProduct(
                          id: product.id,
                          name: name,
                          category: category,
                          description: description,
                          price: price,
                          stock: stock,
                          image: image,
                        );
                      }

                      if (!mounted) return;

                      Navigator.pop(dialogContext);
                      await loadProducts();

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            product == null
                                ? 'Produk berhasil ditambahkan'
                                : 'Produk berhasil diperbarui',
                          ),
                        ),
                      );
                    } catch (e) {
                      setDialogState(() => isSaving = false);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menyimpan: $e'),
                        ),
                      );
                    }
                  },
                  child: isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
    imageController.dispose();
  }

  Widget buildField(
      TextEditingController controller,
      String label, {
        bool isNumber = false,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          if (isNumber && int.tryParse(value.trim()) == null) {
            return '$label harus berupa angka';
          }

          return null;
        },
      ),
    );
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Yakin ingin menghapus ${product.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.deleteProduct(product.id);

      if (!mounted) return;

      await loadProducts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Produk'),
        actions: [
          IconButton(
            tooltip: 'Daftar Pesanan',
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminOrdersPage(),
                ),
              );
            },
          ),
          IconButton(
            onPressed: loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductForm(),
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadProducts,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      )
          : products.isEmpty
          ? const Center(
        child: Text('Belum ada produk'),
      )
          : RefreshIndicator(
        onRefresh: loadProducts,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${product.category}\n'
                      'Harga: Rp ${product.price}\n'
                      'Stok: ${product.stock}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      showProductForm(product: product);
                    } else if (value == 'delete') {
                      deleteProduct(product);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Hapus'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

