import 'package:get/get.dart';
import '../models/product_model.dart';

class CartController extends GetxController {
  var cartItems = <Product>[].obs;
  var quantities = <int>[].obs;

  // Add to cart
  void addToCart(Product product) {
    if (!cartItems.contains(product)) {
      cartItems.add(product);
      quantities.add(1);
    } else {
      int index = cartItems.indexOf(product);
      quantities[index]++;
    }
  }

  // Remove from cart
  void removeFromCart(Product product) {
    int index = cartItems.indexOf(product);
    if (index != -1) {
      cartItems.removeAt(index);
      quantities.removeAt(index);
    }
  }

  // Increase quantity
  void increaseQuantity(Product product) {
    int index = cartItems.indexOf(product);
    if (index != -1) quantities[index]++;
  }

  // Decrease quantity
  void decreaseQuantity(Product product) {
    int index = cartItems.indexOf(product);
    if (index != -1 && quantities[index] > 1) quantities[index]--;
  }

  // Total price
  double get totalPrice {
    double total = 0;
    for (int i = 0; i < cartItems.length; i++) {
      total += cartItems[i].price * quantities[i];
    }
    return total;
  }
}