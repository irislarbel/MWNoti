import 'package:flutter/material.dart';

/// 앱 전체에서 사용하는 폰트 및 텍스트 스타일 정의
class AppStyles {
  // pubspec.yaml에 등록한 폰트 패밀리 이름
  static const String mainFont = 'MainFont';
  static const String subFont = 'SubFont';

  /// 기본 텍스트 스타일 (Fallback 적용됨)
  /// 사용법: Text('안녕하세요', style: AppStyles.basic)
  static const TextStyle basic = TextStyle(
    fontFamily: mainFont,
    fontFamilyFallback: [subFont], // 1순위에 글자 없으면 2순위 사용
    color: Colors.black,
  );

  /// 기존 스타일에 폰트 우선순위만 입히고 싶을 때 사용
  /// 사용법: Text('안녕', style: AppStyles.applyTo(existingStyle))
  static TextStyle applyTo(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFamily: mainFont,
      fontFamilyFallback: [subFont],
    );
  }
}
