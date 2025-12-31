import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  // Hàm khởi tạo Firebase
  static Future<void> init() async {
    await Firebase.initializeApp();

    // Cấu hình Firestore để hoạt động mượt mà hơn (tùy chọn)
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true, // Cho phép hoạt động ngoại tuyến
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }
}