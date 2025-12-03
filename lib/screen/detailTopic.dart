import 'package:flutter/material.dart';
import 'package:webapp/controller/topic.dart';
import 'package:webapp/model/topic.dart';
import 'package:webapp/screen/detailArticle.dart';
import 'package:webapp/screen/detailDebate.dart';
import 'package:webapp/utils/localCount.dart';
import 'package:webapp/utils/utils.dart';

class DetailTopic extends StatefulWidget {
  final int topicId;
  final String imageUrl;

  const DetailTopic({
    super.key,
    required this.topicId,
    required this.imageUrl,
  });

  @override
  State<DetailTopic> createState() => _DetailTopicState();
}

class _DetailTopicState extends State<DetailTopic> {
  TopicDetailModel? _topicDetail;
  DateTime? _startTime;
  static const int MINIMUM_READ_SECONDS = 8;

  late Future<TopicDetailModel?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = TopicController.getDetailTopic(topicId: widget.topicId);

    _startTime = DateTime.now();
    LocalCounter.printAllCounts();
  }

  void _checkAndCountActivity(TopicDetailModel detail) async {
    if (_startTime == null) return;

    final duration = DateTime.now().difference(_startTime!);

    if (duration.inSeconds >= MINIMUM_READ_SECONDS) {
      final category = detail.category;

      print('${duration.inSeconds}초 머무름. 카테고리: $category');

      // 1. 토픽 총 개수 증가
      await LocalCounter.incrementCount('topic_count');

      // 2. 총 읽은 횟수 증가
      await LocalCounter.incrementCount('total_read_count');

      // 3. 카테고리별 토픽 카운트 증가
      await LocalCounter.incrementCategoryCount('category_topic_map', category);

      _startTime = null; // 중복 카운트 방지

    } else {
      print(' ${duration.inSeconds}초 머무름. 조건 미충족. 건너뜀.');
    }
    LocalCounter.printAllCounts();
  }

  @override
  void dispose() {
    if (_topicDetail != null) {
      _checkAndCountActivity(_topicDetail!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<TopicDetailModel?>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Utils.pointColor));
          } else if (snapshot.hasError) {
            return Center(child: Text('데이터 로드 실패: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data != null) {
            final topicDetail = snapshot.data!;
            return _buildDetailContent(topicDetail);
          }
          return const Center(child: Text('토픽 상세 정보를 찾을 수 없습니다.'));
        },
      ),
    );
  }

  Widget _buildImageWidget() {
    final displayImageUrl = widget.imageUrl;

    if (displayImageUrl.isEmpty) {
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
        color: Colors.grey[300], // 로딩 중 배경색
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          displayImageUrl,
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


  Widget _buildDetailContent(TopicDetailModel detail) {
    _topicDetail = detail;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.category,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Utils.pointColor,
              ),
            ),
            const SizedBox(height: 5),

            Text(
              detail.ai_neutral_headline,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 15),

            _buildImageWidget(),
            const SizedBox(height: 20),

            Text(
              detail.ai_core_summary,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Text(
                  detail.article.source_name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF616161)),
                ),
                const Text(' ', style: TextStyle(fontSize: 15)),
                Text(
                  detail.article.reporter_name ?? '',
                  style: const TextStyle(fontSize: 15, color: Color(0xFF616161)),
                ),
              ],
            ),
            const Divider(height: 25, thickness: 1, color: Color(0xFFE0E0E0)),

            GestureDetector(
              onTap: () async {
                final DateTime? tempStartTime = _startTime;
                _startTime = null;

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailArticle(
                      articleId: detail.article.article_id,
                      // category: detail.category,
                    ),
                  ),
                );

                _startTime = DateTime.now();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  detail.article.original_title,
                  style: const TextStyle(fontSize: 15, color: Colors.black),
                ),
              ),
            ),
            const Divider(height: 25, thickness: 1, color: Color(0xFFE0E0E0)),

            GestureDetector(
              onTap: () async {
                final DateTime? tempStartTime = _startTime;
                _startTime = null;

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailDebate(
                      topicId: detail.topic_id,
                      imageUrl: widget.imageUrl,
                    ),
                  ),
                );
                print('AI 토론 버튼 클릭됨');

                _startTime = DateTime.now();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                decoration: BoxDecoration(
                  color: Utils.pointColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Utils.pointColor.withOpacity(0.4),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'AI 토론 확인하기',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}