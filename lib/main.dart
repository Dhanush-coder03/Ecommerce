import 'package:flutter/material.dart';
import 'package:getlist/prodall.dart';
import 'package:provider/provider.dart';
import 'Login page.dart';
import 'provider.dart';
import 'wishlist provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) {
            final cartProvider = CartProvider();
            cartProvider.loadCart();
            return cartProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (context) => WishlistProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthPage(),
    );
  }
}
