import 'package:webapp/model/shorts.dart';
import 'package:webapp/model/topic.dart';

class DataController {
  static final baseUrl = 'http://3.34.184.29:8000';
  static final headers = {'Content-Type': 'application/json'};

  static List<TopicModel> topics = [];
  static List<ShortModel> shorts = [];
}