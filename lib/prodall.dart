import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:getlist/prodsingle.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'add to cart.dart';
import 'Login page.dart';
import 'wishlist.dart'; // 🔹 Import Wishlist page

class ProduAll extends StatefulWidget {
  const ProduAll({super.key});

  @override
  State<ProduAll> createState() => _ProduAllState();
}

class _ProduAllState extends State<ProduAll> {
  TextEditingController search = TextEditingController();
  bool isSearching = false;

  String? userEmail;
  String? userName;

  List<Map<String, dynamic>> wishlist = [];
  String? selectedCategory;
  List<String> categories = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchCategories();
  }

  //
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userEmail = prefs.getString("email");
      userName = prefs.getString("name");
    });
  }

  Future<List<dynamic>> fetchProduct() async {
    var res = await http.get(Uri.parse("https://dummyjson.com/products"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body)["products"];
    }
    throw Exception("Failed to load products");
  }

  Future<void> _fetchCategories() async {
    var res = await http.get(Uri.parse("https://dummyjson.com/products/categories"));
    if (res.statusCode == 200) {
      setState(() {
        categories = List<String>.from(jsonDecode(res.body));
      });
    }
  }

  void toggleWishlist(Map<String, dynamic> product) {
    setState(() {
      if (wishlist.any((item) => item["id"] == product["id"])) {
        wishlist.removeWhere((item) => item["id"] == product["id"]);
      } else {
        wishlist.add(product);
      }
    });
  }

  bool isInWishlist(int id) {
    return wishlist.any((item) => item["id"] == id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.grey.shade500, Colors.grey.shade900],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              accountName: Text(userName ?? "Guest"),
              accountEmail: Text(userEmail ?? "No email"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person,
                    size: 40, color: Colors.grey.shade800),
              ),
            ),
            // 🔹 Categories section
            Expanded(
              child: ListView(
                children: [
                  ExpansionTile(
                    leading: const Icon(Icons.category, color: Colors.blue),
                    title: const Text("Categories"),
                    children: categories.map((cat) {
                      return ListTile(
                        title: Text(cat),
                        onTap: () {
                          setState(() {
                            selectedCategory = cat;
                          });
                          Navigator.pop(context); // close drawer
                        },
                      );
                    }).toList(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.pink),
                    title: const Text("My Wishlist"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => WishlistPage(wishlist: wishlist)),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Sign Out", style: TextStyle(color: Colors.red)),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                );
              },
            ),
          ],
        ),
      ),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey.shade500, Colors.grey.shade900],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: isSearching
                ? TextField(
              controller: search,
              decoration: const InputDecoration(
                hintText: "Search...",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (v) => setState(() {}),
            )
                : const Text(
              "BigBazzer",
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                  icon: Icon(isSearching ? Icons.close : Icons.search,
                      color: Colors.white),
                  onPressed: () {
                    setState(() {
                      if (isSearching) search.clear();
                      isSearching = !isSearching;
                    });
                  }),
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: fetchProduct(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          var filtered = snapshot.data!.where((p) {
            final matchesSearch = p["title"]
                .toString()
                .toLowerCase()
                .contains(search.text.toLowerCase());
            final matchesCategory =
                selectedCategory == null || p["category"] == selectedCategory;
            return matchesSearch && matchesCategory;
          }).toList();

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              var product = filtered[index];
              bool isLiked = isInWishlist(product["id"]);

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => prodsinglee(id: product["id"])),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.8),
                        blurRadius: 8,
                        offset: const Offset(4, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14)),
                              child: Image.network(product["images"][0],
                                  fit: BoxFit.cover, width: double.infinity),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: GestureDetector(
                                onTap: () => toggleWishlist(product),
                                child: Icon(
                                  isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.pink,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(product["title"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text("Price : \$${product["price"]}"),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 18),
                                Text(product["rating"].toString()),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
