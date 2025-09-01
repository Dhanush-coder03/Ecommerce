import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartProvider with ChangeNotifier {
  List<Map<String, dynamic>> cartItems = [];

  double get totalPrice {
    double total = 0;
    for (var item in cartItems) {
      total += (item['price'] * item['quantity']);
    }
    return total;
  }


  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    String? cartData = prefs.getString("cartItems");
    if (cartData != null) {
      cartItems = List<Map<String, dynamic>>.from(jsonDecode(cartData));
      notifyListeners();
    }
  }


  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("cartItems", jsonEncode(cartItems));
  }

  void addToCart(Map<String, dynamic> product) {
    int index = cartItems.indexWhere((item) => item['id'] == product['id']);
    if (index >= 0) {
      cartItems[index]['quantity'] += 1;
    } else {
      cartItems.add({...product, 'quantity': 1});
    }
    saveCart();
    notifyListeners();
  }

  void removeFromCart(int index) {
    cartItems.removeAt(index);
    saveCart();
    notifyListeners();
  }

  void increaseQty(int index) {
    cartItems[index]['quantity'] += 1;
    saveCart();
    notifyListeners();
  }

  void decreaseQty(int index) {
    if (cartItems[index]['quantity'] > 1) {
      cartItems[index]['quantity'] -= 1;
    } else {
      cartItems.removeAt(index);
    }
    saveCart();
    notifyListeners();
  }

  void clearCart() {
    cartItems.clear();
    saveCart();
    notifyListeners();
  }
}
