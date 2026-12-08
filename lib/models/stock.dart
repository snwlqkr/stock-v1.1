/// 관심 종목 한 개의 시세와 당일 가격 흐름.
class Stock {
  final String symbol;
  final String name;
  final double price;
  final double change;
  final double changePercent;

  /// 당일 5분 간격 종가 (미니 차트용)
  final List<double> chartData;

  const Stock({
    required this.symbol,
    required this.name,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.chartData,
  });

  bool get isUp => change > 0;

  /// 차트 시작가보다 지금이 높으면 true (차트 색 결정)
  bool get trendUp =>
      chartData.length > 1 ? chartData.last >= chartData.first : isUp;

  String get priceText => '\$${price.toStringAsFixed(2)}';

  String get changePercentText =>
      '${isUp ? '+' : ''}${changePercent.toStringAsFixed(2)}%';
}

/// 종목 검색 결과 한 줄.
class SearchResult {
  final String symbol;
  final String name;
  const SearchResult({required this.symbol, required this.name});
}

/// 목록 정렬 방식. [key]는 기기에 저장할 때 쓰는 값.
enum SortMode {
  change('change', '등락률 순'),
  price('price', '가격 순'),
  symbol('symbol', '심볼 순'),
  manual('manual', '등록 순');

  const SortMode(this.key, this.label);
  final String key;
  final String label;

  static SortMode fromKey(String? key) =>
      SortMode.values.firstWhere((m) => m.key == key, orElse: () => change);
}

/// [stocks]를 [mode]에 맞게 정렬한 새 목록을 돌려준다.
/// [manualOrder]는 사용자가 종목을 등록한 순서.
List<Stock> sortStocks(
  List<Stock> stocks,
  SortMode mode,
  List<String> manualOrder,
) {
  final sorted = [...stocks];
  switch (mode) {
    case SortMode.change:
      sorted.sort((a, b) => b.changePercent.compareTo(a.changePercent));
    case SortMode.price:
      sorted.sort((a, b) => b.price.compareTo(a.price));
    case SortMode.symbol:
      sorted.sort((a, b) => a.symbol.compareTo(b.symbol));
    case SortMode.manual:
      int rank(Stock s) {
        final i = manualOrder.indexOf(s.symbol);
        return i == -1 ? manualOrder.length : i;
      }
      sorted.sort((a, b) => rank(a).compareTo(rank(b)));
  }
  return sorted;
}
