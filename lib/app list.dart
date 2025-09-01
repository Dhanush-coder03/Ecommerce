import 'package:flutter/material.dart';
import 'package:getlist/prodall.dart';
import 'package:getlist/wishlist.dart';


import 'add to cart.dart';
import 'categories.dart';


class apl extends StatefulWidget {
  const apl({super.key});

  @override
  State<apl> createState() => _aplState();
}

class _aplState extends State<apl> {


  int _index3 = 0;

  final Pages  = [
    ProduAll(),
    CartPage(),
    CategoriesPage(),
    WishlistPage(wishlist: [],)


  ];

  void tap (index){

    setState(() {
      _index3 = index;
    });

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Pages[_index3],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home,color: Colors.black,),label: "Home",),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart,color: Colors.black,),label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.category,color: Colors.black,),label: "Categories"),
          BottomNavigationBarItem(icon: Icon(Icons.category,color: Colors.black,),label: "Categories"),
        ],
        currentIndex: _index3,
        onTap: tap,

      ),

    );
  }
}
