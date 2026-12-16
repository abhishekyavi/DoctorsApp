import 'package:material_ui/material_ui.dart';

/// A simple molar drawn with a [CustomPainter]; Material icons have no tooth.
class ToothIcon extends StatelessWidget {
  const ToothIcon({super.key, this.size = 24, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _ToothPainter(color)),
    );
  }
}

class _ToothPainter extends CustomPainter {
  _ToothPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0.5 * w, 0.2 * h)
      ..cubicTo(0.38 * w, 0.08 * h, 0.12 * w, 0.08 * h, 0.1 * w, 0.32 * h)
      ..cubicTo(0.08 * w, 0.5 * h, 0.18 * w, 0.58 * h, 0.22 * w, 0.7 * h)
      ..cubicTo(0.26 * w, 0.84 * h, 0.28 * w, 0.95 * h, 0.34 * w, 0.95 * h)
      ..cubicTo(0.42 * w, 0.95 * h, 0.42 * w, 0.68 * h, 0.5 * w, 0.68 * h)
      ..cubicTo(0.58 * w, 0.68 * h, 0.58 * w, 0.95 * h, 0.66 * w, 0.95 * h)
      ..cubicTo(0.72 * w, 0.95 * h, 0.74 * w, 0.84 * h, 0.78 * w, 0.7 * h)
      ..cubicTo(0.82 * w, 0.58 * h, 0.92 * w, 0.5 * h, 0.9 * w, 0.32 * h)
      ..cubicTo(0.88 * w, 0.08 * h, 0.62 * w, 0.08 * h, 0.5 * w, 0.2 * h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ToothPainter oldDelegate) => oldDelegate.color != color;
}
