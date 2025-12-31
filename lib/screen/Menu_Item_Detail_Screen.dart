import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repo/Reservation_Repository.dart'; // Import repo để xử lý thêm món

class MenuItemDetail extends StatelessWidget {
  final Map<String, dynamic> item;
  final String id;
  // THÊM: Biến để nhận ID của đơn đặt bàn hiện tại
  final String? currentReservationId;

  MenuItemDetail({
    required this.item,
    required this.id,
    this.currentReservationId // Có thể null nếu khách chưa đặt bàn
  });

  @override
  Widget build(BuildContext context) {
    bool isAvailable = item['isAvailable'] ?? true;
    final ReservationRepository _resRepo = ReservationRepository();

    return Scaffold(
      appBar: AppBar(title: Text("${item['name']} - 2251172317")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(
              item['imageUrl'],
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(height: 250, color: Colors.grey, child: Icon(Icons.fastfood, size: 100)),
            ),
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item['name'], style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Text("${item['price']} VNĐ", style: TextStyle(fontSize: 20, color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(item['description'] ?? "Không có mô tả"),
                  SizedBox(height: 20),
                  Text("Nguyên liệu:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8.0,
                    children: (item['ingredients'] as List? ?? []).map((ing) => Chip(label: Text(ing))).toList(),
                  ),
                  SizedBox(height: 30),

                  // NÚT THÊM VÀO ĐƠN
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAvailable ? Colors.orange : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: isAvailable
                          ? () async {
                        // KIỂM TRA: Nếu chưa có bàn thì báo lỗi
                        if (currentReservationId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Vui lòng nhấn 'ĐẶT BÀN' trước khi chọn món!"))
                          );
                          return;
                        }

                        try {
                          // Gọi logic thêm món vào Firestore
                          await _resRepo.addItemToReservation(currentReservationId!, id, 1);

                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Đã thêm ${item['name']} vào đơn! - 2251172317"))
                          );
                        } catch (e) {
                          // Xử lý lỗi real-time (ví dụ: món vừa hết)
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Lỗi: $e"))
                          );
                        }
                      }
                          : null, // Vô hiệu hóa nút nếu hết món
                      child: Text(isAvailable ? "THÊM VÀO ĐƠN" : "HIỆN KHÔNG CÓ SẴN"),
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