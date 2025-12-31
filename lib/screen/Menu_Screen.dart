import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Menu_Item_Detail_Screen.dart';
import '../app_routes.dart';

class MenuScreen extends StatefulWidget {
  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String searchQuery = "";
  String? selectedCategory;
  bool filterVegetarian = false;
  bool filterSpicy = false;

  // Biến lưu ID đơn đặt bàn đang hoạt động
  String? activeResId;

  final List<String> categories = ["Tất cả", "Appetizer", "Main Course", "Dessert", "Beverage", "Soup"];

  @override
  void initState() {
    super.initState();
    // Tự động tìm đơn hàng đang hoạt động của khách khi vừa vào màn hình
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _findActiveReservation();
    });
  }

  // Hàm tìm kiếm đơn hàng chưa thanh toán trên Firestore
  Future<void> _findActiveReservation() async {
    final customerId = ModalRoute.of(context)!.settings.arguments as String? ?? "2251172317";

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('reservations')
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: ['pending', 'confirmed', 'seated'])
          .orderBy('reservationDate', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          activeResId = snapshot.docs.first.id;
        });
      }
    } catch (e) {
      print("Lỗi khi tìm đơn hàng cũ: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lấy customerId từ arguments (đã truyền từ màn hình Login)
    final customerId = ModalRoute.of(context)!.settings.arguments as String? ?? "2251172317";

    return Scaffold(
      appBar: AppBar(
        title: Text("Menu Nhà Hàng - 2251172317"),
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.myReservations, arguments: customerId),
          )
        ],
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (activeResId != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: FloatingActionButton.extended(
                heroTag: "active_res_fab",
                onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.reservationDetail,
                    arguments: {'resId': activeResId, 'res': {}}
                ),
                label: Text("Đơn hiện tại"),
                icon: Icon(Icons.shopping_basket),
                backgroundColor: Colors.green,
              ),
            ),
          FloatingActionButton(
            heroTag: "add_item_fab",
            onPressed: () => _showAddMenuItemForm(context),
            backgroundColor: Colors.orange,
            child: Icon(Icons.add),
            tooltip: "Thêm món mới",
          ),
        ],
      ),

      body: Column(
        children: [
          // BANNER TRẠNG THÁI ĐẶT BÀN
          Container(
            width: double.infinity,
            margin: EdgeInsets.all(10),
            padding: EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: activeResId == null
                      ? [Colors.orange, Colors.deepOrange]
                      : [Colors.green, Colors.teal]
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Icon(
                    activeResId == null ? Icons.restaurant_menu : Icons.check_circle,
                    color: Colors.white,
                    size: 40
                ),
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          activeResId == null ? "Bạn chưa có chỗ?" : "Đã đặt bàn thành công!",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                      Text(
                          activeResId == null
                              ? "Đặt bàn ngay để gọi món"
                              : "Mã bàn: ${activeResId!.substring(activeResId!.length - 6)}",
                          style: TextStyle(color: Colors.white70, fontSize: 12)
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: activeResId == null ? Colors.orange : Colors.green
                  ),
                  onPressed: () async {
                    // Mở form đặt bàn và chờ kết quả trả về
                    final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.reservationForm,
                        arguments: customerId
                    );

                    if (result != null && result is String) {
                      setState(() {
                        activeResId = result;
                      });
                    }
                  },
                  child: Text(activeResId == null ? "ĐẶT BÀN" : "ĐỔI BÀN"),
                )
              ],
            ),
          ),

          // THANH TÌM KIẾM
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Tìm món ăn...",
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none
                ),
              ),
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
            ),
          ),

          // BỘ LỌC CATEGORY VÀ CHAY/CAY
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                ...categories.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 5.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selectedCategory == cat || (cat == "Tất cả" && selectedCategory == null),
                    onSelected: (selected) {
                      setState(() => selectedCategory = cat == "Tất cả" ? null : cat);
                    },
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: FilterChip(
                    label: Text("Món Chay"),
                    selected: filterVegetarian,
                    onSelected: (v) => setState(() => filterVegetarian = v),
                    avatar: Icon(Icons.eco, size: 16, color: Colors.green),
                  ),
                ),
                FilterChip(
                  label: Text("Món Cay"),
                  selected: filterSpicy,
                  onSelected: (v) => setState(() => filterSpicy = v),
                  avatar: Icon(Icons.whatshot, size: 16, color: Colors.red),
                ),
              ],
            ),
          ),

          // HIỂN THỊ DANH SÁCH MÓN ĂN (REAL-TIME)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('menu_items').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Lỗi kết nối Firebase"));
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                // Lọc dữ liệu tại chỗ (Client-side filtering)
                var docs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  bool matchesSearch = data['name'].toString().toLowerCase().contains(searchQuery);
                  bool matchesVeg = filterVegetarian ? data['isVegetarian'] == true : true;
                  bool matchesSpicy = filterSpicy ? data['isSpicy'] == true : true;
                  bool matchesCat = selectedCategory == null || data['category'] == selectedCategory;
                  return matchesSearch && matchesVeg && matchesSpicy && matchesCat;
                }).toList();

                if (docs.isEmpty) return Center(child: Text("Không tìm thấy món phù hợp"));

                return GridView.builder(
                  padding: EdgeInsets.all(10),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var item = docs[index].data() as Map<String, dynamic>;
                    String itemId = docs[index].id;
                    return _buildMenuCard(context, item, itemId, activeResId);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, Map<String, dynamic> item, String id, String? currentResId) {
    bool isAvailable = item['isAvailable'] ?? true;

    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => MenuItemDetail(
                  item: item,
                  id: id,
                  currentReservationId: currentResId
              )
          )
      ),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Image.network(
                    item['imageUrl'] ?? 'https://picsum.photos/200',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: Colors.grey[300], child: Icon(Icons.fastfood, color: Colors.grey)),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'] ?? 'Không tên', style: TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      SizedBox(height: 4),
                      Text("${item['price']} VNĐ", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14)),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber),
                          Text(" ${item['rating'] ?? 5.0}", style: TextStyle(fontSize: 12)),
                          Spacer(),
                          if (item['isVegetarian'] == true) Icon(Icons.eco, size: 16, color: Colors.green),
                          if (item['isSpicy'] == true) Icon(Icons.whatshot, size: 16, color: Colors.red),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isAvailable)
              Container(
                color: Colors.black45,
                child: Center(child: Text("HẾT MÓN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddMenuItemForm(BuildContext context) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descController = TextEditingController();
    String currentCat = "Main Course";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Thêm Món Mới - 2251172317", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
            SizedBox(height: 10),
            TextField(controller: nameController, decoration: InputDecoration(labelText: "Tên món ăn")),
            TextField(controller: priceController, decoration: InputDecoration(labelText: "Giá (VNĐ)"), keyboardType: TextInputType.number),
            TextField(controller: descController, decoration: InputDecoration(labelText: "Mô tả nguyên liệu")),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: currentCat,
              decoration: InputDecoration(labelText: "Danh mục"),
              items: categories.where((c) => c != "Tất cả").map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => currentCat = v!,
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                onPressed: () async {
                  if (nameController.text.isNotEmpty && priceController.text.isNotEmpty) {
                    await FirebaseFirestore.instance.collection('menu_items').add({
                      'name': nameController.text,
                      'price': double.parse(priceController.text),
                      'description': descController.text,
                      'category': currentCat,
                      'isAvailable': true,
                      'isVegetarian': false,
                      'isSpicy': false,
                      'rating': 5.0,
                      'imageUrl': 'https://picsum.photos/seed/${DateTime.now().millisecond}/200',
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                    Navigator.pop(context);
                  }
                },
                child: Text("XÁC NHẬN THÊM"),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}