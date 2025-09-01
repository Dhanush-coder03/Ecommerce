import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'prodsingle.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  List categories = [];
  String? selectedCategory;
  List products = [];

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    var res = await http.get(Uri.parse("https://dummyjson.com/products"));
    if (res.statusCode == 200) {
      var data = jsonDecode(res.body);
      List products = data["products"];
      setState(() {
        categories =
            products.map((p) => p["category"].toString()).toSet().toList();
        if (categories.isNotEmpty) {
          selectedCategory = categories[0]; // default first category
          fetchCategoryProducts(selectedCategory!);
        }
      });
    }
  }

  Future<void> fetchCategoryProducts(String category) async {
    var res = await http.get(
      Uri.parse("https://dummyjson.com/products/category/$category"),
    );
    if (res.statusCode == 200) {
      setState(() {
        products = jsonDecode(res.body)["products"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Categories", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey.shade500, Colors.grey.shade900],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
      ),

      // LEFT SIDE MENU
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.grey.shade500, Colors.grey.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  "Categories",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            ...categories.map((cat) {
              return ListTile(
                leading: Icon(Icons.category, color: Colors.black),
                title: Text(cat.toUpperCase(),
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: () {
                  setState(() {
                    selectedCategory = cat;
                  });
                  fetchCategoryProducts(cat);
                  Navigator.pop(context); // close drawer
                },
              );
            }).toList(),
          ],
        ),
      ),

      // CATEGORY PRODUCTS GRID
      body: selectedCategory == null
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
          ? Center(child: Text("No products found"))
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.7,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          var product = products[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => prodsinglee(id: product["id"])),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [Colors.white, Color(0xFFF3E5F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: Offset(2, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16)),
                      child: Image.network(
                        product["thumbnail"],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product["title"],
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Text(
                          "\$${product["price"]}",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
