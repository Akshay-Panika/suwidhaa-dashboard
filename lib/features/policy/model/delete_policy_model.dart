class DeletePolicyModel {
  final String script;

  DeletePolicyModel({
    required this.script,
  });

  factory DeletePolicyModel.fromJson(Map<String, dynamic> json) {
    return DeletePolicyModel(
      script: json['script']?.toString() ?? '',
    );
  }
}