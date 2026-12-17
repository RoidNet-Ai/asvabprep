import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Military / enlistment identity for asvabprep (owner order 2026-12-17:
/// the six new exam apps must not share one template). Deep navy, olive
/// and earth gold; rank chevrons, a mission map with an enlistment
/// route, and cut-corner (clipped) cards instead of soft rounded ones.
class MissionColors {
  MissionColors._();

  static const navy = Color(0xFF0C1B2E);
  static const navySoft = Color(0xFF16293F);
  static const olive = Color(0xFF5B6B3F);
  static const oliveDark = Color(0xFF44522E);
  static const gold = Color(0xFFC19A3D);
  static const goldBright = Color(0xFFE3B94E);
  static const paper = Color(0xFFF4F1E6);
  static const ink = Color(0xFF1A2433);
}

/// Card shape with two corners cut off, like a stencil / dog-tag plate.
const cutCorner = 18.0;

OutlinedBorder cutShape({double cut = cutCorner, BorderSide side = BorderSide.none}) {
  return _CutCornerBorder(cut: cut, side: side);
}

class _CutCornerBorder extends OutlinedBorder {
  const _CutCornerBorder({required this.cut, required super.side});

  final double cut;

  @override
  _CutCornerBorder copyWith({BorderSide? side, double? cut}) =>
      _CutCornerBorder(cut: cut ?? this.cut, side: side ?? this.side);

  Path _path(Rect rect) {
    final c = math.min(cut, rect.shortestSide / 2);
    return Path()
      ..moveTo(rect.left + c, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - c)
      ..lineTo(rect.right - c, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + c)
      ..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      _path(rect.deflate(side.width / 2)),
      Paint()
        ..color = side.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width,
    );
  }

  @override
  _CutCornerBorder scale(double t) =>
      _CutCornerBorder(cut: cut * t, side: side.scale(t));
}

