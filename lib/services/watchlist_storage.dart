import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/stock.dart';

/// 관심 종목 목록과 정렬 방식을 기기에 저장하고 불러온다.
class WatchlistStorage {
  static const _watchlistKey = 'watchlist';
  static const _sortKey = 'sortMode';

  /// 처음 실행했을 때 보여 줄 기본 관심 종목
  static const defaultWatchlist = {
    'QQQM': 'Invesco NASDAQ 100',
    'TQQQ': 'ProShares UltraPro QQQ',
    'VOO': 'Vanguard S&P 500',
    'NVDA': 'NVIDIA Corporation',
    'AAPL': 'Apple Inc.',
    'TSLA': 'Tesla, Inc.',
  };

  Future<({Map<String, String> watchlist, SortMode sort})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_watchlistKey);

    var watchlist = Map<String, String>.of(defaultWatchlist);
    if (saved != null) {
      try {
        watchlist = Map<String, String>.from(jsonDecode(saved) as Map);
      } catch (_) {
        // 저장값이 깨졌거나 형식이 다르면 기본 목록으로 시작한다.
      }
    }
    return (
      watchlist: watchlist,
      sort: SortMode.fromKey(prefs.getString(_sortKey)),
    );
  }

  Future<void> save(Map<String, String> watchlist, SortMode sort) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_watchlistKey, jsonEncode(watchlist));
    await prefs.setString(_sortKey, sort.key);
  }
}
