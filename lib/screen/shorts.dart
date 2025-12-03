import 'package:flutter/material.dart';
import 'package:webapp/controller/shorts.dart';
import 'package:webapp/model/shorts.dart';
import 'package:webapp/utils/localCount.dart';
import 'package:webapp/utils/utils.dart';

class ShortsScrren extends StatefulWidget {
  const ShortsScrren({super.key});

  @override
  State<ShortsScrren> createState() => _ShortsScrrenState();
}

class _ShortsScrrenState extends State<ShortsScrren> with AutomaticKeepAliveClientMixin {
  DateTime? _startTime;
  static const int MINIMUM_READ_SECONDS = 6;
  int _currentPageIndex = 0;

  final PageController _pageController = PageController();
  final List<ShortModel> _shortsList = [];
  bool _isLoading = false;
  bool _hasMore = true;


  int _nextTopicId = 1;
  final int _threshold = 5;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchInitialShorts();
    _pageController.addListener(_onPageChange);
    _pageController.addListener(_updatePageIndex);
    _startTime = DateTime.now();
    LocalCounter.printAllCounts();
  }

  void _updatePageIndex() {
    if (_pageController.page == null) return;
    final newIndex = _pageController.page!.round();
    if (_currentPageIndex != newIndex) {
      // 페이지가 변경되면 이전 쇼츠 활동을 카운트하고, 새 타이머를 시작합니다.
      _checkAndCountActivity();
      _currentPageIndex = newIndex;
      _startTime = DateTime.now();
    }
  }

  // 💡 [수정] 카테고리 카운트 로직 추가
  void _checkAndCountActivity() async {
    if (_startTime == null) return;

    final duration = DateTime.now().difference(_startTime!);

    if (duration.inSeconds >= MINIMUM_READ_SECONDS) {

      // 🚩 [제거]: 카테고리 추출 로직 (삭제)

      print('⏳ ${duration.inSeconds}초 머무름 감지. 카운트 시작.'); // 카테고리 언급 제거

      // 1. 쇼츠 총 개수 증가
      await LocalCounter.incrementCount('shorts_count');

      // 2. 총 읽은 횟수 증가 (레벨용)
      await LocalCounter.incrementCount('total_read_count');

      // 🚩 [제거]: 카테고리별 전체 카운트 증가 (삭제)
      // 🚩 [제거]: 카테고리별 쇼츠 카운트 증가 (삭제)

      _startTime = null; // 중복 카운트 방지

    } else {
      print(' ${duration.inSeconds}초 머무름. 10초 조건 미충족. 카운트 건너뜀.');
    }
    LocalCounter.printAllCounts();
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChange);
    _pageController.dispose();
    _checkAndCountActivity();
    super.dispose();
  }

  void _onPageChange() {
    if (_pageController.page == null) return;
    final int currentPage = _pageController.page!.round();
    if (currentPage >= _shortsList.length - _threshold && _hasMore && !_isLoading) {
      _fetchShortsBatch(batchSize: _threshold);
    }
  }

  Future<void> _fetchInitialShorts() async {
    await _fetchShortsBatch(batchSize: _threshold);
  }

  Future<void> _fetchShortsBatch({required int batchSize}) async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    try {
      List<ShortModel> newShorts = [];
      bool foundNext = false;

      for (int i = 0; i < batchSize; i++) {
        final short = await ShortController.getShortsByTopicId(topicId: _nextTopicId);

        if (short != null) {
          newShorts.add(short);
          _nextTopicId++;
          foundNext = true;
        } else {
          _hasMore = false;
          print('topic_id ${_nextTopicId} 이후 데이터 없음. 로드 종료.');
          break;
        }
      }

      if (newShorts.isEmpty && !foundNext) {
        _hasMore = false;
      } else {
        setState(() {
          _shortsList.addAll(newShorts);
        });
      }

    } catch (e) {
      print('쇼츠 데이터 로드 에러: $e');
      _hasMore = false;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildShortItem(ShortModel short) {
    final formattedHashtags = short.hashtags
        .map((tag) => tag.startsWith('#') ? tag : '#$tag')
        .join(' ');

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 헤드라인
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 10.0),
                child: Text(
                  short.title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Utils.primary,
                  ),
                ),
              ),

              Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey[300],
                child: Image.network(
                  short.image_url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Text('Image Error')),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(child: CircularProgressIndicator(color: Utils.pointColor));
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 본문
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  short.script,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Utils.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),

        // 해시태그
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 10.0, bottom: 20.0),
            color: Colors.white.withOpacity(0.95),
            child: Text(
              formattedHashtags,
              style: TextStyle(
                color: Utils.pointColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _shortsList.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : _shortsList.isEmpty && !_hasMore
            ? const Center(child: Text("쇼츠가 없습니다."))
            : PageView.builder(
          scrollDirection: Axis.vertical,
          controller: _pageController,
          itemCount: _shortsList.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _shortsList.length) {
              return Center(
                child: CircularProgressIndicator(color: Theme.of(context).primaryColor),
              );
            }

            final short = _shortsList[index];
            return _buildShortItem(short);
          },
        ),
      ),
    );
  }
}