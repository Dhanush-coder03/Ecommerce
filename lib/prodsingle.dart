import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:getlist/provider.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'add to cart.dart';

class prodsinglee extends StatefulWidget {
  final int id;

  const prodsinglee({super.key, required this.id});

  @override
  State<prodsinglee> createState() => _prodsingleeState();
}

class _prodsingleeState extends State<prodsinglee> {
  int quantity = 1;
  double productPrice = 0;
  late Future<dynamic> productFuture;

  Future<dynamic> fetchsingle() async {
    var res = await http.get(Uri.parse("https://dummyjson.com/products/${widget.id}"));
    var data = jsonDecode(res.body);
    return data;
  }

  @override
  void initState() {
    super.initState();
    productFuture = fetchsingle();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return FutureBuilder(
      future: productFuture,
      builder: (BuildContext context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text("Error : ${snapshot.error}");
        } else if (snapshot.hasData) {
          var datase = snapshot.data;
          productPrice = datase["price"].toDouble();

          return Scaffold(
            appBar: AppBar(
              title:  Text("Product Description", style: TextStyle(color: Colors.white)),
              centerTitle: true,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade500,
                      Colors.grey.shade700,
                      Colors.grey.shade900
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CartPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(datase["images"][0],
                      height: 300, width: double.infinity, fit: BoxFit.cover),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(datase["title"],
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(datase["description"]),
                        const SizedBox(height: 5),
                        Text("\$${productPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red)),
                        const SizedBox(height: 9),

                        const Text("Quantity",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                setState(() {
                                  if (quantity > 1) quantity--;
                                });
                              },
                            ),
                            Text("$quantity",
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setState(() {
                                  quantity++;
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        ElevatedButton(
                          onPressed: () {
                            cartProvider.addToCart({
                              'title': datase["title"],
                              'price': productPrice,
                              'quantity': quantity,
                              'image': datase["images"][0],
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Added to cart")),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                              "Add to cart - \$${(productPrice * quantity).toStringAsFixed(2)}"),
                        ),

                        const SizedBox(height: 8),

                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                              "Buy Now - \$${productPrice.toStringAsFixed(2)}"),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return const Text("Something Went Wrong");
        }
      },
    );
  }
}
