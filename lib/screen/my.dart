import 'package:flutter/material.dart';
import 'package:webapp/utils/utils.dart';
import 'package:webapp/utils/localCount.dart';

class MyScreen extends StatefulWidget {
  const MyScreen({super.key});

  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  late Future<Map<String, dynamic>> _countsFuture;

  final Map<int, String> _levelNames = {
    1: '새싹 탐험가', 2: '초보 분석가', 3: '지식 추적자', 4: '토픽 사냥꾼',
    5: '토픽 마스터', 6: '데이터 전문가', 7: '시대 해설가', 8: '정보의 제왕',
  };

  @override
  void initState() {
    super.initState();
    _countsFuture = _loadCounts();
  }

  Future<Map<String, dynamic>> _loadCounts() async {
    final topicCount = await LocalCounter.getCount('topic_count');
    final shortsCount = await LocalCounter.getCount('shorts_count');
    final totalCount = await LocalCounter.getCount('total_read_count');

    final topicCategoryMap = await LocalCounter.getCategoryMap('category_topic_map');

    LocalCounter.printAllCounts();

    return {
      'topic_count': topicCount,
      'shorts_count': shortsCount,
      'total_read_count': totalCount,
      'category_topic_map': topicCategoryMap,
    };
  }

  int _calculateLevel(int totalCount) {
    if (totalCount >= 180) return 8;
    if (totalCount >= 120) return 7;
    if (totalCount >= 80) return 6;
    if (totalCount >= 50) return 5;
    if (totalCount >= 30) return 4;
    if (totalCount >= 15) return 3;
    if (totalCount >= 5) return 2;
    return 1;
  }

  int _getNextLevelRequirement(int currentLevel) {
    switch (currentLevel) {
      case 1: return 5;
      case 2: return 15;
      case 3: return 30;
      case 4: return 50;
      case 5: return 80;
      case 6: return 120;
      case 7: return 180;
      default: return 999;
    }
  }

  Widget _buildLevelCard(int totalCount) {
    final currentLevel = _calculateLevel(totalCount);
    final nextLevelReq = _getNextLevelRequirement(currentLevel);
    final currentLevelReq = _getNextLevelRequirement(currentLevel - 1);

    final progressTotal = (nextLevelReq == 999) ? 1 : nextLevelReq - currentLevelReq;
    final progressCurrent = (nextLevelReq == 999) ? 1 : totalCount - currentLevelReq;
    final progressPercent = (nextLevelReq == 999) ? 1.0 : (progressCurrent / progressTotal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Utils.pointColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Utils.pointColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '나의 분석 레벨',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lv. $currentLevel. ${_levelNames[currentLevel]}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '총 $totalCount회',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: progressPercent,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 10),
          Text(
            nextLevelReq == 999
                ? '최고 레벨 달성! 더 이상 성장은 없습니다.'
                : '다음 레벨까지 ${nextLevelReq - totalCount}회 남음!',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRatioChart(int topicCount, int shortsCount) {
    final total = topicCount + shortsCount;
    if (total == 0) {
      return const Center(child: Text('활동 기록이 아직 없습니다.', style: TextStyle(color: Colors.grey)));
    }

    final topicRatio = (topicCount / total);
    final shortsRatio = (shortsCount / total);

    // 중앙 텍스트는 더 큰 비율을 표시
    final displayRatio = (topicRatio >= shortsRatio ? topicRatio : shortsRatio);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '토픽/쇼츠 활동 비율',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  children: [
                    // 1. Shorts 비율을 배경색으로 나타냄 (전체 원)
                    SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: 1.0, // 전체 원을 그림
                          strokeWidth: 10,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blueGrey.withOpacity(0.5)), // Shorts 색상
                          backgroundColor: Colors.transparent,
                        )
                    ),
                    // 2. Topic 비율만큼만 위에 덧칠
                    SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: topicRatio, // Topic 비율만큼만 채움
                          strokeWidth: 10,
                          valueColor: AlwaysStoppedAnimation<Color>(Utils.pointColor), // Topic 색상
                          backgroundColor: Colors.transparent,
                        )
                    ),

                    // 중앙 텍스트: 가장 높은 비율을 표시
                    Center(
                      child: Text(
                        '${(displayRatio * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRatioLegend('토픽 (Topic)', topicCount, topicRatio, Utils.pointColor),
                  const SizedBox(height: 10),
                  _buildRatioLegend('쇼츠 (Shorts)', shortsCount, shortsRatio, Colors.blueGrey.withOpacity(0.5)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 비율 범례 도우미 함수 (내부 함수)
  Widget _buildRatioLegend(String label, int count, double ratio, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ${count}회',
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(width: 5),
        Text(
          '(${(ratio * 100).toStringAsFixed(0)}%)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // 🏆 3. [유지] 막대 그래프 위젯 (_buildBarChart)
  // ==========================================================

  Widget _buildBarChart(Map<String, int> dataMap, String title, Color color) {
    final sortedList = dataMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxValue = sortedList.isNotEmpty ? sortedList.first.value : 0;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 15),

          if (dataMap.isEmpty)
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                '활동 기록이 없습니다.',
                style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
            )
          else
          // 🚩 [추가/수정]: 데이터가 있을 경우 (기존 로직)
            ...sortedList.map((entry) {
              final category = entry.key;
              final count = entry.value;
              final ratio = count / maxValue; // 최대값 대비 비율

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ... (카테고리 이름, 막대 그래프, 횟수 표시 로직 유지)
                    // 카테고리 이름
                    SizedBox(
                      width: 60,
                      child: Text(
                        category,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // 막대 그래프
                    Expanded( // Expanded 내에서 막대의 최대 크기는 이 Expanded가 차지하는 공간입니다.
                      child: Stack(
                        children: [
                          // 배경 막대 (유지)
                          Container(
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          // 채워진 막대 🚩 [수정]: width를 MediaQuery 기반 대신 Expanded 공간을 꽉 채우도록 변경
                          FractionallySizedBox(
                            // FractionallySizedBox를 사용하여 부모(Expanded) 공간 대비 비율을 설정
                            widthFactor: ratio, // ratio가 1.0일 때 부모 공간을 100% 채웁니다.
                            child: Container(
                              height: 20,
                              // width 속성 제거 (FractionallySizedBox가 대신 크기를 제어)
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // 횟수
                    Text(
                      '${count}회',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 활동 분석', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _countsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Utils.pointColor));
          } else if (snapshot.hasError) {
            return Center(child: Text('데이터 로드 실패: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data != null) {
            final counts = snapshot.data!;
            final totalCount = counts['total_read_count'] as int;
            final topicCount = counts['topic_count'] as int;
            final shortsCount = counts['shorts_count'] as int;

            final topicCategoryMap = counts['category_topic_map'] as Map<String, int>;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLevelCard(totalCount),
                  const SizedBox(height: 30),

                  _buildRatioChart(topicCount, shortsCount),
                  const SizedBox(height: 40),

                  _buildBarChart(
                    topicCategoryMap,
                    '카테고리별 토픽 활동',
                    Colors.blue,
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            );
          }
          return const Center(child: Text('앱 활동 기록이 없습니다.'));
        },
      ),
    );
  }
}