import 'package:flutter/material.dart';
import 'package:getlist/wishlist%20provider.dart';
import 'package:provider/provider.dart';


class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key, required List<Map<String, dynamic>> wishlist});

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context).wishlist;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Wishlist"),
        backgroundColor: Colors.grey,
      ),
      body: wishlist.isEmpty
          ? const Center(child: Text("No items in wishlist"))
          : ListView.builder(
        itemCount: wishlist.length,
        itemBuilder: (context, index) {
          var product = wishlist[index];
          return Card(
            child: ListTile(
              leading: Image.network(product["images"][0], width: 50),
              title: Text(product["title"]),
              subtitle: Text("Price: \$${product["price"]}"),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  Provider.of<WishlistProvider>(context, listen: false)
                      .toggleWishlist(product);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
