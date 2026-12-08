import 'package:flutter_test/flutter_test.dart';
import 'package:stock_dashboard/models/stock.dart';
import 'package:stock_dashboard/services/market_hours.dart';
import 'package:stock_dashboard/services/yahoo_finance_api.dart';

Stock _stock(String symbol, double price, double pct) => Stock(
  symbol: symbol,
  name: symbol,
  price: price,
  change: pct,
  changePercent: pct,
  chartData: const [],
);

void main() {
  group('MarketHours', () {
    test('서머타임 기간 (7월): 뉴욕 09:30 = UTC 13:30 개장', () {
      // 2026-07-08 수요일
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 7, 8, 13, 29)), isFalse);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 7, 8, 13, 30)), isTrue);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 7, 8, 19, 59)), isTrue);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 7, 8, 20, 0)), isFalse);
    });

    test('표준시 기간 (12월): 뉴욕 09:30 = UTC 14:30 개장', () {
      // 2026-12-08 화요일
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 12, 8, 14, 0)), isFalse);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 12, 8, 14, 30)), isTrue);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 12, 8, 20, 59)), isTrue);
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 12, 8, 21, 0)), isFalse);
    });

    test('주말은 닫힘', () {
      // 2026-12-12 토요일
      expect(MarketHours.isUSMarketOpen(DateTime.utc(2026, 12, 12, 16)), isFalse);
    });

    test('서머타임 경계 (2026년: 3월 8일 시작, 11월 1일 종료)', () {
      expect(MarketHours.isEasternDst(DateTime.utc(2026, 3, 8, 6, 59)), isFalse);
      expect(MarketHours.isEasternDst(DateTime.utc(2026, 3, 8, 7)), isTrue);
      expect(MarketHours.isEasternDst(DateTime.utc(2026, 11, 1, 5, 59)), isTrue);
      expect(MarketHours.isEasternDst(DateTime.utc(2026, 11, 1, 6)), isFalse);
    });
  });

  group('YahooFinanceApi 응답 해석', () {
    test('시세: 등락과 차트 데이터 (null 값은 건너뜀)', () {
      final body = {
        'chart': {
          'result': [
            {
              'meta': {'regularMarketPrice': 110, 'regularMarketPreviousClose': 100},
              'indicators': {
                'quote': [
                  {'close': [100.0, null, 105, 110.0]},
                ],
              },
            },
          ],
        },
      };
      final s = YahooFinanceApi.parseQuote(body, 'AAPL', 'Apple');
      expect(s.price, 110);
      expect(s.change, 10);
      expect(s.changePercent, closeTo(10, 1e-9));
      expect(s.chartData, [100.0, 105.0, 110.0]);
      expect(s.changePercentText, '+10.00%');
      expect(s.trendUp, isTrue);
    });

    test('시세: 전일 종가가 없으면 chartPreviousClose 사용', () {
      final body = {
        'chart': {
          'result': [
            {
              'meta': {'regularMarketPrice': 90.0, 'chartPreviousClose': 100.0},
            },
          ],
        },
      };
      final s = YahooFinanceApi.parseQuote(body, 'X', 'X');
      expect(s.changePercent, closeTo(-10, 1e-9));
      expect(s.chartData, isEmpty);
    });

    test('시세: 결과가 없으면 ApiException', () {
      expect(
        () => YahooFinanceApi.parseQuote({'chart': {'result': []}}, 'X', 'X'),
        throwsA(isA<ApiException>()),
      );
    });

    test('검색: 주식·ETF만 남김', () {
      final body = {
        'quotes': [
          {'symbol': 'AAPL', 'longname': 'Apple Inc.', 'quoteType': 'EQUITY'},
          {'symbol': 'VOO', 'shortname': 'Vanguard S&P 500', 'quoteType': 'ETF'},
          {'symbol': 'BTC-USD', 'shortname': 'Bitcoin', 'quoteType': 'CRYPTOCURRENCY'},
        ],
      };
      final r = YahooFinanceApi.parseSearch(body);
      expect(r.map((e) => e.symbol), ['AAPL', 'VOO']);
      expect(r[1].name, 'Vanguard S&P 500');
    });
  });

  group('정렬', () {
    final stocks = [_stock('B', 50, 1), _stock('A', 200, -2), _stock('C', 10, 5)];

    test('등락률·가격·심볼 순', () {
      expect(sortStocks(stocks, SortMode.change, []).map((s) => s.symbol), ['C', 'B', 'A']);
      expect(sortStocks(stocks, SortMode.price, []).map((s) => s.symbol), ['A', 'B', 'C']);
      expect(sortStocks(stocks, SortMode.symbol, []).map((s) => s.symbol), ['A', 'B', 'C']);
    });

    test('등록 순: 목록에 없는 종목은 맨 뒤', () {
      final r = sortStocks(stocks, SortMode.manual, ['C', 'A']);
      expect(r.map((s) => s.symbol), ['C', 'A', 'B']);
    });

    test('원본 목록은 바꾸지 않음', () {
      sortStocks(stocks, SortMode.symbol, []);
      expect(stocks.first.symbol, 'B');
    });

    test('저장값 복원: 모르는 값은 등락률 순', () {
      expect(SortMode.fromKey('price'), SortMode.price);
      expect(SortMode.fromKey('weird'), SortMode.change);
      expect(SortMode.fromKey(null), SortMode.change);
    });
  });
}
