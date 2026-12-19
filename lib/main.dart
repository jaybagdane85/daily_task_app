import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'core/database/sqflite_ffi_init.dart'
    if (dart.library.html) 'core/database/sqflite_ffi_init_stub.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/task_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabaseFactory();

  await GetStorage.init();
  Get.put(const FlutterSecureStorage());
  Get.put(LocalStorageService());
  Get.put(TaskService());

  runApp(const TaskFlowApp());
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Daily Task',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialBinding: InitialBinding(),
    initialRoute: Routes.splash,
    getPages: AppPages.pages,
  );
}
