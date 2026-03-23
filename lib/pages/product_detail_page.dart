import 'package:ecommerce_app/pages/cart_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import '../controllers/cart_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/wishlist_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({required this.product, super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final wishlistController = Get.find<WishlistController>();
    return Scaffold(
      appBar: AppBar(title: Text("Product Details")),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CachedNetworkImage(imageUrl: product.image, height: 200),
            ),

            SizedBox(height: 20),

            Text(
              product.title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 10),

            Text(
              "₹ ${product.price}",
              style: TextStyle(fontSize: 16, color: Colors.green),
            ),

            SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(child: Text(product.description)),
            ),

            SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (FirebaseAuth.instance.currentUser != null) {
                          cartController.addToCart(product);
                          Get.to(() => CartPage());
                          Get.snackbar("Cart", "Product added to cart");
                        } else {
                          // Show dialog to login
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text("Login Required"),
                              content: Text("Please login to continue."),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Get.to(
                                      () => LoginPage(
                                        onLoginSuccess: () {
                                          cartController.addToCart(product);
                                          Get.to(() => CartPage());
                                        },
                                      ),
                                    );
                                  },
                                  child: Text("Login"),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                      ),
                      child: Text(
                        "Add to Cart",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),

                  Obx(
                    () => IconButton(
                      onPressed: () {
                        wishlistController.toggleWishlist(product.id);
                      },
                      icon: Icon(
                        wishlistController.isInWishlist(product.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
