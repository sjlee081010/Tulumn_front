import 'package:flutter/material.dart'; //flutter 기본 구성을 위한 UI (Flutter Matarial Design 프레임워크)
import 'screen/home.dart'; //HomeScreen 가져오기
import 'screen/shorts.dart'; //ShortsScreen 가져오기
import 'screen/my.dart'; //MyScreen 가져오기
import 'utils/utils.dart'; //테마 색상, 스타일 가져오기
import 'controller/topic.dart'; //topic ApI 요청

void main() { //Dart 프로그램 진입점
  WidgetsFlutterBinding.ensureInitialized(); //flutter 프레임워크/네이티브 플래폼 간의 바인딩을 초기화(비동기 작업 등을 위해)

  runApp( //루트 위젯으로 실행하게 Flutter 엔진에 명령
    MaterialApp( //Material Design 스타일 앱을 만드는 기본 위젯
      debugShowCheckedModeBanner: false, //우측 상단 Debug 배너 제거
      theme: Utils.themeData, // Utils에서 정의한 전역 테마 적용
      home: const MainApp(), //앱 시작 시 먼저 보여줄 위젯 지정
    ),
  );
}

class MainApp extends StatefulWidget { //화면 네비게이션 상태(_selectedIndex)와 데이터 로딩 상태(_isLoading) 등을 관리하기 위한 상태 관리 위젯
  const MainApp({super.key}); //MainApp 생성자

  @override
  State<MainApp> createState() => _MainAppState(); //MainApp이라는 StatefulWidget이 자신의 상태를 관리할 객체를 생성하도록 지시
}

class _MainAppState extends State<MainApp> { //상태 정의 클래스. State<MainApp>를 상속받아 생명주기 메서드 사용 가능
  int _selectedIndex = 0;

  bool _isLoading = true;
  bool _hasError = false;

  late final List<Widget> _screens = [ // late은 변수가 나중에 초기화될 것을 보장
    const ShortsScrren(),
    const MyScreen()
  ];

  @override
  void initState() {
    super.initState();
    _loadTopics(); // Topic가져오는 함수
  }

  Future<void> _loadTopics() async {
    setState(() { // Ui 업데이트 요청
      _isLoading = true; // 로딩 표시
      _hasError = false; // 에러 상태 초기화
    });

    try { //데이터 요청 시도
      await TopicController.getTopics();

      setState(() { // 로딩 성공 상태 업데이트
        _isLoading = false;  //로딩 숨김
      });
    } catch (e) { //에러 처리 e가 에러
      setState(() { //화면 업데이트
        _isLoading = false; //로딩 끝
        _hasError = true; // 에러 알리기
      });
      print('Main에서 토픽 로딩 중 에러 발생: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _body(),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _body() {
    if (_selectedIndex == 0) {
      return HomeScreen(
        isLoading: _isLoading,
        hasError: _hasError,
      );
    }
    return _screens[_selectedIndex - 1];
  }

  Widget _bottomNav() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Utils.lineColor,
            width: 1.0,
          ),
        ),
      ),
      child: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: '홈'
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.short_text_outlined),
              label: '쇼츠'
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_outlined),
              label: 'My'
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,

        selectedItemColor: Utils.pointColor,
        unselectedItemColor: Utils.secondary,

        elevation: 0,
        backgroundColor: Utils.background,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}