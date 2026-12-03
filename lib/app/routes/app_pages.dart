import 'package:get/get.dart';
import '../modules/admin_home/admin_home_binding.dart';
import '../modules/admin_home/admin_home_view.dart';
import '../modules/auth/login_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/consultant_home/consultant_home_binding.dart';
import '../modules/consultant_home/consultant_home_view.dart';
import '../modules/home/home_binding.dart';
import '../modules/home/home_view.dart';
import '../modules/register/register_binding.dart';
import '../modules/register/register_view.dart';
import '../modules/reservation/reservation_binding.dart';
import '../modules/reservation/reservation_view.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.login;

  static final routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.consultantHome,
      page: () => const ConsultantHomeView(),
      binding: ConsultantHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.adminHome,
      page: () => const AdminHomeView(),
      binding: AdminHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.reservation,
      page: () => const ReservationView(),
      binding: ReservationBinding(),
    ),
  ];
}