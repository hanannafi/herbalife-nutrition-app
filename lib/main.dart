import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/product_model.dart';
import 'screens/auth_page.dart';
import 'screens/admin_products_page.dart';
import 'services/api_service.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const HerbalifeApp());
}

// ============================================================
// THEME & HELPERS
// ============================================================

const Color primaryGreen = Color(0xFF23864B);
const Color darkGreen = Color(0xFF14532D);
const Color lightGreen = Color(0xFFE8F4EB);
const Color pageBackground = Color(0xFFF7FAF7);
const Color textDark = Color(0xFF203329);

String formatRupiah(int price) {
  final value = price.toString();
  final result = StringBuffer();

  for (int i = 0; i < value.length; i++) {
    result.write(value[i]);
    final remaining = value.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      result.write('.');
    }
  }

  return 'Rp$result';
}

Widget productImage(Product product, {double size = 100}) {
  final imageUrl = product.image;

  if (imageUrl == null || imageUrl.trim().isEmpty) {
    return Icon(product.icon, color: primaryGreen, size: size * 0.55);
  }

  return Image.network(
    imageUrl,
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stackTrace) {
      return Icon(product.icon, color: primaryGreen, size: size * 0.55);
    },
  );
}

List<Product> products = [];

class HerbalifeApp extends StatelessWidget {
  const HerbalifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Herbalife Nutrition',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen),
        scaffoldBackgroundColor: pageBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBackground,
          foregroundColor: darkGreen,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE5EEE7)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryGreen, width: 1.4),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ============================================================
