import 'package:flutter/material.dart';
import '../repo/Customer_Repository.dart';
import '../app_routes.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _repo = CustomerRepository();
  bool _isLoading = false;

  void _handleLogin() async {
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Vui lòng nhập Email")));
      return;
    }

    setState(() => _isLoading = true);

    // Gọi hàm kiểm tra email
    var customer = await _repo.loginWithEmailOnly(email);

    setState(() => _isLoading = false);

    if (customer != null) {
      // Đăng nhập thành công, chuyển sang màn hình Menu
      // Bạn có thể truyền customerId qua arguments
      Navigator.pushReplacementNamed(
          context,
          AppRoutes.menu,
          arguments: customer['customerId']
      );
    } else {
      // Không tìm thấy email trong hệ thống
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Email không tồn tại! Hãy đăng ký thành viên."))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Đăng nhập - 2251172317")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Chào mừng bạn quay lại!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "Nhập Email để vào App",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _handleLogin,
                child: Text("ĐĂNG NHẬP NGAY"),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
              child: Text("Chưa có tài khoản? Đăng ký tại đây"),
            )
          ],
        ),
      ),
    );
  }
}