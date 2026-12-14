import 'package:get/get.dart';
import '../controller/delete_policy_controller.dart';

class DeletePolicyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeletePolicyController>(
          () => DeletePolicyController(),
    );
  }
}