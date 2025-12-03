import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart';
import 'package:webapp/controller/data.dart';
import 'package:webapp/model/shorts.dart';

class ShortController {
  static Future<List<ShortModel>> getShorts({
    required int offset,
    required int limit,
  }) async {
    try {
      final url = Uri.parse(
        '${DataController.baseUrl}/shorts?offset=$offset&limit=$limit',
      );

      log('쇼츠 목록 API 요청 시작: $url');

      final response = await get(url, headers: DataController.headers);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(utf8.decode(response.bodyBytes));

        final List<ShortModel> shorts = jsonList
            .map<ShortModel>((e) => ShortModel.fromJson(e))
            .toList();

        return shorts;
      } else {
        log('쇼츠 목록 요청 실패: 상태 코드 ${response.statusCode}');
        return [];
      }
    } catch (e) {
      log('쇼츠 목록 요청 에러: $e');
      return [];
    }
  }

  static Future<ShortModel?> getShortsByTopicId({
    required int topicId,
  }) async {
    try {
      final url = Uri.parse(
        '${DataController.baseUrl}/shorts/$topicId',
      );

      log('단일 쇼츠 API 요청 시작: $url');

      final response = await get(url, headers: DataController.headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonMap = jsonDecode(utf8.decode(response.bodyBytes));
        return ShortModel.fromJson(jsonMap);
      } else {
        log('단일 쇼츠 요청 실패: 상태 코드 ${response.statusCode}');
        return null;
      }
    } catch (e) {
      log('단일 쇼츠 요청 에러: $e');
      return null;
    }
  }
}