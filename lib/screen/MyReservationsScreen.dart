import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'ReservationDetailScreen.dart';

class MyReservationsScreen extends StatelessWidget {
  final String customerId = "2251172317"; // Thay bằng ID thực tế của user

  // Hàm trả về màu sắc dựa trên trạng thái (status)
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'seated': return Colors.purple;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Đơn đặt của tôi - 2251172317"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .where('customerId', isEqualTo: customerId)
            .orderBy('reservationDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;
          if (docs.isEmpty) return Center(child: Text("Bạn chưa có đặt bàn nào."));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var res = docs[index].data() as Map<String, dynamic>;
              String resId = docs[index].id;
              DateTime date = (res['reservationDate'] as Timestamp).toDate();

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ReservationDetailScreen(res: res, resId: resId))),
                  title: Text("Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(date)}"),
                  subtitle: Text("Số khách: ${res['numberOfGuests']} - Tổng: ${NumberFormat("#,###").format(res['total'])}đ"),
                  trailing: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(res['status']),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      res['status'].toUpperCase(),
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}