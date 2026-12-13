
class PrivacyPolicyModel {
  final String script;

  PrivacyPolicyModel({
    required this.script,
  });

  factory PrivacyPolicyModel.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyModel(
      script: json['script']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'script': script,
    };
  }
}
