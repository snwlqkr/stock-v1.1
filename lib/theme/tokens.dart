import 'package:flutter/material.dart';

/// 앱 전체에서 쓰는 색·글꼴·상자 스타일 (Obsidian Terminal 감성).
abstract final class Tokens {
  // 배경과 면
  static const bg = Color(0xFF090909);
  static const surface = Color(0xFF111111);
  static const raised = Color(0xFF181818);
  static const groove = Color(0xFF141414);

  // 선
  static const line = Color(0xFF1E1E1E);
  static const lineDim = Color(0xFF161616);

  // 글자
  static const ink = Color(0xFFF0EFE9);
  static const sub = Color(0xFF4C4C4C);
  static const dim = Color(0xFF2E2E2E);

  // 등락 신호
  static const up = Color(0xFF00D97E);
  static const down = Color(0xFFFF3356);
  static const flat = Color(0xFF4C4C4C);

  /// 숫자 폭이 일정한 고정폭 글꼴 (가격·등락률 정렬용)
  static const mono = TextStyle(
    fontFamily: 'Courier',
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 섹션 제목처럼 쓰는 작은 대문자 라벨
  static const label = TextStyle(
    fontSize: 11,
    color: sub,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
  );

  /// 목록 머리글 (종목 / 차트 / 가격)
  static const columnHeader = TextStyle(
    fontSize: 10,
    color: sub,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
  );

  static BoxDecoration get grooveBox => BoxDecoration(
    color: groove,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: lineDim),
  );

  /// 등락 값에 맞는 신호 색
  static Color signal(double change) =>
      change == 0 ? flat : (change > 0 ? up : down);
}
