import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../repo/Reservation_Repository.dart'; // Import repo để sử dụng hàm payReservation

class ReservationDetailScreen extends StatelessWidget {
  final Map<String, dynamic> res;
  final String resId;
  final ReservationRepository _repo = ReservationRepository(); // Khởi tạo Repository

  ReservationDetailScreen({required this.res, required this.resId});

  // Hàm xử lý logic thanh toán
  void _handlePayment(BuildContext context) async {
    try {
      // 1. Hiển thị thông báo xác nhận thanh toán
      bool? confirm = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Xác nhận thanh toán - 2251172317"),
          content: Text("Hệ thống sẽ tự động dùng điểm tích lũy để giảm giá (tối đa 50%) và cộng thêm 1% điểm mới từ hóa đơn này."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Hủy")),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Đồng ý")),
          ],
        ),
      );

      if (confirm == true) {
        // 2. Gọi hàm thanh toán từ Repository
        await _repo.payReservation(resId, "Tiền mặt");

        // 3. Thông báo thành công và quay về màn hình trước
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Thanh toán thành công! Đã tích lũy điểm thưởng."))
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi thanh toán: $e"))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chi tiết đặt bàn - 2251172317")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị trạng thái đơn hàng với màu sắc nổi bật
            Text("Trạng thái: ${res['status'].toUpperCase()}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            Divider(),
            Text("Số bàn: ${res['tableNumber'] ?? 'Chưa phân bàn'}"),
            Text("Yêu cầu: ${res['specialRequests'] ?? 'Không có'}"),
            SizedBox(height: 20),

            Text("Danh sách món đã đặt:", style: TextStyle(fontWeight: FontWeight.bold)),
            ... (res['orderItems'] as List).map((item) => ListTile(
              title: Text(item['itemName']),
              trailing: Text("x${item['quantity']} - ${NumberFormat("#,###").format(item['subtotal'])}đ"),
            )).toList(),

            // Hiển thị chi tiết tiền
            Divider(),
            _buildPriceRow("Tạm tính:", res['subtotal']),
            _buildPriceRow("Phí phục vụ (10%):", res['serviceCharge']),
            _buildPriceRow("Tổng tiền (chưa giảm):", res['total'], isBold: true),

            SizedBox(height: 20),
            _buildLoyaltyPointsInfo(),

            SizedBox(height: 20),
            // Nút Thanh toán: Chỉ hiện nếu status là 'seated'
            if (res['status'] == 'seated')
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  onPressed: () => _handlePayment(context),
                  child: Text("THANH TOÁN & TÍCH ĐIỂM", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),

            // Nếu đã thanh toán, hiển thị lời cảm ơn
            if (res['status'] == 'completed')
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text("Hóa đơn này đã hoàn tất. Cảm ơn quý khách! - 2251172317",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.green)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị thông tin tiền tệ
  Widget _buildPriceRow(String label, dynamic value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text("${NumberFormat("#,###").format(value)}đ"),
        ],
      ),
    );
  }

  Widget _buildLoyaltyPointsInfo() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('customers').doc(res['customerId']).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Container();
        int points = snapshot.data!['loyaltyPoints'] ?? 0; //
        return Card(
          color: Colors.amber[50],
          child: ListTile(
            leading: Icon(Icons.card_giftcard, color: Colors.orange),
            title: Text("Điểm tích lũy hiện có: $points"),
            subtitle: Text("Quy đổi: ${NumberFormat("#,###").format(points * 1000)}đ (Giảm tối đa 50% tổng đơn)"),
          ),
        );
      },
    );
  }
}