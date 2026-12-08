import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/stock.dart';

/// Yahoo Finance 공개 엔드포인트에서 시세와 검색 결과를 가져온다.
class YahooFinanceApi {
  YahooFinanceApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'query1.finance.yahoo.com';

  /// 브라우저처럼 보내지 않으면 요청이 막히는 경우가 있어 헤더를 붙인다.
  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
        'AppleWebKit/537.36 (KHTML, like Gecko) '
        'Chrome/120.0.0.0 Safari/537.36',
    'Accept': 'application/json',
    'Accept-Language': 'en-US,en;q=0.9',
    'Referer': 'https://finance.yahoo.com',
  };

  /// 종목 하나의 현재가와 당일 5분 간격 가격을 가져온다.
  Future<Stock> fetchQuote(String symbol, String name) async {
    final uri = Uri.https(_host, '/v8/finance/chart/$symbol', {
      'range': '1d',
      'interval': '5m',
    });
    final res = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw ApiException('$symbol 시세 요청 실패 (${res.statusCode})');
    }
    return parseQuote(jsonDecode(res.body), symbol, name);
  }

  /// 여러 종목을 동시에 요청한다. 실패한 종목은 결과에서 빠지고 [failed]로 센다.
  Future<({List<Stock> stocks, int failed})> fetchQuotes(
    Map<String, String> watchlist,
  ) async {
    final results = await Future.wait(
      watchlist.entries.map(
        (e) => fetchQuote(
          e.key,
          e.value,
        ).then<Stock?>((s) => s).catchError((Object _) => null),
      ),
    );
    final stocks = results.whereType<Stock>().toList();
    return (stocks: stocks, failed: results.length - stocks.length);
  }

  /// 티커나 회사명으로 주식·ETF를 검색한다.
  Future<List<SearchResult>> search(String query) async {
    final uri = Uri.https(_host, '/v1/finance/search', {
      'q': query,
      'quotesCount': '8',
      'newsCount': '0',
    });
    final res = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw ApiException('검색 실패 (${res.statusCode})');
    }
    return parseSearch(jsonDecode(res.body));
  }

  void close() => _client.close();

  // ── 응답 해석 (테스트할 수 있도록 static으로 분리) ──────────

  static Stock parseQuote(dynamic body, String symbol, String name) {
    final result = (body['chart']?['result'] as List?)?.firstOrNull;
    if (result == null) throw ApiException('$symbol 데이터 없음');

    final meta = result['meta'] as Map<String, dynamic>;
    final price = _toDouble(meta['regularMarketPrice']) ?? 0.0;
    final prev =
        _toDouble(meta['regularMarketPreviousClose']) ??
        _toDouble(meta['chartPreviousClose']) ??
        price;
    final change = price - prev;

    final quotes = result['indicators']?['quote'] as List?;
    final closes = (quotes?.firstOrNull?['close'] as List?) ?? const [];

    return Stock(
      symbol: symbol,
      name: name,
      price: price,
      change: change,
      changePercent: prev == 0 ? 0.0 : change / prev * 100,
      chartData: closes.whereType<num>().map((c) => c.toDouble()).toList(),
    );
  }

  static List<SearchResult> parseSearch(dynamic body) {
    final quotes = (body['quotes'] as List?) ?? const [];
    return quotes
        .where((q) => q['quoteType'] == 'EQUITY' || q['quoteType'] == 'ETF')
        .map(
          (q) => SearchResult(
            symbol: (q['symbol'] ?? '').toString(),
            name: (q['longname'] ?? q['shortname'] ?? '').toString(),
          ),
        )
        .where((r) => r.symbol.isNotEmpty)
        .toList();
  }

  static double? _toDouble(Object? v) => v is num ? v.toDouble() : null;
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
