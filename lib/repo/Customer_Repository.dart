import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/Customer.dart';
class CustomerRepository {
  final CollectionReference _customerCollection =
  FirebaseFirestore.instance.collection('customers');

  // 1. Thêm Customer (3 điểm)
  Future<void> addCustomer(Customer customer) async {
    await _customerCollection.doc(customer.id).set({
      ...customer.toMap(),
      'createdAt': FieldValue.serverTimestamp(), // Thêm thời gian tạo
    });
  }

  // 2. Lấy Customer theo ID (2 điểm)
  Future<Customer?> getCustomerById(String customerId) async {
    DocumentSnapshot doc = await _customerCollection.doc(customerId).get();
    if (doc.exists) {
      return Customer.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // 3. Lấy tất cả Customers (2 điểm)
  Future<List<Customer>> getAllCustomers() async {
    QuerySnapshot querySnapshot = await _customerCollection.get();
    return querySnapshot.docs
        .map((doc) => Customer.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 4. Cập nhật Customer (3 điểm)
  Future<void> updateCustomer(Customer customer) async {
    await _customerCollection.doc(customer.id).update(customer.toMap());
  }

  // 5. Cập nhật Loyalty Points (2 điểm)
  // Sử dụng FieldValue.increment để tránh lỗi xung đột dữ liệu (Race Condition)
  Future<void> updateLoyaltyPoints(String customerId, int points) async {
    await _customerCollection.doc(customerId).update({
      'loyaltyPoints': FieldValue.increment(points),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  Future<Map<String, dynamic>?> loginWithEmailOnly(String email) async {
    try {
      // Truy vấn tìm customer có email khớp
      QuerySnapshot snap = await _customerCollection
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        // Nếu tìm thấy, trả về dữ liệu và ID của customer đó
        var data = snap.docs.first.data() as Map<String, dynamic>;
        data['customerId'] = snap.docs.first.id;
        return data;
      }
    } catch (e) {
      print("Lỗi đăng nhập: $e");
    }
    return null; // Không tìm thấy hoặc lỗi
  }
}