import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_files/models/product.dart';

part 'products_provider.g.dart';

const allProducts = [
  Product(
      id: '1',
      title: 'Backpack',
      price: 100,
      image: 'assets/products/backpack.png'),
  Product(
      id: '2', title: 'Drum', price: 200, image: 'assets/products/drum.png'),
  Product(
      id: '3',
      title: 'Guitar',
      price: 300,
      image: 'assets/products/guitar.png'),
  Product(
      id: '4',
      title: 'Shorts',
      price: 400,
      image: 'assets/products/shorts.png'),
  Product(
      id: '5', title: 'Jeans', price: 500, image: 'assets/products/jeans.png'),
  Product(
      id: '6',
      title: 'Karati',
      price: 600,
      image: 'assets/products/karati.png'),
  Product(
      id: '7',
      title: 'Skates',
      price: 700,
      image: 'assets/products/skates.png'),
  Product(
      id: '8',
      title: 'Suitcase',
      price: 800,
      image: 'assets/products/suitcase.png'),
];

@riverpod
List<Product> products(Ref ref) {
  return allProducts;
}
