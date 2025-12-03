import 'package:flutter/material.dart';

class Utils {
  static final primary = Color(0xff333333); // 메인 텍스트 (검정)
  static final secondary = Color(0xff757575); // 서브 텍스트 (연한 회색)

  static const background = Color(0xffffffff); // 배경 (흰색)
  static final surface = Color(0xfff5f5f5); // 박스/카드 배경 (연한 회색)

  static final lineColor = Color(0xffd9d9d9); // 구분선
  static const pointColor = Color(0xffA374DB); // 강조 컬러 (보라)

  static final themeData = ThemeData(
    scaffoldBackgroundColor: background,
    canvasColor: background,
    appBarTheme: AppBarThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: TextTheme(
      bodyMedium: TextStyle(
        color: primary,
        letterSpacing: -.25,
      ),
    ),
  );
}