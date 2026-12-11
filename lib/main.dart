import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/network/dio_client.dart';
import 'core/routes/app_pages.dart';
import 'core/services/network_service.dart';
import 'core/storage/token_storage_service.dart';
import 'core/widgets/global_connection_banner.dart';
import 'features/categories/data/datasources/category_local_source.dart';
import 'features/categories/data/datasources/drift/app_database.dart';
import 'features/categories/data/datasources/drift/drift_category_local_source.dart';
import 'features/categories/data/datasources/hive/hive_category_local_source.dart';

// مفتاح التبديل بين محرك التخزين Hive (true) و Drift SQLite (false) بسطر واحد
const bool useHiveStorage = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Hive.initFlutter();
  final categoriesBox = await Hive.openBox('categories_box');

  final tokenStorage = Get.put<TokenStorageService>(
    TokenStorageService(),
    permanent: true,
  );
  Get.put<DioClient>(
    DioClient(tokenStorage: tokenStorage),
    permanent: true,
  );

  // تسجيل خدمة مراقبة الشبكة العالمية
  Get.put<NetworkService>(
    NetworkService(),
    permanent: true,
  );

  // تسجيل مصدر التخزين المحلي بناءً على مفتاح useHiveStorage
  final CategoryLocalSource localSource = useHiveStorage
      ? HiveCategoryLocalSource(categoriesBox)
      : DriftCategoryLocalSource(AppDatabase());

  Get.put<CategoryLocalSource>(localSource, permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Categories App',
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.initialRoute,
      getPages: AppPages.routes,
      builder: (context, child) {
        return Column(
          children: [
            const GlobalConnectionBanner(),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
    );
  }
}