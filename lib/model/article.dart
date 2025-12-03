class ArticleDetailModel {
  final int article_id;
  final String title;
  final String press;
  final String? reporter_name;
  final String category;
  final String body;
  final String? image_url;

  ArticleDetailModel({
    required this.article_id,
    required this.title,
    required this.press,
    this.reporter_name,
    required this.category,
    required this.body,
    this.image_url,
  });

  factory ArticleDetailModel.fromJson(Map<String, dynamic> json) {
    return ArticleDetailModel(
      article_id: json['article_id'] as int,
      title: json['title'] as String? ?? '제목 없음',
      press: json['press'] as String? ?? '출처 불명',
      reporter_name: json['reporter_name'] as String?,
      category: json['category'] as String? ?? '종합',
      body: json['body'] as String? ?? '기사 본문 없음',
      image_url: json['image_url'] as String?,
    );
  }
}