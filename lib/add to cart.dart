import 'package:flutter/material.dart';
import 'package:getlist/provider.dart';
import 'package:provider/provider.dart';


class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title:  Text("My Cart", style: TextStyle(color: Colors.white)),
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
      ),
      body: cart.cartItems.isEmpty
          ?  Center(child: Text("Your cart is empty"))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.cartItems.length,
              itemBuilder: (context, index) {
                var product = cart.cartItems[index];
                return Card(
                  margin:  EdgeInsets.all(8),
                  child: ListTile(
                    leading: Image.network(
                      product['image'],
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(product['title']),
                    subtitle: Text("\$${product['price']} x ${product['quantity']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon:  Icon(Icons.remove),
                            onPressed: () => cart.decreaseQty(index)),
                        IconButton(
                            icon:  Icon(Icons.add),
                            onPressed: () => cart.increaseQty(index)),
                        IconButton(
                            icon:  Icon(Icons.delete),
                            onPressed: () => cart.removeFromCart(index)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding:  EdgeInsets.all(16),
            color: Colors.grey.shade200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total: \$${cart.totalPrice.toStringAsFixed(2)}",
                    style:  TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child:  Text("Buy Now"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
