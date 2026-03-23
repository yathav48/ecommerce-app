import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  // Logout Confirmation Dialog
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text("Confirm Logout"),
            ],
          ),
          content: Text(
            "Are you sure you want to logout? You will need to login again to continue shopping.",
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
          actions: [
            // Cancel Button
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey[700], fontSize: 16),
              ),
            ),
            // Logout Button
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close dialog first
                // Perform logout
                await FirebaseAuth.instance.signOut();
                Get.snackbar(
                  "Success",
                  "You have been logged out successfully",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: Duration(seconds: 2),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: Text(
                "Logout",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 10,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.put(ProductController());
    return Scaffold(
      appBar: AppBar(
        title: Text("Products"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _showLogoutConfirmation(context);
            },
            tooltip: "Logout",
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    onChanged: controller.searchProducts,
                    decoration: InputDecoration(
                      hintText: "Search products...",
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.blueAccent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: IconButton(
                  icon: Icon(Icons.shopping_cart),
                  onPressed: () {
                    Get.to(() => CartPage());
                  },
                  color: Colors.deepOrange,
                  iconSize: 28,
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              children: [
                Expanded(
                  child: Obx(() {
                    return DropdownButton<String>(
                      isExpanded: true,
                      value: controller.selectedCategory.value,
                      items: controller
                          .getCategories()
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (value) {
                        controller.filterByCategory(value!);
                      },
                    );
                  }),
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Obx(() {
                    return DropdownButton<String>(
                      hint: Text("Sort"),
                      value: controller.sortOrder.value.isEmpty
                          ? null
                          : controller.sortOrder.value,
                      items: [
                        DropdownMenuItem(
                          value: 'low',
                          child: Text("Low → High"),
                        ),
                        DropdownMenuItem(
                          value: 'high',
                          child: Text("High → Low"),
                        ),
                      ],
                      onChanged: (value) {
                        controller.sortByPrice(value!);
                      },
                    );
                  }),
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              return GridView.builder(
                padding: EdgeInsets.all(8),
                itemCount: controller.filteredList.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final product = controller.filteredList[index];
                  return GestureDetector(
                    onTap: () {
                      Get.to(() => ProductDetailPage(product: product));
                    },
                    child: Card(
                      child: Column(
                        children: [
                          Expanded(
                            child: CachedNetworkImage(
                              imageUrl: product.image,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text("₹ ${product.price}"),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
