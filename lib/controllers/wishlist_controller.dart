import 'package:get/get.dart';

class WishlistController extends GetxController {
  var wishlistIds = <int>[].obs;

  void toggleWishlist(int productId) {
    if (wishlistIds.contains(productId)) {
      wishlistIds.remove(productId);
    } else {
      wishlistIds.add(productId);
    }
  }

  bool isInWishlist(int productId) {
    return wishlistIds.contains(productId);
  }
}