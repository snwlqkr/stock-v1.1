import 'dart:async';

import 'package:flutter/material.dart';

import '../models/stock.dart';
import '../services/yahoo_finance_api.dart';
import '../theme/tokens.dart';
import 'common.dart';

/// 종목을 검색해 관심 목록에 추가하는 바텀시트.
class SearchSheet extends StatefulWidget {
  const SearchSheet({
    super.key,
    required this.api,
    required this.alreadyAdded,
    required this.onAdd,
  });

  final YahooFinanceApi api;
  final Set<String> alreadyAdded;
  final void Function(String symbol, String name) onAdd;

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<SearchSheet> {
  static const _debounceDelay = Duration(milliseconds: 400);

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  List<SearchResult> _results = [];
  bool _searching = false;
  String _hint = '';

  /// 가장 최근 검색어. 늦게 도착한 예전 응답을 버릴 때 쓴다.
  String _latestQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.isEmpty) {
      _clear();
      return;
    }
    // 입력이 멈춘 뒤 0.4초 지나면 검색 (타자마다 요청하지 않도록)
    _debounce = Timer(_debounceDelay, () => _search(q));
  }

  void _clear() {
    _latestQuery = '';
    setState(() {
      _results = [];
      _hint = '';
      _searching = false;
    });
  }

  Future<void> _search(String q) async {
    _latestQuery = q;
    setState(() {
      _searching = true;
      _hint = '';
    });

    List<SearchResult> found = [];
    String hint = '';
    try {
      found = await widget.api.search(q);
      if (found.isEmpty) hint = '검색 결과가 없어요';
    } on ApiException {
      hint = '검색 실패';
    } catch (_) {
      hint = '네트워크 오류';
    }

    if (!mounted || q != _latestQuery) return;
    setState(() {
      _results = found;
      _hint = hint;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        height: media.size.height * 0.8,
        decoration: const BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: Tokens.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Text('ADD TICKER', style: Tokens.label),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Tokens.sub,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildField(),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildField() {
    Widget? suffix;
    if (_searching) {
      suffix = const Padding(
        padding: EdgeInsets.all(14),
        child: Spinner(size: 14),
      );
    } else if (_ctrl.text.isNotEmpty) {
      suffix = GestureDetector(
        onTap: () {
          _ctrl.clear();
          _clear();
        },
        child: const Icon(Icons.clear_rounded, color: Tokens.sub, size: 16),
      );
    }

    return Container(
      decoration: Tokens.grooveBox,
      child: TextField(
        controller: _ctrl,
        focusNode: _focus,
        onChanged: _onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: Tokens.ink),
        decoration: InputDecoration(
          hintText: '티커 또는 종목명  (AAPL, Tesla …)',
          hintStyle: const TextStyle(color: Tokens.sub, fontSize: 13),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Tokens.sub,
            size: 16,
          ),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_results.isEmpty) {
      return Center(
        child: Text(
          _hint.isEmpty ? '티커나 회사명으로 검색하세요' : _hint,
          style: const TextStyle(fontSize: 12, color: Tokens.sub),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: _results.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 1, color: Tokens.lineDim),
      itemBuilder: (_, i) {
        final r = _results[i];
        final added = widget.alreadyAdded.contains(r.symbol);
        return _ResultTile(
          result: r,
          added: added,
          onTap: added
              ? null
              : () {
                  widget.onAdd(r.symbol, r.name);
                  Navigator.pop(context);
                },
        );
      },
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result, required this.added, this.onTap});

  final SearchResult result;
  final bool added;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.symbol,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: added ? Tokens.sub : Tokens.ink,
                    letterSpacing: 0.2,
                  ),
                ),
                if (result.name.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    result.name,
                    style: const TextStyle(fontSize: 11, color: Tokens.sub),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (added)
            const Text(
              '추가됨',
              style: TextStyle(fontSize: 11, color: Tokens.sub),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(color: Tokens.up),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '+ 추가',
                style: TextStyle(
                  fontSize: 11,
                  color: Tokens.up,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
