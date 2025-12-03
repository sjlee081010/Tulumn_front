import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocalCounter {
  static Future<int> getCount(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? 0;
  }

  static Future<void> incrementCount(String key) async {
    final prefs = await SharedPreferences.getInstance();
    int currentCount = prefs.getInt(key) ?? 0;
    await prefs.setInt(key, currentCount + 1);

    print('$key" 카운트 1 증가. 현재: ${currentCount + 1}');
  }
  static Future<Map<String, int>> getCategoryMap(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(key) ?? '{}';

    try {
      final decodedMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return decodedMap.map((k, v) => MapEntry(k, v as int));
    } catch (e) {
      print('디코드 오류 $key: $e');
      return {};
    }
  }

  static Future<void> incrementCategoryCount(String mapKey, String categoryName) async {
    final prefs = await SharedPreferences.getInstance();

    final currentMap = await getCategoryMap(mapKey);

    int currentCount = currentMap[categoryName] ?? 0;
    currentMap[categoryName] = currentCount + 1;

    await prefs.setString(mapKey, jsonEncode(currentMap));

    print('$mapKey" 내 "$categoryName" 카운트 1 증가. 현재: ${currentCount + 1}');
  }

  static void printAllCounts() async {
    final prefs = await SharedPreferences.getInstance();
    final simpleKeys = ['total_read_count', 'topic_count', 'shorts_count'];
    final mapKeys = ['category_total_map', 'category_topic_map', 'category_shorts_map'];
  }
}