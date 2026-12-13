class TermsModel {
  final String script;

  TermsModel({
    required this.script,
  });

  factory TermsModel.fromJson(Map<String, dynamic> json) {
    return TermsModel(
      script: json['script']?.toString() ?? '',
    );
  }
}