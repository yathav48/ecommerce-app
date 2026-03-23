import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  var isLoading = false.obs;
  var productList = <Product>[].obs;
  var filteredList = <Product>[].obs;
  // var displayedCount = 6.obs;

  var searchText = ''.obs;
  var selectedCategory = 'All'.obs;
  var sortOrder = ''.obs;

  final ApiService _apiService = ApiService();

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }

  void fetchProducts() async {
    try {
      isLoading(true);
      var products = await _apiService.fetchProducts();

      productList.assignAll(products);
      filteredList.assignAll(products);
    } finally {
      isLoading(false);
    }
  }

  void searchProducts(String query) {
    searchText.value = query;
    applyFilters();
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  void sortByPrice(String order) {
    sortOrder.value = order;
    applyFilters();
  }

  void applyFilters() {
    List<Product> tempList = productList.toList();

    if (searchText.isNotEmpty) {
      tempList = tempList
          .where(
            (p) =>
                p.title.toLowerCase().contains(searchText.value.toLowerCase()),
          )
          .toList();
    }

    if (selectedCategory.value != 'All') {
      tempList = tempList
          .where((p) => p.category == selectedCategory.value)
          .toList();
    }

    if (sortOrder.value == 'low') {
      tempList.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortOrder.value == 'high') {
      tempList.sort((a, b) => b.price.compareTo(a.price));
    }

    filteredList.assignAll(tempList);
  }

  // void loadMore() {
  //   if (displayedCount.value < productList.length) {
  //     displayedCount.value += 6;
  //     filteredList.assignAll(productList.take(displayedCount.value).toList());
  //   }
  // }

  List<String> getCategories() {
    final categories = productList.map((e) => e.category).toSet().toList();
    categories.insert(0, 'All');
    return categories;
  }
}