/// A cut-corner plate. [onTap] makes the whole plate tappable, which is
/// the fix for "I tap a question/section and nothing opens": the tap
/// target is the full card, not only a small button inside it.
class MissionPlate extends StatelessWidget {
  const MissionPlate({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final plate = Material(
      color: color ?? scheme.surface,
      shape: cutShape(
        side: BorderSide(
          color: borderColor ?? MissionColors.olive.withValues(alpha: 0.45),
          width: 1.4,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    return plate;
  }
}

/// Rank chevrons (like a sleeve insignia). [count] stripes, gold on navy.
class RankChevrons extends StatelessWidget {
  const RankChevrons({
    super.key,
    this.count = 3,
    this.color = MissionColors.gold,
    this.width = 44,
  });

  final int count;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.22 * count + 4,
      child: CustomPaint(painter: _ChevronPainter(count, color)),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.count, this.color);
  final int count;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final stripeH = size.height / (count + 0.6);
    for (var i = 0; i < count; i++) {
      final y = i * stripeH * 1.25;
      final path = Path()
        ..moveTo(0, y)
        ..lineTo(size.width / 2, y + stripeH)
        ..lineTo(size.width, y)
        ..lineTo(size.width, y + stripeH * 0.62)
        ..lineTo(size.width / 2, y + stripeH * 1.62)
        ..lineTo(0, y + stripeH * 0.62)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.count != count || old.color != color;
}

/// Shield with a star and chevrons: the app mark, drawn in code so the
/// same badge appears on onboarding, paywall, home and the icon.
class ShieldBadge extends StatelessWidget {
  const ShieldBadge({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: CustomPaint(painter: _ShieldPainter()),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Path shield(double inset) {
      final l = inset, r = w - inset, t = inset, b = h - inset;
      return Path()
        ..moveTo(l, t + h * 0.08)
        ..quadraticBezierTo(w / 2, t - h * 0.04, r, t + h * 0.08)
        ..lineTo(r, b - h * 0.34)
        ..quadraticBezierTo(r, b - h * 0.10, w / 2, b)
        ..quadraticBezierTo(l, b - h * 0.10, l, b - h * 0.34)
        ..close();
    }

    canvas.drawPath(shield(0), Paint()..color = MissionColors.olive);
    canvas.drawPath(
      shield(w * 0.07),
      Paint()..color = MissionColors.navy,
    );
    // Gold star.
    final center = Offset(w / 2, h * 0.36);
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? w * 0.30 : w * 0.125;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = MissionColors.goldBright);
    // Two chevrons under the star.
    final chevron = Paint()..color = MissionColors.paper;
    for (var i = 0; i < 2; i++) {
      final y = h * (0.66 + i * 0.11);
      final path = Path()
        ..moveTo(w * 0.24, y)
        ..lineTo(w / 2, y + h * 0.09)
        ..lineTo(w * 0.76, y)
        ..lineTo(w * 0.76, y + h * 0.045)
        ..lineTo(w / 2, y + h * 0.135)
        ..lineTo(w * 0.24, y + h * 0.045)
        ..close();
      canvas.drawPath(path, chevron);
    }
  }

  @override
  bool shouldRepaint(_ShieldPainter old) => false;
}

/// Mission-map background: topographic contour rings, a dashed route
/// with station pins and a compass star. Drawn, never a stock photo.
class MissionMap extends StatelessWidget {
  const MissionMap({super.key, this.child, this.opacity = 1});

  final Widget? child;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: opacity,
            child: CustomPaint(painter: _MissionMapPainter()),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _MissionMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final contour = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = MissionColors.olive.withValues(alpha: 0.35);
    // Topographic rings in two corners.
    for (final origin in [
      Offset(size.width * 0.92, size.height * 0.05),
      Offset(size.width * 0.02, size.height * 0.98),
    ]) {
      for (var i = 1; i <= 5; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: origin,
            width: i * size.width * 0.34,
            height: i * size.width * 0.22,
          ),
          contour,
        );
      }
    }
    // Dashed enlistment route across the panel.
    final route = Path()
      ..moveTo(size.width * 0.04, size.height * 0.88)
      ..quadraticBezierTo(size.width * 0.30, size.height * 0.55,
          size.width * 0.52, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.74, size.height * 0.90,
          size.width * 0.96, size.height * 0.38);
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = MissionColors.gold.withValues(alpha: 0.75);
    for (final metric in route.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + 9, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dash);
        distance += 17;
      }
      // Station pins along the route.
      for (final fraction in [0.0, 0.36, 0.68, 1.0]) {
        final tangent = metric.getTangentForOffset(metric.length * fraction);
        if (tangent == null) continue;
        canvas.drawCircle(
            tangent.position, 6, Paint()..color = MissionColors.goldBright);
        canvas.drawCircle(
            tangent.position, 2.6, Paint()..color = MissionColors.navy);
      }
    }
    // Compass star, top start corner.
    final compass = Offset(size.width * 0.10, size.height * 0.16);
    final starPaint = Paint()
      ..color = MissionColors.paper.withValues(alpha: 0.5);
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      final tip = compass + Offset(math.cos(angle), math.sin(angle)) * 15;
      final side = compass +
          Offset(math.cos(angle + math.pi / 2), math.sin(angle + math.pi / 2)) *
              4;
      final side2 = compass +
          Offset(math.cos(angle - math.pi / 2), math.sin(angle - math.pi / 2)) *
              4;
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(side.dx, side.dy)
          ..lineTo(side2.dx, side2.dy)
          ..close(),
        starPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_MissionMapPainter old) => false;
}

/// Small stencil-style tag, e.g. "MISSION 01" / "FREE".
class StencilTag extends StatelessWidget {
  const StencilTag({
    super.key,
    required this.text,
    this.background = MissionColors.gold,
    this.foreground = MissionColors.navy,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: background,
        shape: cutShape(cut: 7),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Segmented progress like a rank / ammo strip: filled ticks are open.
class SegmentedProgress extends StatelessWidget {
  const SegmentedProgress({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    const segments = 14;
    final filled = (fraction.clamp(0, 1) * segments).round();
    return Row(
      children: [
        for (var i = 0; i < segments; i++) ...[
          Expanded(
            child: Container(
              height: 8,
              color: i < filled
                  ? MissionColors.olive
                  : MissionColors.olive.withValues(alpha: 0.18),
            ),
          ),
          if (i != segments - 1) const SizedBox(width: 3),
        ],
      ],
    );
  }
}
