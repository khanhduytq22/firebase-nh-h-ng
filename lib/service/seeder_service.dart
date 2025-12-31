import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class SeederService {
  static final _db = FirebaseFirestore.instance;

  // 1. Seed 5 Customers
  static Future<void> seedCustomers() async {
    final List<Map<String, dynamic>> customers = [
      {
        'email': 'an.nguyen@example.com', 'fullName': 'Nguyễn Văn An',
        'phoneNumber': '0901234567', 'address': 'Hà Nội',
        'preferences': ['spicy', 'seafood'], 'loyaltyPoints': 50,
        'isActive': true, 'createdAt': FieldValue.serverTimestamp()
      },
      {
        'email': 'binh.le@example.com', 'fullName': 'Lê Thị Bình',
        'phoneNumber': '0912345678', 'address': 'TP HCM',
        'preferences': ['vegetarian'], 'loyaltyPoints': 120,
        'isActive': true, 'createdAt': FieldValue.serverTimestamp()
      },
      {
        'email': 'cuong.tran@example.com', 'fullName': 'Trần Mạnh Cường',
        'phoneNumber': '0923456789', 'address': 'Đà Nẵng',
        'preferences': ['spicy'], 'loyaltyPoints': 0,
        'isActive': true, 'createdAt': FieldValue.serverTimestamp()
      },
      {
        'email': 'dung.pham@example.com', 'fullName': 'Phạm Mỹ Dung',
        'phoneNumber': '0934567890', 'address': 'Cần Thơ',
        'preferences': ['seafood'], 'loyaltyPoints': 200,
        'isActive': true, 'createdAt': FieldValue.serverTimestamp()
      },
      {
        'email': 'sv2251172317@example.com', 'fullName': 'Sinh Viên Test',
        'phoneNumber': '0999999999', 'address': 'Phòng thi',
        'preferences': ['vegetarian', 'spicy'], 'loyaltyPoints': 10,
        'isActive': true, 'createdAt': FieldValue.serverTimestamp()
      },
    ];

    for (var c in customers) {
      await _db.collection('customers').add(c);
    }
  }

  // 2. Seed 20 Menu Items (Đa dạng category)
  static Future<void> seedMenuItems() async {
    final List<String> cats = ["Appetizer", "Main Course", "Dessert", "Beverage", "Soup"];
    final List<Map<String, dynamic>> items = List.generate(20, (i) {
      return {
        'name': 'Món ăn thứ ${i + 1}',
        'description': 'Mô tả thơm ngon cho món ăn thứ ${i + 1}',
        'category': cats[i % cats.length],
        'price': (Random().nextInt(15) + 5) * 10000.0,
        'imageUrl': 'https://picsum.photos/200/200?random=$i',
        'ingredients': ['Nguyên liệu A', 'Nguyên liệu B'],
        'isVegetarian': i % 4 == 0,
        'isSpicy': i % 3 == 0,
        'preparationTime': 15 + i,
        'isAvailable': i != 13, // Giả sử món 14 hết hàng
        'rating': 4.0 + (i % 10) / 10,
        'createdAt': FieldValue.serverTimestamp(),
      };
    });

    for (var item in items) {
      await _db.collection('menu_items').add(item);
    }
  }

  // 3. Seed 10 Reservations (Nhiều trạng thái)
  static Future<void> seedReservations() async {
    final List<String> statuses = ["pending", "confirmed", "seated", "completed", "cancelled"];

    // Lấy ID của một customer bất kỳ để liên kết (Reference)
    var customerSnap = await _db.collection('customers').limit(1).get();
    if (customerSnap.docs.isEmpty) return;
    String cid = customerSnap.docs.first.id;

    for (int i = 0; i < 10; i++) {
      await _db.collection('reservations').add({
        'customerId': cid,
        'reservationDate': Timestamp.fromDate(DateTime.now().add(Duration(days: i))),
        'numberOfGuests': (i % 4) + 2,
        'tableNumber': i > 2 ? 'Table ${i + 1}' : null,
        'status': statuses[i % statuses.length],
        'specialRequests': 'Yêu cầu mẫu số $i',
        'orderItems': [
          {'itemName': 'Món mẫu', 'quantity': 2, 'price': 50000.0, 'subtotal': 100000.0}
        ],
        'subtotal': 100000.0,
        'serviceCharge': 10000.0,
        'discount': 0.0,
        'total': 110000.0,
        'paymentStatus': i == 3 ? 'paid' : 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Hàm tổng nạp tất cả
  static Future<void> seedAll() async {
    await seedCustomers();
    await seedMenuItems();
    await seedReservations();
    print("Nạp toàn bộ dữ liệu mẫu thành công! - 2251172317");
  }
}