class ShortModel {
  final int topic_id;
  final String title;
  final String script;
  final List<String> hashtags;
  final String image_url;

  ShortModel({
    required this.topic_id,
    required this.title,
    required this.script,
    required this.hashtags,
    required this.image_url,
  });

  factory ShortModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> hashtagsJson = json['hashtags'] ?? [];

    final List<String> parsedHashtags = hashtagsJson
        .whereType<String>()
        .toList();

    return ShortModel(
      topic_id: json['topic_id'] ?? 0,
      title: json['title'] ?? '제목 없음',
      script: json['script'] ?? '내용 없음',
      hashtags: parsedHashtags,
      image_url: json['image_url'] ?? '',
    );
  }
}