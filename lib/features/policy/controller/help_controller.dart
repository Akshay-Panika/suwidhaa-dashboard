import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../core/widget/flutter_toast.dart';
import '../model/help_model.dart';
import '../repository/help_repository.dart';

class HelpController extends GetxController {
  final HelpRepository _repository;

  HelpController({HelpRepository? repository})
      : _repository = repository ?? HelpRepository();

  final RxList<HelpModel> helps = <HelpModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHelps();
  }

  Future<void> fetchHelps({bool showToastOnError = false}) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final list = await _repository.fetchHelps();
      helps.assignAll(list);
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e, 'Failed to load help data.');
      errorMessage.value = msg;
      if (showToastOnError) FlutterToast.error(msg);
    } catch (_) {
      const msg = 'Something went wrong while loading help data.';
      errorMessage.value = msg;
      if (showToastOnError) FlutterToast.error(msg);
    } finally {
      isLoading.value = false;
    }
  }

  Future<HelpModel?> createHelp({
    required String email,
    required String phoneNumber,
    required String feedbackTimeText,
    required String phoneAvailabilityText,
    File? imageFile,
    Uint8List? imageBytes,
    String fileName = 'help_banner.png',
  }) async {
    isSubmitting.value = true;
    try {
      final created = await _repository.createHelp(
        email: email,
        phoneNumber: phoneNumber,
        feedbackTimeText: feedbackTimeText,
        phoneAvailabilityText: phoneAvailabilityText,
        imageFile: imageFile,
        imageBytes: imageBytes,
        fileName: fileName,
      );
      if (created != null) {
        helps.insert(0, created);
        FlutterToast.success('Help data created.');
      } else {
        await fetchHelps();
      }
      return created;
    } on DioException catch (e) {
      FlutterToast.error(_extractErrorMessage(e, 'Failed to create help data.'));
      return null;
    } catch (_) {
      FlutterToast.error('Something went wrong while creating.');
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<HelpModel?> updateHelp({
    required int id,
    required String email,
    required String phoneNumber,
    required String feedbackTimeText,
    required String phoneAvailabilityText,
    File? imageFile,
    Uint8List? imageBytes,
    String fileName = 'help_banner.png',
  }) async {
    isSubmitting.value = true;
    try {
      final updated = await _repository.updateHelp(
        id: id,
        email: email,
        phoneNumber: phoneNumber,
        feedbackTimeText: feedbackTimeText,
        phoneAvailabilityText: phoneAvailabilityText,
        imageFile: imageFile,
        imageBytes: imageBytes,
        fileName: fileName,
      );
      if (updated != null) {
        final idx = helps.indexWhere((m) => m.id == id);
        if (idx != -1) helps[idx] = updated;
        FlutterToast.success('Help data updated.');
      } else {
        await fetchHelps();
      }
      return updated;
    } on DioException catch (e) {
      FlutterToast.error(_extractErrorMessage(e, 'Failed to update.'));
      return null;
    } catch (_) {
      FlutterToast.error('Something went wrong while updating.');
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteHelp(int id) async {
    isSubmitting.value = true;
    try {
      final deleted = await _repository.deleteHelp(id);
      if (deleted) {
        helps.removeWhere((m) => m.id == id);
        FlutterToast.success('Deleted successfully.');
      }
      return deleted;
    } on DioException catch (e) {
      FlutterToast.error(_extractErrorMessage(e, 'Failed to delete.'));
      return false;
    } catch (_) {
      FlutterToast.error('Something went wrong while deleting.');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  String _extractErrorMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] != null) return data['message'].toString();
      if (data['detail'] != null) return data['detail'].toString();
    }
    return e.message ?? fallback;
  }
}