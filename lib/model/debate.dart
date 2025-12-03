// 1. 토론자 정보 모델
class DebaterModel {
  final String name;
  final String stance; // 긍정적 관점, 균형잡힌 관점, 비판적 관점
  final String avatar_color;

  DebaterModel({
    required this.name,
    required this.stance,
    required this.avatar_color,
  });

  factory DebaterModel.fromJson(Map<String, dynamic> json) {
    return DebaterModel(
      name: json['name'] as String? ?? '이름 없음',
      stance: json['stance'] as String? ?? '관점 없음',
      avatar_color: json['avatar_color'] as String? ?? '#CCCCCC',
    );
  }
}

// 2. 발언 정보 모델
class StatementModel {
  final String speaker; // positive, neutral, negative
  final String content;

  StatementModel({
    required this.speaker,
    required this.content,
  });

  factory StatementModel.fromJson(Map<String, dynamic> json) {
    return StatementModel(
      speaker: json['speaker'] as String? ?? '',
      content: json['content'] as String? ?? '발언 내용 없음',
    );
  }
}

// 3. 주제 정보
class RoundModel {
  final int round_number;
  final String theme;
  final List<StatementModel> statements;

  RoundModel({
    required this.round_number,
    required this.theme,
    required this.statements,
  });

  factory RoundModel.fromJson(Map<String, dynamic> json) {
    final statementsList = json['statements'] as List<dynamic>?;

    return RoundModel(
      round_number: json['round_number'] as int? ?? 0,
      theme: json['theme'] as String? ?? '주제 없음',
      statements: statementsList != null
          ? statementsList.map((i) => StatementModel.fromJson(i)).toList()
          : [],
    );
  }
}

// 4. 결론 정보 모델
class ConclusionModel {
  final String summary;
  final List<String> key_points;
  final String recommendation;

  ConclusionModel({
    required this.summary,
    required this.key_points,
    required this.recommendation,
  });

  factory ConclusionModel.fromJson(Map<String, dynamic> json) {
    // List<dynamic>를 List<String>으로 변환
    final keyPointsList = json['key_points'] as List<dynamic>?;

    return ConclusionModel(
      summary: json['summary'] as String? ?? '요약 정보 없음',
      recommendation: json['recommendation'] as String? ?? '추천 정보 없음',
      key_points: keyPointsList != null
          ? keyPointsList.map((i) => i.toString()).toList()
          : [],
    );
  }
}


// 5. 메인 토론 상세 모델
class DebateModel {
  final int topic_id;
  final String topic_headline;
  final Map<String, DebaterModel> debaters;
  final List<RoundModel> rounds;
  final ConclusionModel conclusion;

  DebateModel({
    required this.topic_id,
    required this.topic_headline,
    required this.debaters,
    required this.rounds,
    required this.conclusion,
  });

  factory DebateModel.fromJson(Map<String, dynamic> json) {

    // 토론자 정보 파싱 (Map<String, DebaterModel>)
    final debatersMap = json['debaters'] as Map<String, dynamic>?;
    final parsedDebaters = debatersMap != null
        ? debatersMap.map((key, value) => MapEntry(key, DebaterModel.fromJson(value)))
        : <String, DebaterModel>{};

    // 라운드 정보 파싱 (List<RoundModel>)
    final roundsList = json['rounds'] as List<dynamic>?;
    final parsedRounds = roundsList != null
        ? roundsList.map((i) => RoundModel.fromJson(i)).toList()
        : <RoundModel>[];

    // 결론 정보 파싱
    final conclusionJson = json['conclusion'] as Map<String, dynamic>?;
    final parsedConclusion = conclusionJson != null
        ? ConclusionModel.fromJson(conclusionJson)
        : ConclusionModel(summary: '결론 없음', key_points: [], recommendation: '없음');


    return DebateModel(
      topic_id: json['topic_id'] as int? ?? 0,
      topic_headline: json['topic_headline'] as String? ?? '주제 없음',
      debaters: parsedDebaters,
      rounds: parsedRounds,
      conclusion: parsedConclusion,
    );
  }
}