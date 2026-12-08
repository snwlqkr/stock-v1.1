import 'package:flutter/material.dart';

import '../models/stock.dart';
import '../theme/tokens.dart';
import 'sparkline.dart';

/// 관심 종목 한 줄. 왼쪽으로 밀면 삭제된다.
class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.stock,
    required this.isLast,
    required this.onRemove,
  });

  final Stock stock;
  final bool isLast;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final signal = Tokens.signal(stock.change);
    final chartColor = stock.trendUp ? Tokens.up : Tokens.down;

    return Dismissible(
      key: ValueKey(stock.symbol),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        color: Tokens.down.withValues(alpha: 0.1),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Tokens.down,
          size: 20,
        ),
      ),
      child: Column(
        children: [
          const Divider(height: 1, thickness: 1, color: Tokens.lineDim),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // 등락을 나타내는 왼쪽 색 막대
                  Container(width: 4, color: signal.withValues(alpha: 0.7)),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: _NameCell(stock: stock)),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                      child: SizedBox(
                        height: 32,
                        child: Sparkline(
                          data: stock.chartData,
                          color: chartColor,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: _PriceCell(stock: stock, color: signal),
                  ),
                ],
              ),
            ),
          ),
          if (isLast)
            const Divider(height: 1, thickness: 1, color: Tokens.lineDim),
        ],
      ),
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({required this.stock});
  final Stock stock;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          stock.symbol,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Tokens.ink,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          stock.name,
          style: const TextStyle(fontSize: 10, color: Tokens.sub),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    ),
  );
}

class _PriceCell extends StatelessWidget {
  const _PriceCell({required this.stock, required this.color});
  final Stock stock;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          stock.priceText,
          style: Tokens.mono.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Tokens.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          stock.changePercentText,
          style: Tokens.mono.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: 0.3,
          ),
        ),
      ],
    ),
  );
}
