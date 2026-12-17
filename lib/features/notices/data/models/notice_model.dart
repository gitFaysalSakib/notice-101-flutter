/// Category classification for a [Notice].
enum NoticeCategory {
  general('General'),
  exams('Exams'),
  classes('Classes');

  const NoticeCategory(this.label);

  final String label;
}

class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    this.isRead = false,
  });

  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;

  factory Notice.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final parsedCategory = NoticeCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => NoticeCategory.general,
    );

    return Notice(
      id: json['id'] as String,
      category: parsedCategory,
      titleEn: json['title_en'] as String,
      titleBn: json['title_bn'] as String,
      bodyEn: json['body_en'] as String,
      bodyBn: json['body_bn'] as String,
      publishedAt: json['published_at'] as String,
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'title_en': titleEn,
      'title_bn': titleBn,
      'body_en': bodyEn,
      'body_bn': bodyBn,
      'published_at': publishedAt,
      'is_read': isRead,
    };
  }

  Notice copyWith({
    String? id,
    NoticeCategory? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    String? publishedAt,
    bool? isRead,
  }) {
    return Notice(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Domain response returned by `GET /notices`.
class NoticesFeed {
  const NoticesFeed({required this.serverTime, required this.notices});

  final DateTime serverTime;
  final List<Notice> notices;
}
