class PrivacyHeaderModel {
  final String title;
  final String subtitle;

  PrivacyHeaderModel({required this.title, required this.subtitle});

  factory PrivacyHeaderModel.fromJson(Map<String, dynamic> json) {
    return PrivacyHeaderModel(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
    );
  }
}

class PrivacyPolicyItem {
  final int id;
  final int index;
  final String title;
  final String description;

  PrivacyPolicyItem({
    required this.id,
    required this.index,
    required this.title,
    required this.description,
  });

  factory PrivacyPolicyItem.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyItem(
      id: json['id'] ?? 0,
      index: json['index'] ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class PrivacyPolicyResponse {
  final PrivacyHeaderModel header;
  final List<PrivacyPolicyItem> policies;

  PrivacyPolicyResponse({required this.header, required this.policies});

  factory PrivacyPolicyResponse.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyResponse(
      header: PrivacyHeaderModel.fromJson(
        (json['header'] as Map?)?.cast<String, dynamic>() ?? {},
      ),
      policies: (json['policies'] as List? ?? [])
          .map((e) => PrivacyPolicyItem.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}