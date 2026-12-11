import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../../../core/widget/flutter_toast.dart';
import '../model/terms_model.dart';

class TermsController extends GetxController {
  var isLoading = true.obs;
  var isSubmitting = false.obs;

  var header = Rxn<TermsHeaderModel>();
  var policies = <TermsPolicyItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      final response = await ApiClient.dio.get(ApiUrls.termsGet);
      final data = TermsPolicyResponse.fromJson(response.data);

      header.value = data.header;
      policies.assignAll(data.policies);
    } catch (e) {
      FlutterToast.error('Failed to fetch terms data');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateHeader(String title, String subtitle) async {
    try {
      isSubmitting.value = true;
      await ApiClient.dio.put(
        ApiUrls.termsHeader,
        data: {'title': title, 'subtitle': subtitle},
      );
      FlutterToast.success('Header updated successfully');
      fetchData();
    } on DioException catch (e) {
      print('Update Header Error: ${e.response?.statusCode} - ${e.response?.data}');
      FlutterToast.error('Failed to update header');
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
        await ApiClient.dio.post(ApiUrls.termsCreate, data: data);
        FlutterToast.success('Terms policy added');
      } else {
        await ApiClient.dio.put('${ApiUrls.termsUpdate}$id/', data: data);
        FlutterToast.success('Terms policy updated');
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
      await ApiClient.dio.delete('${ApiUrls.termsDelete}$id/');
      FlutterToast.success('Terms policy deleted');
      fetchData();
    } catch (e) {
      FlutterToast.error('Failed to delete policy');
    } finally {
      isSubmitting.value = false;
    }
  }
}