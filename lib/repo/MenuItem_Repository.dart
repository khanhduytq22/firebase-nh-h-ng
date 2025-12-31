import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/MenuItem.dart';
class MenuItemRepository {
  final CollectionReference _menuCollection =
  FirebaseFirestore.instance.collection('menu_items');

  // 1. Thêm MenuItem (3 điểm)
  Future<void> addMenuItem(MenuItem item) async {
    await _menuCollection.doc(item.id).set({
      ...item.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. Lấy MenuItem theo ID (2 điểm)
  Future<MenuItem?> getMenuItemById(String itemId) async {
    DocumentSnapshot doc = await _menuCollection.doc(itemId).get();
    if (doc.exists) {
      return MenuItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả MenuItems (2 điểm)
  Future<List<MenuItem>> getAllMenuItems() async {
    QuerySnapshot querySnapshot = await _menuCollection.get();
    return querySnapshot.docs
        .map((doc) => MenuItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 4. Tìm kiếm MenuItems (4 điểm) - Tìm trong name, description, ingredients
  // Lưu ý: Firestore không hỗ trợ tìm kiếm text toàn diện, ta sẽ dùng lọc ở Client 
  // hoặc dùng query cơ bản cho 'name' nếu cần tối ưu.
  Future<List<MenuItem>> searchMenuItems(String query) async {
    String lowerQuery = query.toLowerCase();
    QuerySnapshot querySnapshot = await _menuCollection.get();

    return querySnapshot.docs
        .map((doc) => MenuItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          item.description.toLowerCase().contains(lowerQuery) ||
          item.ingredients.any((ing) => ing.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  // 5. Lọc MenuItems (3 điểm)
  Future<List<MenuItem>> filterMenuItems({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
  }) async {
    Query query = _menuCollection;

    // Lọc theo Category
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    // Lọc theo Món chay
    if (isVegetarian != null) {
      query = query.where('isVegetarian', isEqualTo: isVegetarian);
    }

    // Lọc theo Món cay
    if (isSpicy != null) {
      query = query.where('isSpicy', isEqualTo: isSpicy);
    }

    QuerySnapshot querySnapshot = await query.get();
    return querySnapshot.docs
        .map((doc) => MenuItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }
}