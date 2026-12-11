import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../../../core/widget/flutter_toast.dart';
import '../model/privacy_model.dart';

class PrivacyController extends GetxController {
  var isLoading = true.obs;
  var isSubmitting = false.obs;

  var header = Rxn<PrivacyHeaderModel>();
  var policies = <PrivacyPolicyItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      final response = await ApiClient.dio.get(ApiUrls.privacyGet);
      final data = PrivacyPolicyResponse.fromJson(response.data);

      header.value = data.header;
      policies.assignAll(data.policies);
    } catch (e) {
      FlutterToast.error('Failed to fetch privacy data');
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> updateHeader(String title, String subtitle) async {
    try {
      isSubmitting.value = true;
      await ApiClient.dio.put(
        ApiUrls.privacyHeader,
        data: {'title': title, 'subtitle': subtitle},
      );
      FlutterToast.success('Header updated successfully');
      fetchData(); // Data refresh karein
    } on DioException catch (e) {
      // ✅ Agar error aaye toh console me print hoga
      print('Update Header Error: ${e.response?.statusCode} - ${e.response?.data}');
      FlutterToast.error('Failed to update: ${e.response?.statusCode}');
    } catch (e) {
      FlutterToast.error('Something went wrong');
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> savePolicy({
    int? id,
    required int index,
    required String title,
    required String description,
  }) async {
    try {
      isSubmitting.value = true;
      final data = {
        'index': index,
        'title': title,
        'description': description,
      };

      if (id == null) {
        await ApiClient.dio.post(ApiUrls.privacyCreate, data: data);
        FlutterToast.success('Policy added');
      } else {
        await ApiClient.dio.put('${ApiUrls.privacyUpdate}$id/', data: data);
        FlutterToast.success('Policy updated');
      }
      fetchData();
    } on DioException catch (e) {
      if (e.response?.data is Map && e.response!.data.containsKey('index')) {
        FlutterToast.error('This Index number already exists!');
      } else {
        FlutterToast.error('Failed to save policy');
      }
    } catch (e) {
      FlutterToast.error('Something went wrong');
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deletePolicy(int id) async {
    try {
      isSubmitting.value = true;
      await ApiClient.dio.delete('${ApiUrls.privacyDelete}$id/');
      FlutterToast.success('Policy deleted');
      fetchData();
    } catch (e) {
      FlutterToast.error('Failed to delete policy');
    } finally {
      isSubmitting.value = false;
    }
  }
}