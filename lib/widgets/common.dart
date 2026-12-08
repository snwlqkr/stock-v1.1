import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// 헤더 오른쪽의 32×32 아이콘 버튼. [child]를 주면 그 위젯을 감싼다.
class IconAction extends StatelessWidget {
  const IconAction({
    super.key,
    this.icon,
    this.onTap,
    this.loading = false,
    this.child,
  });

  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (loading) {
      content = const Center(child: Spinner(size: 13));
    } else if (child != null) {
      content = ClipRRect(borderRadius: BorderRadius.circular(8), child: child);
    } else {
      content = GestureDetector(
        onTap: onTap,
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? Tokens.dim : Tokens.sub,
        ),
      );
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Tokens.raised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Tokens.line),
      ),
      child: content,
    );
  }
}

/// 갱신 시각·상태를 보여 주는 작은 알약 모양 라벨.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.color = Tokens.sub});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: color.withValues(alpha: 0.15)),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        color: color,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
  );
}

/// 앱 공통 로딩 표시.
class Spinner extends StatelessWidget {
  const Spinner({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: const CircularProgressIndicator(color: Tokens.up, strokeWidth: 1.5),
  );
}

/// 빈 목록·오류처럼 화면 가운데 안내 문구와 버튼 하나를 보여 주는 뷰.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: Tokens.label),
        const SizedBox(height: 22),
        GestureDetector(
          onTap: onAction,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            decoration: BoxDecoration(
              border: Border.all(color: Tokens.line),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (actionIcon != null) ...[
                  Icon(actionIcon, color: Tokens.sub, size: 16),
                  const SizedBox(width: 6),
                ],
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Tokens.sub,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
