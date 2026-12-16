import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/practice_store.dart';
import '../theme/app_theme.dart';

/// Fades and slides its child in, delayed by [index] for a staggered list.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final delay = math.min(index, 8) * 0.06;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + (delay * 1000).round()),
      curve: Interval(delay / (0.42 + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Counts up from zero to [value] once, formatting each frame.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        format(v.round()),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Shows a shimmering skeleton the first time a tab opens, then [child].
class SkeletonGate extends StatefulWidget {
  const SkeletonGate({super.key, required this.tab, required this.child});

  final String tab;
  final Widget child;

  @override
  State<SkeletonGate> createState() => _SkeletonGateState();
}

class _SkeletonGateState extends State<SkeletonGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final store = PracticeScope.read(context);
    if (store.loadedTabs.add(widget.tab)) {
      _loading = true;
      _controller.forward().whenComplete(() {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _loading
          ? _Skeleton(key: const ValueKey('skeleton'), animation: _controller)
          : KeyedSubtree(key: const ValueKey('content'), child: widget.child),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget bar(double height, {double? width, double radius = 16}) => Container(
          height: height,
          width: width,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: palette.muted,
            borderRadius: BorderRadius.circular(radius),
          ),
        );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) {
          final x = rect.width * (animation.value * 3 % 2 - 0.5);
          return LinearGradient(
            colors: [
              palette.muted,
              palette.isDark ? const Color(0xFF243663) : Colors.white,
              palette.muted,
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _SlideGradient(x),
          ).createShader(rect);
        },
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(18, width: 160, radius: 8),
            Row(
              children: [
                Expanded(child: bar(96)),
                const SizedBox(width: 12),
                Expanded(child: bar(96)),
              ],
            ),
            for (var i = 0; i < 4; i++) bar(76),
          ],
        ),
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.dx);

  final double dx;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(dx, 0, 0);
}

/// A check mark that draws itself inside a growing circle.
class AnimatedCheck extends StatelessWidget {
  const AnimatedCheck({
    super.key,
    required this.progress,
    this.size = 96,
    this.color = AppColors.aqua,
  });

  final double progress;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final circle = Curves.elasticOut.transform(
      (progress / 0.5).clamp(0.0, 1.0),
    );
    return Transform.scale(
      scale: 0.4 + 0.6 * circle,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, 0.3)!, color],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _CheckPainter(((progress - 0.3) / 0.4).clamp(0.0, 1.0)),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.08
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}

/// Shows a celebratory check with [message] that closes itself.
Future<void> showSuccess(BuildContext context, String message,
    {String? detail}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, __) =>
        _SuccessOverlay(message: message, detail: detail),
  );
}

class _SuccessOverlay extends StatefulWidget {
  const _SuccessOverlay({required this.message, this.detail});

  final String message;
  final String? detail;

  @override
  State<_SuccessOverlay> createState() => _SuccessOverlayState();
}

class _SuccessOverlayState extends State<_SuccessOverlay>
    with SingleTickerProviderStateMixin {
  // The overlay closes itself when the controller finishes.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward().whenComplete(() {
      if (mounted) Navigator.of(context).pop();
    });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: palette.shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => AnimatedCheck(
                  progress: (_controller.value / 0.6).clamp(0.0, 1.0),
                  size: 84,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
              if (widget.detail != null) ...[
                const SizedBox(height: 4),
                Text(
                  widget.detail!,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A friendly empty state built from layered icons.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
      child: Column(
        children: [
          SizedBox(
            width: 120,
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.16),
                        AppColors.violet.withValues(alpha: 0.12),
                      ],
                    ),
                  ),
                ),
                Icon(icon, size: 46, color: AppColors.primary),
                const Positioned(
                  right: 6,
                  top: 10,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 20,
                    color: AppColors.violet,
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 14,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.aqua.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: palette.textSecondary,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}
