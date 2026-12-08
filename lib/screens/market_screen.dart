import 'dart:async';

import 'package:flutter/material.dart';

import '../models/stock.dart';
import '../services/market_hours.dart';
import '../services/watchlist_storage.dart';
import '../services/yahoo_finance_api.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/search_sheet.dart';
import '../widgets/stock_row.dart';

/// 관심 종목 목록 화면. 장중에는 30분마다 자동으로 새로고침한다.
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, this.api, this.storage});

  /// 테스트에서 가짜 API·저장소를 넣을 수 있게 열어 둔다.
  final YahooFinanceApi? api;
  final WatchlistStorage? storage;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const _refreshInterval = 30 * 60; // 초

  late final YahooFinanceApi _api = widget.api ?? YahooFinanceApi();
  late final WatchlistStorage _storage = widget.storage ?? WatchlistStorage();

  Map<String, String> _watchlist = {};
  SortMode _sort = SortMode.change;
  List<Stock> _stocks = [];

  bool _loading = true;
  bool _refreshing = false;
  String _error = '';
  String _updatedAt = '--:--';

  /// 다음 자동 갱신까지 남은 초. 이 값만 바뀔 때는 화면 전체를 다시 그리지 않는다.
  final _countdown = ValueNotifier<int>(_refreshInterval);
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _init();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _countdown.dispose();
    if (widget.api == null) _api.close();
    super.dispose();
  }

  Future<void> _init() async {
    final saved = await _storage.load();
    _watchlist = saved.watchlist;
    _sort = saved.sort;
    await _refresh(initial: true);
  }

  void _tick() {
    if (_loading || _refreshing || !MarketHours.isUSMarketOpen()) return;
    if (_countdown.value > 0) {
      _countdown.value--;
    } else {
      _refresh();
    }
  }

  Future<void> _refresh({bool initial = false}) async {
    if (!mounted) return;
    setState(() {
      if (initial) {
        _loading = true;
      } else {
        _refreshing = true;
      }
      _error = '';
    });

    final result = await _api.fetchQuotes(_watchlist);
    if (!mounted) return;

    setState(() {
      _stocks = sortStocks(result.stocks, _sort, _watchlist.keys.toList());
      _loading = false;
      _refreshing = false;
      _updatedAt = _hhmm(DateTime.now());
      _countdown.value = _refreshInterval;
      if (_watchlist.isNotEmpty && result.stocks.isEmpty) {
        _error = '네트워크 오류';
      } else if (result.failed > 0) {
        _error = '${result.failed}개 로드 실패';
      }
    });
  }

  void _save() => _storage.save(_watchlist, _sort);

  void _setSort(SortMode mode) {
    setState(() {
      _sort = mode;
      _stocks = sortStocks(_stocks, _sort, _watchlist.keys.toList());
    });
    _save();
  }

  void _addStock(String symbol, String name) {
    setState(() => _watchlist[symbol] = name);
    _save();
    _refresh();
  }

  void _removeStock(String symbol) {
    setState(() {
      _watchlist.remove(symbol);
      _stocks.removeWhere((s) => s.symbol == symbol);
    });
    _save();
  }

  void _openSearch() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SearchSheet(
        api: _api,
        alreadyAdded: _watchlist.keys.toSet(),
        onAdd: _addStock,
      ),
    );
  }

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(child: _loading ? const _Loader() : _buildList()),
    );
  }

  Widget _buildList() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        if (_stocks.isNotEmpty)
          const SliverToBoxAdapter(child: _ColumnHeader()),
        if (_watchlist.isEmpty)
          SliverFillRemaining(
            child: MessageView(
              title: 'WATCHLIST EMPTY',
              actionLabel: '종목 추가',
              actionIcon: Icons.add_rounded,
              onAction: _openSearch,
            ),
          )
        else if (_stocks.isEmpty)
          SliverFillRemaining(
            child: MessageView(
              title: 'NETWORK ERROR',
              actionLabel: '다시 시도',
              onAction: () => _refresh(initial: true),
            ),
          )
        else
          SliverList.builder(
            itemCount: _stocks.length,
            itemBuilder: (_, i) {
              final stock = _stocks[i];
              return StockRow(
                key: ValueKey(stock.symbol),
                stock: stock,
                isLast: i == _stocks.length - 1,
                onRemove: () => _removeStock(stock.symbol),
              );
            },
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Title(),
              const Spacer(),
              IconAction(
                child: PopupMenuButton<SortMode>(
                  padding: EdgeInsets.zero,
                  tooltip: '정렬',
                  icon: const Icon(
                    Icons.sort_rounded,
                    color: Tokens.sub,
                    size: 17,
                  ),
                  color: Tokens.raised,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Tokens.line),
                  ),
                  onSelected: _setSort,
                  itemBuilder: (_) => [
                    for (final mode in SortMode.values)
                      PopupMenuItem(
                        value: mode,
                        child: Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: mode == _sort ? Tokens.up : Tokens.ink,
                            fontWeight: mode == _sort
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconAction(icon: Icons.add_rounded, onTap: _openSearch),
              const SizedBox(width: 6),
              IconAction(
                icon: Icons.refresh_rounded,
                loading: _refreshing,
                onTap: _refreshing ? null : _refresh,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              StatusPill(label: _updatedAt),
              ValueListenableBuilder<int>(
                valueListenable: _countdown,
                builder: (_, sec, _) => MarketHours.isUSMarketOpen()
                    ? StatusPill(
                        label:
                            '${(sec ~/ 60).toString().padLeft(2, '0')}:'
                            '${(sec % 60).toString().padLeft(2, '0')} 후 갱신',
                        color: Tokens.up,
                      )
                    : const StatusPill(label: '장 마감', color: Tokens.flat),
              ),
              if (_error.isNotEmpty)
                StatusPill(label: _error, color: Tokens.down),
            ],
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'MARKET',
        style: TextStyle(
          fontSize: 11,
          color: Tokens.sub,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.0,
        ),
      ),
      SizedBox(height: 2),
      Text.rich(
        TextSpan(
          style: TextStyle(
            fontSize: 28,
            color: Tokens.ink,
            letterSpacing: -0.5,
            height: 1.1,
          ),
          children: [
            TextSpan(
              text: 'Watch',
              style: TextStyle(fontWeight: FontWeight.w300),
            ),
            TextSpan(
              text: 'list',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(24, 0, 40, 8),
    child: Row(
      children: [
        Expanded(flex: 5, child: Text('종목', style: Tokens.columnHeader)),
        Expanded(
          flex: 3,
          child: Text(
            '차트',
            style: Tokens.columnHeader,
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            '가격 / 등락',
            style: Tokens.columnHeader,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    ),
  );
}

class _Loader extends StatelessWidget {
  const _Loader();

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Spinner(),
        SizedBox(height: 16),
        Text(
          '데이터 로딩 중',
          style: TextStyle(
            fontSize: 12,
            color: Tokens.sub,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
