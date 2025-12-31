import 'package:flutter/material.dart';
import '../repo/Customer_Repository.dart';
import '../models/Customer.dart';
import '../app_routes.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = CustomerRepository();
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  List<String> availablePreferences = ["vegetarian", "spicy", "seafood", "sweets"];
  List<String> selectedPreferences = [];

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        String email = _emailController.text.trim();

        // 1. Kiểm tra xem email đã tồn tại trong hệ thống chưa
        var existingUser = await _repo.getCustomerById(email);
        if (existingUser != null) {
          throw "Email này đã được đăng ký. Vui lòng dùng email khác!";
        }

        // 2. Tạo đối tượng Customer mới.
        // Dùng email làm ID để quản lý tập trung
        await _repo.addCustomer(Customer(
          id: email,
          email: email,
          fullName: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          preferences: selectedPreferences,
          loyaltyPoints: 0, // Khởi tạo điểm bằng 0
          isActive: true,
        ));

        // 3. Thông báo thành công và điều hướng
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Đăng ký thành công! Chào mừng ${_nameController.text} - 2251172317"))
        );

        // Quay về màn hình Login để người dùng thực hiện đăng nhập
        Navigator.pop(context);

      } catch (e) {
        // Xử lý lỗi hệ thống hoặc lỗi trùng email
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi: $e"), backgroundColor: Colors.red),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Đăng ký thành viên - 2251172317"), // Mã SV
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Thông tin cá nhân", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 15),
              TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(labelText: "Email (Dùng để đăng nhập)", border: OutlineInputBorder()),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v!.isEmpty || !v.contains("@") ? "Email không hợp lệ" : null
              ),
              SizedBox(height: 10),
              TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: "Họ và tên", border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? "Vui lòng nhập tên" : null
              ),
              SizedBox(height: 10),
              TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(labelText: "Số điện thoại", border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone
              ),
              SizedBox(height: 10),
              TextFormField(
                  controller: _addressController,
                  decoration: InputDecoration(labelText: "Địa chỉ", border: OutlineInputBorder())
              ),

              SizedBox(height: 20),
              Text("Sở thích ăn uống:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: availablePreferences.map((pref) {
                  return FilterChip(
                    label: Text(pref),
                    selected: selectedPreferences.contains(pref),
                    selectedColor: Colors.orange.withOpacity(0.5),
                    onSelected: (bool selected) {
                      setState(() {
                        selected ? selectedPreferences.add(pref) : selectedPreferences.remove(pref);
                      });
                    },
                  );
                }).toList(),
              ),

              SizedBox(height: 30),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                  child: Text("ĐĂNG KÝ NGAY", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}