import 'package:get/get.dart';
import '../controller/help_controller.dart';
import '../repository/help_repository.dart';

class HelpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HelpRepository>(() => HelpRepository(), fenix: true);
    Get.lazyPut<HelpController>(
          () => HelpController(repository: Get.find<HelpRepository>()),
      fenix: true,
    );
  }
}