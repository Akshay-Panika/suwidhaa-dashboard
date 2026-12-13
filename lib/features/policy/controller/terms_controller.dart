import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../../../core/widget/flutter_toast.dart';
import '../model/terms_model.dart';

class TermsController extends GetxController {
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  final terms = Rxn<TermsModel>();
  final script = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  // GET TERMS
  Future<void> fetchData() async {
    try {
      isLoading.value = true;

      final response = await ApiClient.dio.get(
        ApiUrls.termsGet,
      );

      if (response.data is! Map) {
        throw Exception('Invalid Terms & Conditions response');
      }

      final data = TermsModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      terms.value = data;
      script.value = data.script;
    } on DioException catch (e) {
      FlutterToast.error(
        e.response?.data is Map
            ? (e.response?.data['detail']?.toString() ??
            'Failed to fetch Terms & Conditions')
            : 'Failed to fetch Terms & Conditions',
      );
    } catch (e) {
      FlutterToast.error('Failed to fetch Terms & Conditions');
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE TERMS SCRIPT
  Future<void> updateScript(String value) async {
    try {
      isSubmitting.value = true;

      await ApiClient.dio.put(
        ApiUrls.termsUpdate(1),
        data: {
          'script': value,
        },
      );

      script.value = value;

      terms.value = TermsModel(
        script: value,
      );

      FlutterToast.success(
        'Terms & Conditions updated successfully',
      );
    } on DioException catch (e) {
      print(
        'Terms Update Error: '
            '${e.response?.statusCode} - ${e.response?.data}',
      );

      FlutterToast.error(
        'Failed to update Terms & Conditions',
      );
    } catch (e) {
      FlutterToast.error('Something went wrong');
    } finally {
      isSubmitting.value = false;
    }
  }
}