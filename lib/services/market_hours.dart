/// 미국 정규장(뉴욕 09:30~16:00, 월~금) 여부를 계산한다.
///
/// 서머타임(3월 둘째 일요일 ~ 11월 첫째 일요일)을 반영한다.
/// 공휴일은 반영하지 않는다.
abstract final class MarketHours {
  static const _openMinute = 9 * 60 + 30; // 09:30
  static const _closeMinute = 16 * 60; // 16:00

  /// [nowUtc]가 미국 정규장 시간이면 true. 생략하면 현재 시각을 쓴다.
  static bool isUSMarketOpen([DateTime? nowUtc]) {
    final et = toEastern((nowUtc ?? DateTime.now()).toUtc());
    if (et.weekday == DateTime.saturday || et.weekday == DateTime.sunday) {
      return false;
    }
    final minute = et.hour * 60 + et.minute;
    return minute >= _openMinute && minute < _closeMinute;
  }

  /// UTC 시각을 뉴욕 현지 시각(벽시계 기준)으로 바꾼다.
  static DateTime toEastern(DateTime utc) {
    final offset = isEasternDst(utc) ? 4 : 5;
    final local = utc.subtract(Duration(hours: offset));
    // 시간대 정보 없이 벽시계 값만 담아 돌려준다.
    return DateTime(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
    );
  }

  /// [utc] 시점에 미국 동부가 서머타임(EDT)이면 true.
  static bool isEasternDst(DateTime utc) {
    final year = utc.year;
    // 시작: 3월 둘째 일요일 02:00 EST = 07:00 UTC
    final start = DateTime.utc(year, 3, _nthSunday(year, 3, 2), 7);
    // 끝: 11월 첫째 일요일 02:00 EDT = 06:00 UTC
    final end = DateTime.utc(year, 11, _nthSunday(year, 11, 1), 6);
    return !utc.isBefore(start) && utc.isBefore(end);
  }

  static int _nthSunday(int year, int month, int n) {
    final first = DateTime.utc(year, month, 1);
    final firstSunday = 1 + (DateTime.sunday - first.weekday) % 7;
    return firstSunday + (n - 1) * 7;
  }
}
