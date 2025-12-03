import 'dart:convert';
import 'dart:developer';
import 'package:webapp/controller/data.dart';
import 'package:webapp/model/topic.dart';
import 'package:http/http.dart';

class TopicController {
  static Future getTopics() async {
    try {
      final response = await get(
        Uri.parse('${DataController.baseUrl}/topics'),
      );

      if (response.statusCode == 200) {
        DataController.topics = jsonDecode(utf8.decode(response.bodyBytes))
            .map<TopicModel>((e) => TopicModel.fromJson(e))
            .toList();

        log('topic 요청 성공: ${DataController.topics.length}개');
      } else {
        log('topic 요청 실패 ${response.statusCode}');
      }
    } catch (e) {
      log('topic 요청 에러: $e');
    }
  }

  static Future<TopicDetailModel?> getDetailTopic({required int topicId}) async {
    try {
      final response = await get(
        Uri.parse('${DataController.baseUrl}/topics/$topicId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

        final TopicDetailModel detail = TopicDetailModel.fromJson(jsonResponse);
        log('topic 상세 요청 성공: ID $topicId');

        return detail;
      } else {
        log('topic 상세 요청 실패 ${response.statusCode} (ID: $topicId)');
        return null;
      }
    } catch (e) {
      log('topic 상세 요청 에러 (ID: $topicId): $e');
      return null;
    }
  }
}