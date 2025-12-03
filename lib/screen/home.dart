import 'package:flutter/material.dart';
import 'package:webapp/controller/data.dart';
import 'package:webapp/screen/DetailTopic.dart';
import 'package:webapp/model/topic.dart';
import 'package:webapp/utils/utils.dart';

void _navigateToDetail(TopicModel topic, BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailTopic(
        topicId: topic.topic_id,
        imageUrl: topic.image_url,
      ),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  final bool isLoading;
  final bool hasError;

  const HomeScreen({super.key, this.isLoading = false, this.hasError = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TopicModel> _filteredTopics = [];

  bool _isFiltered = false;
  bool _isSearching = false;
  final List<String> _filters = ['종합', '정치', '경제', '사회', '생활/문화', '세계', 'IT/과학'];
  int _selectedFilterIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredTopics = [];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runFilter(int index) {
    _selectedFilterIndex = index;
    final selectedCategory = _filters[index];
    List<TopicModel> results = [];

    if (selectedCategory == '종합') {
      results = [];
    } else {
      results = DataController.topics.where((topic) {
        return topic.category == selectedCategory;
      }).toList();
    }

    setState(() {
      _filteredTopics = results;
      _isFiltered = (selectedCategory != '종합');
      _isSearching = false;
      _searchController.clear();
      FocusScope.of(context).unfocus();
    });
  }

  void _runSearch(String query) {
    List<TopicModel> results = [];

    if (query.isEmpty) {
      _runFilter(_selectedFilterIndex);
      _isSearching = false;
      return;
    } else {
      results = DataController.topics.where((topic) {
        final headlineLower = topic.ai_neutral_headline.toLowerCase();
        final queryLower = query.toLowerCase();
        return headlineLower.contains(queryLower);
      }).toList();

      _selectedFilterIndex = 0;
      _isSearching = true;
    }

    setState(() {
      _filteredTopics = results;
      _isFiltered = true;
    });
  }

  Widget _buildTopicImage(String imageUrl, {bool isLarge = false}) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(child: CircularProgressIndicator(color: Utils.pointColor));
      },
      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey[300]),
    );
  }

  Widget _buildTopicCard({
    required TopicModel topic,
    required BuildContext context,
    bool isVertical = false,
    bool isLarge = false,
  }) {
    return GestureDetector(
      onTap: () => _navigateToDetail(topic, context),
      child: Builder(
        builder: (context) {
          final imageWidget = ClipRRect(
            borderRadius: isVertical ? const BorderRadius.only(
              topLeft: Radius.circular(8.0),
              topRight: Radius.circular(8.0),
            ) : BorderRadius.circular(8.0),
            child: Container(
              height: isVertical ? 150 : null,
              width: isVertical ? double.infinity : 120,
              color: Colors.grey[300],
              child: _buildTopicImage(topic.image_url, isLarge: isLarge),
            ),
          );

          final textWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                topic.ai_neutral_headline,
                maxLines: isLarge ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isLarge ? 18 : 15,
                  fontWeight: FontWeight.bold,
                  color: isVertical ? Utils.primary : Utils.background,
                ),
              ),
            ],
          );

          if (isVertical) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white24,
                    blurRadius: 8.0,
                    spreadRadius: 1.0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  imageWidget,
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: textWidget,
                  ),
                ],
              ),
            );
          } else if (isLarge) {
            return Stack(
              fit: StackFit.expand,
              children: [
                imageWidget,
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.9)],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [textWidget],
                  ),
                ),
              ],
            );
          } else {
            return AspectRatio(
              aspectRatio: 0.9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageWidget,
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.9)],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [textWidget],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {

    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/logo.png', height: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: 40,
              child: IgnorePointer(
                ignoring: !_isSearching,
                child: AnimatedOpacity(
                  opacity: _isSearching ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 100),
                  child: TextField(
                    controller: _searchController,
                    autofocus: _isSearching,
                    enabled: _isSearching,
                    style: TextStyle(color: Utils.primary),
                    cursorColor: Utils.primary,
                    decoration: InputDecoration(
                      hintText: '기사 검색',
                      hintStyle: TextStyle(color: Utils.secondary),
                      border: InputBorder.none,
                      filled: true,
                      fillColor: Utils.surface,
                      contentPadding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                      suffixIcon: null,
                    ),
                    onSubmitted: (value) {
                      _runSearch(value);
                      FocusScope.of(context).unfocus();
                    },
                    onTapOutside: (event) {
                      if (_isSearching) FocusScope.of(context).unfocus();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () {
            setState(() {
              if (_isSearching) {
                if (_searchController.text.isNotEmpty) {
                  _runSearch(_searchController.text);
                  FocusScope.of(context).unfocus();
                } else {
                  _isSearching = false;
                  FocusScope.of(context).unfocus();
                  _runFilter(_selectedFilterIndex);
                  _searchController.clear();
                }
              } else {
                _isSearching = true;
              }
            });
          },
          icon: Icon(Icons.search, color: Utils.primary, size: 28.0),
        ),
        const SizedBox(width: 16),
      ],
      elevation: 0,
      shadowColor: Colors.transparent,
      bottom: _buildFilterList(),
    );
  }

  PreferredSizeWidget _buildFilterList() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(48.0),
      child: Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Utils.lineColor, width: 1.0))),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          child: Row(
            children: List.generate(_filters.length, (index) {
              final isSelected = _selectedFilterIndex == index;
              final isLastItem = index == _filters.length - 1;
              return GestureDetector(
                onTap: () => _runFilter(index),
                child: Padding(
                  padding: EdgeInsets.only(left: index == 0 ? 20.0 : 0.0, right: isLastItem ? 20.0 : 22.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13.0),
                    decoration: isSelected ? BoxDecoration(border: Border(bottom: BorderSide(color: Utils.pointColor, width: 2.0))) : null,
                    child: Text(
                      _filters[index],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Utils.primary : Utils.secondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (widget.isLoading) return Center(child: CircularProgressIndicator(color: Utils.pointColor));
    if (DataController.topics.isEmpty) return const Center(child: Text('표시할 데이터가 없습니다.'));

    final bool isSearchModeButNotExecuted = _isSearching && !_isFiltered;

    if ((_isFiltered || _isSearching) && !isSearchModeButNotExecuted) {

      final List<TopicModel> displayTopics = _filteredTopics;

      if (displayTopics.isEmpty) {
        return const Center(child: Text('검색 결과 또는 해당 카테고리 기사가 없습니다.'));
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                _isSearching ? '검색 결과' : '${_filters[_selectedFilterIndex]} 기사 목록',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Utils.primary),
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayTopics.length,
              separatorBuilder: (context, index) => const SizedBox(height: 15),
              itemBuilder: (context, index) {
                final topic = displayTopics[index];
                return _buildTopicCard(topic: topic, isVertical: true, context: context,);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
    }

    final List<TopicModel> allTopics = DataController.topics;

    if (allTopics.length < 1) {
      return const Center(child: Text('표시할 데이터가 없습니다.'));
    }

    final topic1 = allTopics[0];

    final top4Topics = allTopics.sublist(1, allTopics.length.clamp(1, 5));

    final otherTopics = allTopics.length > 5
        ? allTopics.sublist(5)
        : [];

    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // 화제 1위
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text('화제 1위', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Utils.primary)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 20.0),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(12.0), bottomLeft: Radius.circular(12.0)),
                child: _buildTopicCard(topic: topic1, isLarge: true, context: context,),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 인기 TOP 4
          if (top4Topics.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text('인기 TOP 4', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Utils.primary)),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: top4Topics.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 15.0, mainAxisSpacing: 15.0, childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) => _buildTopicCard(topic: top4Topics[index], context: context,),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // 그 외 기사
          if (otherTopics.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text('그 외 기사', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Utils.primary)),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: otherTopics.length,
                separatorBuilder: (context, index) => const SizedBox(height: 25),
                itemBuilder: (context, index) {
                  final topic = otherTopics[index];
                  return _buildTopicCard(topic: topic, isVertical: true, context: context,);
                },
              ),
            ),
            const SizedBox(height: 20),
          ]
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Utils.surface,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }
}