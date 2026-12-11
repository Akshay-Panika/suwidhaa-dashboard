import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_urls.dart';
import '../model/help_model.dart';

class HelpRepository {
  final Dio _dio;

  HelpRepository({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  Future<List<HelpModel>> fetchHelps() async {
    final response = await _dio.get(ApiUrls.helpList);
    final rawData = response.data;

    List<dynamic> list = const [];
    if (rawData is Map<String, dynamic> && rawData['data'] is List) {
      list = rawData['data'] as List<dynamic>;
    } else if (rawData is List) {
      list = rawData;
    }

    return list
        .whereType<Map>()
        .map((e) => HelpModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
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
    final Map<String, dynamic> fields = {
      'email': email,
      'phone_number': phoneNumber,
      'feedback_time_text': feedbackTimeText,
      'phone_availability_text': phoneAvailabilityText,
    };

    if (imageBytes != null) {
      fields['banner_image'] = MultipartFile.fromBytes(imageBytes, filename: fileName);
    } else if (imageFile != null) {
      fields['banner_image'] = await MultipartFile.fromFile(imageFile.path, filename: fileName);
    }

    final formData = FormData.fromMap(fields);
    final response = await _dio.post(
      ApiUrls.helpCreate,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    return _parseHelpResponse(response.data);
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
    final Map<String, dynamic> fields = {
      'email': email,
      'phone_number': phoneNumber,
      'feedback_time_text': feedbackTimeText,
      'phone_availability_text': phoneAvailabilityText,
    };

    if (imageBytes != null) {
      fields['banner_image'] = MultipartFile.fromBytes(imageBytes, filename: fileName);
    } else if (imageFile != null) {
      fields['banner_image'] = await MultipartFile.fromFile(imageFile.path, filename: fileName);
    }

    final formData = FormData.fromMap(fields);
    final response = await _dio.put( // Backend update uses PUT/PATCH
      ApiUrls.helpUpdate(id),
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    return _parseHelpResponse(response.data);
  }

  Future<bool> deleteHelp(int id) async {
    final response = await _dio.delete(ApiUrls.helpDelete(id));
    final rawData = response.data;
    if (rawData is Map<String, dynamic> && rawData['success'] == false) {
      return false;
    }
    return true;
  }

  HelpModel? _parseHelpResponse(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map) {
        return HelpModel.fromJson(Map<String, dynamic>.from(rawData['data'] as Map));
      }
      if (rawData['id'] != null) {
        return HelpModel.fromJson(rawData);
      }
    }
    return null;
  }
}