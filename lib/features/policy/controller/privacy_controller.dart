
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../../../core/widget/flutter_toast.dart';

import '../model/privacy_model.dart';

class PrivacyController extends GetxController {
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  final privacy = Rxn<PrivacyPolicyModel>();

  static const int privacyId = 1;

  @override
  void onInit() {
    super.onInit();
    fetchPrivacy();
  }

  // GET - Fetch Privacy Script
  Future<void> fetchPrivacy() async {
    try {
      isLoading.value = true;

      final response = await ApiClient.dio.get(
        ApiUrls.privacyGet,
      );

      privacy.value = PrivacyPolicyModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      print('Privacy Fetch Error: ${e.response?.data}');
      FlutterToast.error('Failed to fetch privacy policy');
    } catch (e) {
      print('Privacy Fetch Error: $e');
      FlutterToast.error('Something went wrong');
    } finally {
      isLoading.value = false;
    }
  }

  // PUT - Update Complete Privacy Script
  Future<bool> savePrivacy(String script) async {
    if (script.trim().isEmpty) {
      FlutterToast.error('Please enter privacy policy script');
      return false;
    }

    try {
      isSubmitting.value = true;

      final response = await ApiClient.dio.put(
        ApiUrls.privacyUpdate(privacyId),
        data: {
          'script': script,
        },
      );

      privacy.value = PrivacyPolicyModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      FlutterToast.success('Privacy Policy saved successfully');

      return true;
    } on DioException catch (e) {
      print(
        'Privacy Save Error: ${e.response?.statusCode} - ${e.response?.data}',
      );

      FlutterToast.error('Failed to save privacy policy');

      return false;
    } catch (e) {
      print('Privacy Save Error: $e');
      FlutterToast.error('Something went wrong');

      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
