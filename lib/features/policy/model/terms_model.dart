class TermsHeaderModel {
  final String title;
  final String subtitle;

  TermsHeaderModel({required this.title, required this.subtitle});

  factory TermsHeaderModel.fromJson(Map<String, dynamic> json) {
    return TermsHeaderModel(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
    );
  }
}

class TermsPolicyItem {
  final int id;
  final int index;
  final String title;
  final String description;

  TermsPolicyItem({
    required this.id,
    required this.index,
    required this.title,
    required this.description,
  });

  factory TermsPolicyItem.fromJson(Map<String, dynamic> json) {
    return TermsPolicyItem(
      id: json['id'] ?? 0,
      index: json['index'] ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class TermsPolicyResponse {
  final TermsHeaderModel header;
  final List<TermsPolicyItem> policies;

  TermsPolicyResponse({required this.header, required this.policies});

  factory TermsPolicyResponse.fromJson(Map<String, dynamic> json) {
    return TermsPolicyResponse(
      header: TermsHeaderModel.fromJson(
        (json['header'] as Map?)?.cast<String, dynamic>() ?? {},
      ),
      policies: (json['policies'] as List? ?? [])
          .map((e) => TermsPolicyItem.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}