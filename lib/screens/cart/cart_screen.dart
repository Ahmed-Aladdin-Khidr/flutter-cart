import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_files/providers/cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool showCoupon = true;

  @override
  Widget build(BuildContext context) {
    final cartProducts = ref.watch(cartProvider);
    final cartTotal = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        centerTitle: true,
        // actions: [],
      ),
      body: Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Column(
              children: cartProducts
                  .map(
                    (product) => Container(
                      padding: const EdgeInsets.only(top: 10, bottom: 10),
                      child: Row(
                        children: [
                          Image.asset(product.image,
                              width: 60, height: 60, fit: BoxFit.cover),
                          const SizedBox(width: 10),
                          Text(product.title),
                          const Expanded(child: SizedBox()),
                          Text('\$${product.price}'),
                        ],
                      ),
                    ),
                  )
                  .toList(), // output cart products here
            ),
            // output totals here
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                    child: Text('Total:',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold))),
                Text('\$$cartTotal',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold))
              ],
            ),
          ],
        ),
      ),
    );
  }
}
