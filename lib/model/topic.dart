class RepresentativeArticle {
  final int article_id;
  final String original_title;
  final String? reporter_name;
  final String source_name;

  RepresentativeArticle({
    required this.article_id,
    required this.original_title,
    this.reporter_name,
    required this.source_name,
  });

  factory RepresentativeArticle.fromJson(Map<String, dynamic> json) {
    return RepresentativeArticle(
      article_id: json['article_id'] as int,
      original_title: json['original_title'] as String,
      reporter_name: json['reporter_name'] as String?,
      source_name: json['source_name'] as String,
    );
  }
}

class TopicDetailModel {
  final int topic_id;
  final String ai_neutral_headline;
  final String ai_core_summary;
  final String category;
  final String topic_body;
  final RepresentativeArticle article;

  TopicDetailModel({
    required this.topic_id,
    required this.ai_neutral_headline,
    required this.ai_core_summary,
    required this.category,
    required this.topic_body,
    required this.article,
  });

  factory TopicDetailModel.fromJson(Map<String, dynamic> json) {
    return TopicDetailModel(
      topic_id: json['topic_id'] as int,
      ai_neutral_headline: json['ai_neutral_headline'] as String,
      ai_core_summary: json['ai_core_summary'] as String,
      category: json['category'] as String,
      topic_body: json['topic_body'] as String,
      article: RepresentativeArticle.fromJson(json['article']),
    );
  }
}

class TopicModel {
  final int topic_id;
  final String image_url;
  final String ai_neutral_headline;
  final String category;

  TopicModel({
    required this.topic_id,
    required this.image_url,
    required this.ai_neutral_headline,
    required this.category,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) {

    return TopicModel(
      topic_id: json['topic_id'] as int,
      image_url: json['image_url'] as String? ?? '',
      ai_neutral_headline: json['ai_neutral_headline'] as String,
      category: json['category'] as String? ?? '종합',
    );
  }
}