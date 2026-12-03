import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/global_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await Supabase.initialize(
    url: 'https://kozcasfwiovirmjkrdbo.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtvemNhc2Z3aW92aXJtamtyZGJvIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc5NjI2OTkwNSwiZXhwIjoyMTExODQ1OTA1fQ.tirMG-M2eIq__feEFsMSBk0DyGFMNChM5IO1dN4Nko4',
  );

  final storageService = StorageService();
  final hasSession = await storageService.hasSession();

  String initialRoute = AppRoutes.login;
  if (hasSession) {
    final user = await storageService.getUser();
    final rolId = user?.rolId;

    if (rolId == 1) {
      initialRoute = AppRoutes.adminHome;
    } else if (rolId == 2) {
      initialRoute = AppRoutes.consultantHome;
    } else {
      initialRoute = AppRoutes.home;
    }
  }

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Reservas Consultoría',
      debugShowCheckedModeBanner: false,
      initialBinding: GlobalBindings(),
      initialRoute: initialRoute,
      getPages: AppPages.routes,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
    );
  }
}