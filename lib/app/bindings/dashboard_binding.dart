import 'package:get/get.dart';
import '../../modules/dashboard/controllers/task_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskController>(() => TaskController(), fenix: true);
  }
}
