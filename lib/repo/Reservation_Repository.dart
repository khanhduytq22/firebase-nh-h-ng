import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/Reservation.dart';
class ReservationRepository {
  final CollectionReference _resCollection = FirebaseFirestore.instance.collection('reservations');
  final CollectionReference _menuCollection = FirebaseFirestore.instance.collection('menu_items');
  final CollectionReference _customerCollection = FirebaseFirestore.instance.collection('customers');

  // 1. Đặt Bàn (5 điểm)
  Future<void> createReservation(
      String customerId, Timestamp reservationDate, int numberOfGuests, String? specialRequests) async {
    // Logic tạo reservation mặc định
    await _resCollection.add({
      'customerId': customerId,
      'reservationDate': reservationDate,
      'numberOfGuests': numberOfGuests,
      'specialRequests': specialRequests,
      'status': 'pending',
      'tableNumber': null,
      'orderItems': [],
      'subtotal': 0.0,
      'serviceCharge': 0.0,
      'discount': 0.0,
      'total': 0.0,
      'paymentStatus': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. Thêm Món vào Đơn (3 điểm)
  Future<void> addItemToReservation(String reservationId, String itemId, int quantity) async {
    // Lấy thông tin món ăn
    DocumentSnapshot itemDoc = await _menuCollection.doc(itemId).get();
    if (!itemDoc.exists || itemDoc['isAvailable'] == false) {
      throw Exception("Món ăn không tồn tại hoặc đã hết.");
    }

    double price = (itemDoc['price'] as num).toDouble();
    String itemName = itemDoc['name'];

    // Lấy thông tin đơn đặt bàn hiện tại
    DocumentSnapshot resDoc = await _resCollection.doc(reservationId).get();
    List orderItems = List.from(resDoc['orderItems'] ?? []);

    // Thêm món mới vào array
    orderItems.add({
      'itemId': itemId,
      'itemName': itemName,
      'quantity': quantity,
      'price': price,
      'subtotal': price * quantity,
    });

    // Tính toán lại các con số
    double newSubtotal = orderItems.fold(0, (sum, item) => sum + item['subtotal']);
    double serviceCharge = newSubtotal * 0.1;
    double total = newSubtotal + serviceCharge;

    await _resCollection.doc(reservationId).update({
      'orderItems': orderItems,
      'subtotal': newSubtotal,
      'serviceCharge': serviceCharge,
      'total': total,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 3. Xác nhận Đặt Bàn (2 điểm)
  Future<void> confirmReservation(String reservationId, String tableNumber) async {
    await _resCollection.doc(reservationId).update({
      'status': 'confirmed',
      'tableNumber': tableNumber,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 4. Thanh toán (3 điểm)
  Future<void> payReservation(String reservationId, String paymentMethod) async {
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      // 1. Lấy dữ liệu reservation
      DocumentSnapshot resSnap = await transaction.get(_resCollection.doc(reservationId));
      String customerId = resSnap['customerId'];
      double currentTotal = (resSnap['total'] as num).toDouble();

      // 2. Lấy điểm tích lũy của khách
      DocumentSnapshot custSnap = await transaction.get(_customerCollection.doc(customerId));
      int currentPoints = custSnap['loyaltyPoints'] ?? 0;

      // Logic: 1 point = 1000đ, tối đa 50% total
      double maxDiscount = currentTotal * 0.5;
      double pointValue = currentPoints * 1000.0;
      double actualDiscount = pointValue > maxDiscount ? maxDiscount : pointValue;
      int pointsUsed = (actualDiscount / 1000).floor();

      double finalTotal = currentTotal - actualDiscount;
      int pointsEarned = (finalTotal * 0.01).floor(); // Cộng 1% total

      // 3. Cập nhật Reservation
      transaction.update(_resCollection.doc(reservationId), {
        'discount': actualDiscount,
        'total': finalTotal,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'paid',
        'status': 'completed',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 4. Cập nhật Customer Loyalty Points
      transaction.update(_customerCollection.doc(customerId), {
        'loyaltyPoints': currentPoints - pointsUsed + pointsEarned,
      });
    });
  }

  // 5. Lấy Đặt Bàn (1 điểm)
  Future<List<Map<String, dynamic>>> getReservationsByCustomer(String customerId) async {
    QuerySnapshot snap = await _resCollection.where('customerId', isEqualTo: customerId).get();
    return snap.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  Future<List<Map<String, dynamic>>> getReservationsByDate(String date) async {
    // Giả định date là chuỗi yyyy-MM-dd, cần tính toán khoảng Timestamp từ 00:00 đến 23:59
    DateTime start = DateTime.parse(date);
    DateTime end = start.add(Duration(days: 1));

    QuerySnapshot snap = await _resCollection
        .where('reservationDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('reservationDate', isLessThan: Timestamp.fromDate(end))
        .get();
    return snap.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }
}