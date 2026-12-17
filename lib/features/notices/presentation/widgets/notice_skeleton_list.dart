import 'package:flutter/material.dart';

class NoticesSkeletonList extends StatefulWidget {
  const NoticesSkeletonList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<NoticesSkeletonList> createState() => _NoticesSkeletonListState();
}

class _NoticesSkeletonListState extends State<NoticesSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.4,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, _) => const NoticeCardSkeleton(),
      ),
    );
  }
}

/// Skeleton card matching the layout of `NoticeCard`.
class NoticeCardSkeleton extends StatelessWidget {
  const NoticeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholderColor = colorScheme.primary.withValues(alpha: 0.14);
    final pillColor = colorScheme.primaryContainer;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: placeholderColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SkeletonBox(
                    height: 16,
                    color: placeholderColor,
                    borderRadius: 6,
                  ),
                ),
                const SizedBox(width: 24),
                _SkeletonBox(
                  width: 52,
                  height: 12,
                  color: placeholderColor,
                  borderRadius: 4,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SkeletonBox(
              width: double.infinity,
              height: 12,
              color: placeholderColor,
              borderRadius: 4,
            ),
            const SizedBox(height: 6),
            FractionallySizedBox(
              widthFactor: 0.72,
              child: _SkeletonBox(
                width: double.infinity,
                height: 12,
                color: placeholderColor,
                borderRadius: 4,
              ),
            ),
            const SizedBox(height: 12),
            _SkeletonBox(
              width: 68,
              height: 22,
              color: pillColor,
              borderRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    this.width,
    required this.height,
    required this.color,
    required this.borderRadius,
  });

  final double? width;
  final double height;
  final Color color;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
