import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../../../core/widget/flutter_toast.dart';
import '../model/delete_policy_model.dart';

class DeletePolicyController extends GetxController {
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  final deletePolicy = Rxn<DeletePolicyModel>();
  final script = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  // GET DELETE POLICY
  Future<void> fetchData() async {
    try {
      isLoading.value = true;

      final response = await ApiClient.dio.get(
        ApiUrls.deletePolicyGet,
      );

      if (response.data is! Map) {
        throw Exception('Invalid Delete Policy response');
      }

      final data = DeletePolicyModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      deletePolicy.value = data;
      script.value = data.script;
    } on DioException catch (e) {
      FlutterToast.error(
        e.response?.data is Map
            ? (e.response?.data['detail']?.toString() ??
            'Failed to fetch Delete Policy')
            : 'Failed to fetch Delete Policy',
      );
    } catch (e) {
      FlutterToast.error('Failed to fetch Delete Policy');
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE DELETE POLICY SCRIPT
  Future<void> updateScript(String value) async {
    try {
      isSubmitting.value = true;

      await ApiClient.dio.put(
        ApiUrls.deletePolicyUpdate(1),
        data: {
          'script': value,
        },
      );

      script.value = value;

      deletePolicy.value = DeletePolicyModel(
        script: value,
      );

      FlutterToast.success(
        'Delete Policy updated successfully',
      );
    } on DioException catch (e) {
      print(
        'Delete Policy Update Error: '
            '${e.response?.statusCode} - ${e.response?.data}',
      );

      FlutterToast.error(
        'Failed to update Delete Policy',
      );
    } catch (e) {
      FlutterToast.error('Something went wrong');
    } finally {
      isSubmitting.value = false;
    }
  }
}