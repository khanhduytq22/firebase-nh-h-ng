import 'package:flutter/material.dart';
// Import tất cả các file màn hình của bạn
import 'screen/Login_Screen.dart';
import 'screen/Register_Screen.dart';
import 'screen/Menu_Screen.dart';
import 'screen/Menu_Item_Detail_Screen.dart';
import 'screen/Reservation_Screen.dart';
import 'screen/MyReservationsScreen.dart';
import 'screen/ReservationDetailScreen.dart';
import 'screen/MyReservationsScreen.dart';

class AppRoutes {
  // Định nghĩa tên các Route
  static const String login = '/login';
  static const String register = '/register';
  static const String menu = '/menu';
  static const String itemDetail = '/item_detail';
  static const String reservationForm = '/reservation_form';
  static const String myReservations = '/my_reservations';
  static const String reservationDetail = '/reservation_detail';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => LoginScreen(),
      register: (context) => RegisterScreen(),
      menu: (context) => MenuScreen(),
      // Đối với các màn hình nhận tham số (arguments), bạn có thể xử lý ở đây hoặc bên trong màn hình đó
      myReservations: (context) => MyReservationsScreen(),
    };
  }

  // Hàm xử lý Route đặc biệt cho các màn hình cần truyền tham số phức tạp
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case itemDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => MenuItemDetail(item: args['item'], id: args['id']),
        );
      case reservationForm:
        final customerId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (context) => ReservationFormScreen(customerId: customerId),
        );
      case reservationDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => ReservationDetailScreen(res: args['res'], resId: args['resId']),
        );
      default:
        return null;
    }
  }
}