// AUTH GATE - SUPABASE AUTH TETAP DIPERTAHANKAN
// ============================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return HomePage(
            onLogout: () async {
              await Supabase.instance.client.auth.signOut();
            },
          );
        }

        return AuthPage(
          onLoginSuccess: () {
            // AuthGate otomatis memperbarui halaman melalui stream Supabase.
          },
        );
      },
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatefulWidget {
  final VoidCallback onLogout;

  const HomePage({super.key, required this.onLogout});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoadingProducts = true;
  String? productError;

  int selectedIndex = 0;
  String selectedCategory = 'Semua';
  String searchQuery = '';

  final Map<int, int> cart = {};

  final List<String> categories = [
  'Semua',
  'Nutrisi',
  'Protein',
  'Minuman',
];

  final List<IconData> categoryIcons = [
    Icons.grid_view_rounded,
    Icons.local_drink_outlined,
    Icons.fitness_center_rounded,
    Icons.emoji_food_beverage_outlined,
    Icons.water_drop_outlined,
    Icons.cookie_outlined,
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (mounted) {
      setState(() {
        isLoadingProducts = true;
        productError = null;
      });
    }

    try {
      final data = await ApiService.getProducts();

      if (!mounted) return;

      setState(() {
        products = data is List<Product>
            ? data
            : (data as List)
                  .map((item) => Product.fromJson(item as Map<String, dynamic>))
                  .toList();
        isLoadingProducts = false;
        productError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingProducts = false;
        productError = e.toString();
      });
    }
  }

  int get totalItems => cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get totalPrice {
    return cart.entries.fold(0, (sum, entry) {
      final product = products.firstWhere((p) => p.id == entry.key);
      return sum + product.price * entry.value;
    });
  }

  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ditambahkan ke keranjang'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        backgroundColor: darkGreen,
      ),
    );
  }

  void increaseQuantity(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });
  }

  void decreaseQuantity(Product product) {
    setState(() {
      final quantity = cart[product.id] ?? 0;
      if (quantity <= 1) {
        cart.remove(product.id);
      } else {
        cart[product.id] = quantity - 1;
      }
    });
  }

  void removeProduct(Product product) {
    setState(() {
      cart.remove(product.id);
    });
  }

  List<Product> get filteredProducts {
  return products.where((product) {
    final matchesCategory = selectedCategory == 'Semua' ||
        product.category.toLowerCase().trim() ==
            selectedCategory.toLowerCase().trim();

    final matchesSearch = product.name
        .toLowerCase()
        .contains(searchQuery.toLowerCase());

    return matchesCategory && matchesSearch;
  }).toList();
}

  // ----------------------------------------------------------
  // REUSABLE SECTION HEADER
  // ----------------------------------------------------------

  Widget sectionHeading(
    String title, {
    String action = '',
    VoidCallback? onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: darkGreen,
          ),
        ),
        if (action.isNotEmpty)
          TextButton(
            onPressed: onAction,
            child: Text(
              action,
              style: const TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  // ----------------------------------------------------------
  // PRODUCT STATUS
  // ----------------------------------------------------------

  Widget buildProductStatus() {
    if (isLoadingProducts) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: CircularProgressIndicator(color: primaryGreen),
        ),
      );
    }

    if (productError != null) {
      return Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'Produk belum dapat dimuat',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              productError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: loadProducts,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: FilledButton.styleFrom(backgroundColor: primaryGreen),
            ),
          ],
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.all(24),
      child: Text(
        'Belum ada produk. Tambahkan produk melalui REST API terlebih dahulu.',
        textAlign: TextAlign.center,
      ),
    );
  }

  // ----------------------------------------------------------
  // HOME / BERANDA
  // ----------------------------------------------------------

  Widget buildHome() {
    final featured = filteredProducts.take(4).toList();

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: loadProducts,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: lightGreen,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    color: primaryGreen,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HERBALIFE',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'N U T R I T I O N',
                      style: TextStyle(
                        color: primaryGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: loadProducts,
                  icon: const Icon(Icons.refresh_rounded, color: primaryGreen),
                  tooltip: 'Muat ulang',
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() => selectedIndex = 2);
                      },
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        color: darkGreen,
                      ),
                    ),
                    if (totalItems > 0)
                      Positioned(
                        right: 3,
                        top: 2,
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: Colors.red,
                          child: Text(
                            '$totalItems',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Welcome to Herbalife 👋',
              style: TextStyle(fontSize: 17, color: textDark),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nutrition for a Better Life',
              style: TextStyle(
                fontSize: 25,
                height: 1.15,
                color: primaryGreen,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Temukan produk nutrisi pilihanmu.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),

            const SizedBox(height: 19),

            // Search shortcut
            InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => setState(() => selectedIndex = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFE5EEE7)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: primaryGreen, size: 25),
                    SizedBox(width: 11),
                    Text(
                      'Cari produk Herbalife...',
                      style: TextStyle(color: Colors.black45, fontSize: 14),
                    ),
                    Spacer(),
                    Icon(Icons.tune_rounded, color: primaryGreen),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            sectionHeading('Kategori Produk'),
            const SizedBox(height: 13),

            SizedBox(
              height: 102,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected = selectedCategory == category;

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => openCatalog(category: category),
                    child: SizedBox(
                      width: 69,
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: selected ? primaryGreen : lightGreen,
                              borderRadius: BorderRadius.circular(19),
                            ),
                            child: Icon(
                              categoryIcons[index],
                              color: selected ? Colors.white : primaryGreen,
                              size: 27,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: selected ? primaryGreen : textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Promotional banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9CCC65),
                    Color(0xFF43A047),
                    Color(0xFF14532D),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -18,
                    top: 2,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 142,
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'HIDUP SEHAT, LEBIH BAIK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Herbalife Nutrition',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Temukan pilihan nutrisi untuk\nmendukung gaya hidup sehatmu.',
                        style: TextStyle(
                          color: Colors.white,
                          height: 1.45,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 15),
                      FilledButton(
                        onPressed: () => openCatalog(),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: darkGreen,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                        ),
                        child: const Text(
                          'Belanja Sekarang  →',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            sectionHeading(
              'Produk Pilihan',
              action: 'Lihat Semua  →',
              onAction: () => openCatalog(),
            ),
            const SizedBox(height: 10),

            if (isLoadingProducts || productError != null || products.isEmpty)
              SizedBox(height: 190, child: buildProductStatus())
            else if (featured.isEmpty)
              const SizedBox(
                height: 130,
                child: Center(child: Text('Produk tidak ditemukan')),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: featured.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.66,
                ),
                itemBuilder: (context, index) => productCard(featured[index]),
              ),

            const SizedBox(height: 23),

            // Service information
            Container(
              padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ServiceItem(
                    icon: Icons.local_shipping_outlined,
                    label: 'Pengiriman\nCepat',
                  ),
                  _ServiceItem(
                    icon: Icons.verified_user_outlined,
                    label: 'Produk\nPilihan',
                  ),
                  _ServiceItem(
                    icon: Icons.support_agent_rounded,
                    label: 'Layanan\nPelanggan',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // PRODUCT CARD
  // ----------------------------------------------------------

  Widget productCard(Product product) {
    return Card(
      color: Colors.white,
      elevation: 1.5,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailPage(
                product: product,
                onAddToCart: () => addToCart(product),
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8F1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(child: productImage(product, size: 112)),
                    ),
                    Positioned(
                      left: 7,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: primaryGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Pilihan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              Text(
                product.category,
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatRupiah(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: primaryGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 35,
                child: FilledButton.icon(
                  onPressed: () => addToCart(product),
                  icon: const Icon(Icons.add_shopping_cart, size: 15),
                  label: const Text('Tambah', style: TextStyle(fontSize: 11)),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // CATALOG / PRODUK
  // ----------------------------------------------------------

  Widget buildCatalog() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: TextField(
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: const InputDecoration(
              hintText: 'Cari nama produk...',
              prefixIcon: Icon(Icons.search, color: primaryGreen),
              suffixIcon: Icon(Icons.tune, color: primaryGreen),
            ),
          ),
        ),
        SizedBox(
          height: 43,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                selectedColor: lightGreen,
                labelStyle: TextStyle(
                  color: selectedCategory == category
                      ? darkGreen
                      : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) {
                  setState(() => selectedCategory = category);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: isLoadingProducts || productError != null || products.isEmpty
              ? buildProductStatus()
              : filteredProducts.isEmpty
              ? const Center(child: Text('Produk tidak ditemukan'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemBuilder: (context, index) =>
                      productCard(filteredProducts[index]),
                ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // CART / KERANJANG
  // ----------------------------------------------------------

  Widget buildCart() {
    if (cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 115,
                height: 115,
                decoration: const BoxDecoration(
                  color: lightGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: primaryGreen,
                  size: 55,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Keranjang Masih Kosong',
                style: TextStyle(
                  fontSize: 19,
                  color: darkGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Yuk, temukan produk nutrisi favoritmu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => setState(() => selectedIndex = 1),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Mulai Belanja'),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryGreen,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            children: [
              const Text(
                'Keranjang Belanja',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '$totalItems item dipilih',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 14),
              ...cart.entries.map((entry) {
                final product = products.firstWhere((p) => p.id == entry.key);
                final quantity = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: const Color(0xFFE8EFE9)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(child: productImage(product, size: 68)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              formatRupiah(product.price),
                              style: const TextStyle(
                                color: primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                _QuantityButton(
                                  icon: Icons.remove,
                                  onTap: () => decreaseQuantity(product),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                _QuantityButton(
                                  icon: Icons.add,
                                  onTap: () => increaseQuantity(product),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => removeProduct(product),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 17, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
            boxShadow: [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 15,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Jumlah produk'),
                  Text('$totalItems item'),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    formatRupiah(totalPrice),
                    style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutPage(
                          totalItems: totalItems,
                          totalPrice: totalPrice,
                          cartItems: Map<int, int>.from(cart),
                          onOrderPlaced: () => setState(() => cart.clear()),
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Lanjut ke Checkout',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // PROFILE / PROFIL
  // ----------------------------------------------------------

  Widget buildProfile() {
    final user = Supabase.instance.client.auth.currentUser;
    final userName = user?.userMetadata?['full_name']?.toString();
    final displayName = (userName != null && userName.trim().isNotEmpty)
        ? userName
        : (user?.email?.split('@').first ?? 'Pengguna Herbalife');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryGreen, darkGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
          ),
          child: Column(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                displayName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                user?.email ?? 'Selamat datang di Herbalife Nutrition',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Member Herbalife Nutrition',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        const Text(
          'Akun Saya',
          style: TextStyle(
            color: darkGreen,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 11),
        _ProfileTile(
          icon: Icons.shopping_bag_outlined,
          title: 'Keranjang Belanja',
          subtitle: '$totalItems produk di keranjang',
          onTap: () => setState(() => selectedIndex = 2),
        ),
        _ProfileTile(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Admin Produk',
          subtitle: 'Kelola data produk Herbalife',
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminProductsPage()),
            );
            if (mounted) loadProducts();
          },
        ),
        _ProfileTile(
          icon: Icons.info_outline_rounded,
          title: 'Tentang Aplikasi',
          subtitle: 'Informasi Herbalife Nutrition',
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'Herbalife Nutrition',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Aplikasi e-commerce produk nutrisi.',
            );
          },
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            showDialog(
              context: context,
              builder: (dialogContext) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text('Konfirmasi Logout'),
                content: const Text('Apakah kamu yakin ingin keluar?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      widget.onLogout();
                    },
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar dari Akun'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // MAIN NAVIGATION
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Herbalife Nutrition',
      'Katalog Produk',
      'Keranjang Belanja',
      'Profil Saya',
    ];

    return Scaffold(
      appBar: selectedIndex == 0
          ? null
          : AppBar(
              title: Text(
                titles[selectedIndex],
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              actions: [
                if (selectedIndex == 1)
                  IconButton(
                    onPressed: loadProducts,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
      body: IndexedStack(
        index: selectedIndex,
        children: [buildHome(), buildCatalog(), buildCart(), buildProfile()],
      ),
      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: Colors.white,
        indicatorColor: lightGreen,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: primaryGreen),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: primaryGreen),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: _CartNavIcon(count: totalItems),
            selectedIcon: _CartNavIcon(count: totalItems, selected: true),
            label: 'Keranjang',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: primaryGreen),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SMALL REUSABLE WIDGETS
// ============================================================

class _ServiceItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ServiceItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: primaryGreen, size: 25),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: darkGreen,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: lightGreen,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: primaryGreen, size: 17),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFE8EFE9)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: primaryGreen),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}

class _CartNavIcon extends StatelessWidget {
  final int count;
  final bool selected;

  const _CartNavIcon({required this.count, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          Icons.shopping_cart_outlined,
          color: selected ? primaryGreen : null,
        ),
        if (count > 0)
          Positioned(
            right: -9,
            top: -7,
            child: Container(
              padding: const EdgeInsets.all(3),
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ============================================================
// PRODUCT DETAIL
// ============================================================

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(title: const Text('Detail Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(child: productImage(product, size: 230)),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                product.category,
                style: const TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              formatRupiah(product.price),
              style: const TextStyle(
                color: primaryGreen,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 23),
            const Text(
              'Deskripsi Produk',
              style: TextStyle(
                color: darkGreen,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  onAddToCart();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Tambah ke Keranjang'),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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

// ============================================================
// CHECKOUT - API CALL TETAP SAMA
// ============================================================

class CheckoutPage extends StatefulWidget {
  final int totalItems;
  final int totalPrice;
  final Map<int, int> cartItems;
  final VoidCallback onOrderPlaced;

  const CheckoutPage({
    super.key,
    required this.totalItems,
    required this.totalPrice,
    required this.cartItems,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  String paymentMethod = 'Transfer Bank';
  bool isProcessing = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> submitOrder() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty) {
      showMessage('Nama lengkap harus diisi.');
      return;
    }
    if (phone.isEmpty) {
      showMessage('Nomor telepon harus diisi.');
      return;
    }

    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length < 10 || phoneDigits.length > 15) {
      showMessage('Nomor telepon tidak valid.');
      return;
    }
    if (address.isEmpty) {
      showMessage('Alamat pengiriman harus diisi.');
      return;
    }

    setState(() => isProcessing = true);

    try {
      final items = widget.cartItems.entries.map((entry) {
        return {'product_id': entry.key, 'quantity': entry.value};
      }).toList();

      final result = await ApiService.createOrder(
        customerName: name,
        phone: phone,
        address: address,
        paymentMethod: paymentMethod,
        items: items,
      );

      if (!mounted) return;

      widget.onOrderPlaced();
      setState(() => isProcessing = false);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: primaryGreen,
            size: 58,
          ),
          title: const Text('Pesanan Berhasil'),
          content: Text(
            'Pesanan berhasil disimpan ke database.\n\n'
            'ID Pesanan: ${result['order_id']}\n'
            'Total: ${formatRupiah(widget.totalPrice)}',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(backgroundColor: primaryGreen),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isProcessing = false);
      showMessage('Gagal membuat pesanan: $e');
    }
  }

  Widget checkoutLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, color: darkGreen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ringkasan Pesanan',
            style: TextStyle(
              color: darkGreen,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ...widget.cartItems.entries.map((entry) {
            final product = products.firstWhere((p) => p.id == entry.key);
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: SizedBox(
                  width: 48,
                  height: 48,
                  child: productImage(product, size: 45),
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Jumlah: ${entry.value}'),
                trailing: Text(
                  formatRupiah(product.price * entry.value),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          checkoutLabel('Nama Lengkap'),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Masukkan nama lengkap',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          checkoutLabel('Nomor Telepon'),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: 'Masukkan nomor telepon',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 16),
          checkoutLabel('Alamat Pengiriman'),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Masukkan alamat lengkap',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          checkoutLabel('Metode Pembayaran'),
          DropdownButtonFormField<String>(
            value: paymentMethod,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.payment_outlined),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Transfer Bank',
                child: Text('Transfer Bank'),
              ),
              DropdownMenuItem(
                value: 'COD',
                child: Text('Bayar di Tempat (COD)'),
              ),
              DropdownMenuItem(value: 'E-Wallet', child: Text('E-Wallet')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => paymentMethod = value);
              }
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Jumlah Produk'),
                    Text('${widget.totalItems} produk'),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pembayaran',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      formatRupiah(widget.totalPrice),
                      style: const TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Pembayaran: $paymentMethod',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: isProcessing ? null : submitOrder,
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isProcessing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Buat Pesanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
