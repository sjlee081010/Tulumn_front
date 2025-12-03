import 'package:flutter/material.dart';
import 'package:webapp/controller/debate.dart';
import 'package:webapp/model/debate.dart';
import 'package:webapp/utils/utils.dart';

class DetailDebate extends StatefulWidget {
  final int topicId;
  final String? imageUrl;

  const DetailDebate({
    super.key,
    required this.topicId,
    this.imageUrl,
  });

  @override
  State<DetailDebate> createState() => _DetailDebateState();
}

class _DetailDebateState extends State<DetailDebate> {
  late Future<DebateModel?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = DebateController.getDetailDebate(topicId: widget.topicId);
  }

  Color _colorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return Color(int.parse(hexColor, radix: 16));
  }

  // 토론자 카드 위젯
  Widget _buildDebaterCard(DebaterModel debater) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _colorFromHex(debater.avatar_color).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            debater.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _colorFromHex(debater.avatar_color),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '(${debater.stance})',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundContent(RoundModel round, Map<String, DebaterModel> debaters) {


    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          '주제 ${round.round_number}. ${round.theme}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const Divider(height: 20, thickness: 1, color: Color(0xFFE0E0E0)),
        ...round.statements.map((statement) {
          final debater = debaters[statement.speaker];
          if (debater == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(bottom: 15.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 아바타 색상 표시(점점 표시)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 6, right: 10),
                  decoration: BoxDecoration(
                    color: _colorFromHex(debater.avatar_color),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${debater.name} (${debater.stance.split(' ')[0]})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statement.content,
                        style: const TextStyle(fontSize: 15, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  // 4. 결론 내용 위젯
  Widget _buildConclusionContent(ConclusionModel conclusion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Text(
          'AI 토론 결론',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Utils.pointColor),
        ),
        const Divider(height: 20, thickness: 1, color: Color(0xFFE0E0E0)),

        // 요약
        Text(conclusion.summary, style: const TextStyle(fontSize: 16, height: 1.6)),
        const SizedBox(height: 20),

        // 핵심 포인트
        const Text('핵심 요점:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        ...conclusion.key_points.map((point) => Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 5),
          child: Text('• $point', style: const TextStyle(fontSize: 15, height: 1.5)),
        )).toList(),
        const SizedBox(height: 20),

        // 추천 및 권고
        const Text('추천/권고:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(conclusion.recommendation, style: const TextStyle(fontSize: 15, height: 1.5)),
        const SizedBox(height: 50),
      ],
    );
  }

  // 전체 상세 내용
  Widget _buildDetailContent(DebateModel debate) {
    final imageUrl = widget.imageUrl;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // 토론 주제 헤드라인
            Text(
              debate.topic_headline,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 25),

            // 토론자 목록
            if (imageUrl != null && imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Utils.pointColor,
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Text('이미지 로드 실패', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 100,
                color: Colors.grey[100],
                child: Center(
                  child: Text(
                    '이미지 없음',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ),
            const SizedBox(height: 30),

            ...debate.rounds.map((round) => _buildRoundContent(round, debate.debaters)).toList(),

            // 결론
            _buildConclusionContent(debate.conclusion),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),

        title: const Text(
          'AI 토론 상세',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,

      ),
      body: FutureBuilder<DebateModel?>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Utils.pointColor));
          } else if (snapshot.hasError) {
            return Center(child: Text('AI 토론 로드 실패: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data != null) {
            final debateDetail = snapshot.data!;
            return _buildDetailContent(debateDetail);
          }
          return const Center(child: Text('AI 토론 정보를 찾을 수 없습니다.'));
        },
      ),
    );
  }
}