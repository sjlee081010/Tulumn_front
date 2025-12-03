import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:webapp/controller/data.dart';
import 'package:webapp/model/debate.dart';
class DebateController {

  static Future<DebateModel?> getDetailDebate({required int topicId}) async {
    final url = Uri.parse('${DataController.baseUrl}/debate/$topicId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final utf8Body = utf8.decode(response.bodyBytes);
        final jsonResponse = json.decode(utf8Body);

        return DebateModel.fromJson(jsonResponse);
      } else if (response.statusCode == 404) {
        print('토론 오류: Topic ID $topicId 토론 없음');
        return null;
      } else {
        print('토론 로드 상태: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('DebateController Network Error: $e');
      return null;
    }
  }
}