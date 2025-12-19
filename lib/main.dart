import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SportsMerchantApp());
}

// Fixed: Removed duplicate class declaration
class SportsMerchantApp extends StatefulWidget {
  const SportsMerchantApp({super.key});

  @override
  State<SportsMerchantApp> createState() => _SportsMerchantAppState();
}

class _SportsMerchantAppState extends State<SportsMerchantApp> {
  bool isDarkMode = false;

  void toggleTheme(bool value) {
    setState(() {
      isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : ThemeData(primarySwatch: Colors.green),
      // Pass the theme state and toggle function to LoginScreen
      home: LoginScreen(isDarkMode: isDarkMode, onThemeChanged: toggleTheme),
    );
  }
}

// ==========================================
// LOGIN SCREEN WITH FIREBASE AUTH
// ==========================================
class LoginScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const LoginScreen({super.key, required this.isDarkMode, required this.onThemeChanged});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> _signIn() async {
    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SportsHomePage(
              isDarkMode: widget.isDarkMode,
              onThemeChanged: widget.onThemeChanged,
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Authentication failed")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sports Merchant Login")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _signIn, child: const Text("Login")),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen())),
              child: const Text("Don't have an account? Sign Up"),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// SIGNUP SCREEN WITH FIREBASE AUTH
// ==========================================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> _signUp() async {
    setState(() => isLoading = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account Created! Please Login.")));
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Signup failed")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _signUp, child: const Text("Register")),
          ],
        ),
      ),
    );
  }
}

class SportsHomePage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const SportsHomePage({super.key, required this.isDarkMode, required this.onThemeChanged});

  @override
  _SportsHomePageState createState() => _SportsHomePageState();
}

class _SportsHomePageState extends State<SportsHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> cart = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void addToCart(String item) {
    setState(() => cart.add(item));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$item added to cart")));
  }

  void buyItem(String item) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Purchased $item successfully!")));
  }

  void _navigateTo(Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sports Merchant Store'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: "Home"), Tab(text: "Products"), Tab(text: "About")],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green, Colors.lightGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports, color: Colors.white, size: 70),
                  SizedBox(height: 10),
                  Text("Sports Merchant", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))
                ],
              ),
            ),
            _drawerItem(Icons.home, "Home", () => _navigateTo(HomePage())),
            _drawerItem(Icons.favorite, "Favorites", () => _navigateTo(FavoritesPage())),
            _drawerItem(Icons.store_mall_directory, "Branches", () => _navigateTo(BranchesPage())),
            _drawerItem(Icons.shopping_cart, "Orders", () => _navigateTo(OrdersPage())),
            _drawerItem(Icons.contact_phone, "Contact Us", () => _navigateTo(ContactPage())),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: widget.isDarkMode,
              activeColor: Colors.green,
              onChanged: (value) {
                widget.onThemeChanged(value);
              },
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_homeView(), _productsView(), _aboutView()],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        onTap: onTap,
      ),
    );
  }

  Widget _homeView() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.greenAccent, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_cricket, size: 100, color: Colors.green),
            SizedBox(height: 20),
            Text("Welcome to Sports Merchant! Hub", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
      ),
    );
  }

  Widget _productsView() {
    List<Map<String, String>> products = [
      {"name": "Cricket Bat", "image": "assets/images/bat.jpg"},
      {"name": "Football", "image": "assets/images/football.jpg"},
      {"name": "Volleyball", "image": "assets/images/vollyball.jpg"},
      {"name": "Baseball Bat", "image": "assets/images/baseball.jpg"},
      {"name": "Tennis Racket", "image": "assets/images/tennis.jpg"},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Image.network(
                products[index]['image']!,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 100),
              ),
              ListTile(
                title: Text(products[index]['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(onPressed: () => addToCart(products[index]['name']!), icon: const Icon(Icons.add_shopping_cart), label: const Text("Add to Cart")),
                  OutlinedButton.icon(onPressed: () => buyItem(products[index]['name']!), icon: const Icon(Icons.payment), label: const Text("Buy Now")),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _aboutView() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Text("Sports Merchant is your one-stop shop for sports gear.Here You can buy anything and adding to cart in every time", textAlign: TextAlign.justify),
    );
  }
}

// =================== Page Classes ===================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sports Hub", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search equipment...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.green.withOpacity(0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            // Promo Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [Colors.green, Colors.lightGreen]),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Flash Sale!", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text("Get 20% off on all items", style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text("Quick Links", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            // Grid Layout
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _buildQuickAction(Icons.local_fire_department, "Trending", Colors.orange),
                _buildQuickAction(Icons.star, "Premium", Colors.blue),
                _buildQuickAction(Icons.new_releases, "New Gear", Colors.purple),
                _buildQuickAction(Icons.discount, "Offers", Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> items = ["Cricket Bat", "Football", "Nike Shoes"];
    return Scaffold(
      appBar: AppBar(title: const Text("Your Favorites")),
      body: items.isEmpty
          ? const Center(child: Text("No favorites yet!"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) => Card(
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.favorite, color: Colors.white)),
            title: Text(items[index], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text("In Stock"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ),
      ),
    );
  }
}
class BranchesPage extends StatelessWidget {
  const BranchesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final branches = [
      {"city": "Lahore", "address": "Gulberg III", "status": "Open"},
      {"city": "Sahiwal", "address": "Girls College Road", "status": "Open"},
      {"city": "Karachi", "address": "Clifton Block 5", "status": "Closed"},
      {"city":"Sahiwal","address":"Girls College Road","status":"Open"},
      {"city":"Okara","address":"MA Jinnah Road","status":"Closed Temporary"}
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Our Branches")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: branches.length,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 30),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(branches[index]["city"]!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(branches[index]["address"]!, style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const Spacer(),
              Chip(
                label: Text(branches[index]["status"]!),
                backgroundColor: branches[index]["status"] == "Open" ? Colors.green.shade100 : Colors.red.shade100,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order History")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _orderTile("Order #8821", "Shipped", Icons.local_shipping, Colors.blue),
          _orderTile("Order #8819", "Delivered", Icons.check_circle, Colors.green),
          _orderTile("Order #8810", "Cancelled", Icons.cancel, Colors.red),
          _orderTile("Order #1234", "In Processing", Icons.cancel, Colors.red),
          _orderTile("Order #766", "Delivered", Icons.check, Colors.red)
        ],
      ),
    );
  }

  Widget _orderTile(String id, String status, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: Colors.grey.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(id, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(status),
        trailing: const Text("View Details", style: TextStyle(color: Colors.green, fontSize: 12)),
      ),
    );
  }
}
class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Support")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, backgroundColor: Colors.green, child: Icon(Icons.headset_mic, size: 50, color: Colors.white)),
            const SizedBox(height: 20),
            const Text("How can we help you?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _contactCard(Icons.phone, "Call Us", "+92 326 5661661"),
            _contactCard(Icons.email, "Email Us", "hananbodla6161@gmail.com"),
            _contactCard(Icons.location_on, "Visit Us", "Sahiwal, Pakistan"),
            const Spacer(),
            const Text("Available 24/7 for our athletes", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _contactCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(width: 20),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ]),
        ],
      ),
    );
  }
}