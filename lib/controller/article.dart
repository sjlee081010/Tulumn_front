import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:webapp/controller/data.dart';
import 'package:webapp/model/article.dart';

class ArticleController {

  static Future<ArticleDetailModel?> getDetailArticle({required int articleId}) async {
    final url = Uri.parse('${DataController.baseUrl}/articles/$articleId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final utf8Body = utf8.decode(response.bodyBytes);
        final jsonResponse = json.decode(utf8Body);

        return ArticleDetailModel.fromJson(jsonResponse);
      } else if (response.statusCode == 404) {
        print('아티크 에러: ID $articleId not found (404)');
        return null;
      } else {
        print('아티글 로드 오류. 상태: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('아티글 네트워크 에러: $e');
      return null;
    }
  }

// 더미 데이터 필드를 제거합니다.
}