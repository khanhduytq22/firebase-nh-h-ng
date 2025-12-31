import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReservationFormScreen extends StatefulWidget {
  final String customerId;
  ReservationFormScreen({required this.customerId});

  @override
  _ReservationFormScreenState createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  int numberOfGuests = 1;
  final TextEditingController _requestController = TextEditingController();

  // Danh sách món ăn tạm thời (Giỏ hàng)
  List<Map<String, dynamic>> selectedItems = [];

  // Hàm chọn ngày
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2026),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  // Hàm chọn giờ
  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  // Tính toán hóa đơn
  double get subtotal => selectedItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
  double get serviceCharge => subtotal * 0.1;
  double get total => subtotal + serviceCharge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Đặt bàn - 2251172317"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Thông tin đặt bàn", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ListTile(
              title: Text("Ngày: ${DateFormat('dd/MM/yyyy').format(selectedDate)}"),
              trailing: Icon(Icons.calendar_today),
              onTap: _selectDate,
            ),
            ListTile(
              title: Text("Giờ: ${selectedTime.format(context)}"),
              trailing: Icon(Icons.access_time),
              onTap: _selectTime,
            ),
            Row(
              children: [
                Text("Số lượng khách: "),
                IconButton(icon: Icon(Icons.remove), onPressed: () => setState(() => numberOfGuests > 1 ? numberOfGuests-- : null)),
                Text("$numberOfGuests", style: TextStyle(fontSize: 18)),
                IconButton(icon: Icon(Icons.add), onPressed: () => setState(() => numberOfGuests++)),
              ],
            ),
            TextField(
              controller: _requestController,
              decoration: InputDecoration(labelText: "Yêu cầu đặc biệt (ví dụ: bàn gần cửa sổ)"),
            ),

            Divider(height: 40),
            Text("Món ăn đã chọn", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            // 2. PHẦN HIỂN THỊ DANH SÁCH MÓN VÀ TÍNH TIỀN (3 điểm)
            _buildOrderList(),

            _buildPriceSummary(),

            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submitReservation,
                child: Text("XÁC NHẬN ĐẶT BÀN"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList() {
    if (selectedItems.isEmpty) return Text("Chưa có món nào được chọn.");
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: selectedItems.length,
      itemBuilder: (context, index) {
        var item = selectedItems[index];
        return ListTile(
          title: Text(item['itemName']),
          subtitle: Text("${item['price']} x ${item['quantity']}"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: Icon(Icons.remove_circle_outline),
                  onPressed: () => setState(() {
                    if (item['quantity'] > 1) item['quantity']--;
                    else selectedItems.removeAt(index);
                  })
              ),
              IconButton(icon: Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => item['quantity']++)
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.only(top: 20),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          _priceRow("Tạm tính:", subtotal),
          _priceRow("Phí phục vụ (10%):", serviceCharge),
          Divider(),
          _priceRow("TỔNG CỘNG:", total, isBold: true),
        ],
      ),
    );
  }

  Widget _priceRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text("${NumberFormat("#,###").format(value)}đ", style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: isBold ? Colors.red : Colors.black)),
        ],
      ),
    );
  }

  void _submitReservation() async {
    // Kết hợp ngày và giờ thành một DateTime duy nhất
    DateTime finalDateTime = DateTime(
      selectedDate.year, selectedDate.month, selectedDate.day,
      selectedTime.hour, selectedTime.minute,
    );

    try {
      await FirebaseFirestore.instance.collection('reservations').add({
        'customerId': widget.customerId,
        'reservationDate': Timestamp.fromDate(finalDateTime),
        'numberOfGuests': numberOfGuests,
        'specialRequests': _requestController.text,
        'status': 'pending',
        'orderItems': selectedItems,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'total': total,
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Đặt bàn thành công!")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    }
  }
}