class HelpModel {
  final int id;
  final String bannerImage;
  final String email;
  final String phoneNumber;
  final String feedbackTimeText;
  final String phoneAvailabilityText;
  final String? createdAt;
  final String? updatedAt;

  HelpModel({
    required this.id,
    required this.bannerImage,
    required this.email,
    required this.phoneNumber,
    required this.feedbackTimeText,
    required this.phoneAvailabilityText,
    this.createdAt,
    this.updatedAt,
  });

  factory HelpModel.fromJson(Map<String, dynamic> json) {
    return HelpModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      bannerImage: (json['banner_image'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      feedbackTimeText: (json['feedback_time_text'] ?? '').toString(),
      phoneAvailabilityText: (json['phone_availability_text'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}