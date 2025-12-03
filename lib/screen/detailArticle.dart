import 'package:flutter/material.dart';
import 'package:webapp/controller/article.dart';
import 'package:webapp/model/article.dart';
import 'package:webapp/utils/utils.dart';

class DetailArticle extends StatefulWidget {
  final int articleId;

  const DetailArticle({super.key, required this.articleId});

  @override
  State<DetailArticle> createState() => _DetailArticleState();
}

class _DetailArticleState extends State<DetailArticle> {
  late Future<ArticleDetailModel?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = ArticleController.getDetailArticle(articleId: widget.articleId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),

        title: const Text(
          '원문 기사',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,

      ),
      body: FutureBuilder<ArticleDetailModel?>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Utils.pointColor));
          } else if (snapshot.hasError) {
            return Center(child: Text('기사 로드 실패: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data != null) {
            final article = snapshot.data!;
            return _buildDetailContent(article);
          }
          return const Center(child: Text('기사 상세 정보를 찾을 수 없습니다.'));
        },
      ),
    );
  }

  Widget _buildImageWidget(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[300],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
          const Center(child: Text('이미지 로드 실패')),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(child: CircularProgressIndicator(color: Utils.pointColor));
          },
        ),
      ),
    );
  }

  Widget _buildDetailContent(ArticleDetailModel article) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            // 카테고리/출처
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  article.category,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Utils.pointColor),
                ),
                Text(
                  article.press,
                  style: const TextStyle(fontSize: 16, color: Color(0xFF616161)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 기사 제목
            Text(
              article.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 15),

            // 기자 이름
            Text(
              article.reporter_name ?? '익명 기자',
              style: const TextStyle(fontSize: 15, color: Color(0xFF616161)),
            ),
            const Divider(height: 25, thickness: 1, color: Color(0xFFE0E0E0)),

            // 이미지 영역
            _buildImageWidget(article.image_url),
            const SizedBox(height: 20),

            // 본문 내용
            Text(
              article.body,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}