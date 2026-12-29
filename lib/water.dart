import 'dart:math';
import 'package:flutter/material.dart';

/// خلفية مائية: أمواج وفقاعات ودوائر تتفاعل مع اللمس
class Water extends StatefulWidget {
  final List<Color> colors;
  final Widget child;
  const Water({super.key, required this.colors, required this.child});
  @override
  State<Water> createState() => _WaterState();
}

class Ripple {
  final Offset at;
  final double born;
  Ripple(this.at, this.born);
}

class _WaterState extends State<Water> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController.unbounded(vsync: this)
        ..animateTo(100000, duration: const Duration(seconds: 100000));
  final ripples = <Ripple>[];

  void touch(Offset p) {
    ripples.add(Ripple(p, c.value));
    if (ripples.length > 25) ripples.removeAt(0);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (e) => touch(e.localPosition),
        onPointerMove: (e) {
          if (ripples.isEmpty || (ripples.last.at - e.localPosition).distance > 35) {
            touch(e.localPosition);
          }
        },
        child: Stack(fit: StackFit.expand, children: [
          RepaintBoundary(child: CustomPaint(painter: _Painter(c, widget.colors, ripples))),
          widget.child,
        ]),
      );
}

class _Painter extends CustomPainter {
  final Animation<double> time;
  final List<Color> colors;
  final List<Ripple> ripples;
  _Painter(this.time, this.colors, this.ripples) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size s) {
    final t = time.value;
    canvas.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors[0], colors[1]])
              .createShader(Offset.zero & s));

    for (var i = 0; i < 18; i++) {
      final y = s.height - ((t * (20 + i * 3) + i * 97) % (s.height + 40));
      final x = (i * 73.0) % s.width + sin(t + i) * 12;
      canvas.drawCircle(Offset(x, y), 3.0 + i % 5,
          Paint()..color = Colors.white.withValues(alpha: .15));
    }

    for (var w = 0; w < 3; w++) {
      final base = s.height * (.68 + w * .08);
      final path = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width + 6; x += 6) {
        var y = base + sin(x / (55 + w * 20) + t * (1.4 + w * .4)) * (14 - w * 2);
        for (final r in ripples) {
          final age = t - r.born;
          if (age < 2) {
            final d = (x - r.at.dx).abs();
            y += sin(d / 18 - age * 9) * 18 * (1 - age / 2) * exp(-d / 120);
          }
        }
        path.lineTo(x, y);
      }
      path
        ..lineTo(s.width, s.height)
        ..close();
      canvas.drawPath(path, Paint()..color = colors[2].withValues(alpha: .25 + w * .12));
    }

    for (final r in ripples) {
      final age = t - r.born;
      if (age > 1.2) continue;
      for (var k = 0; k < 3; k++) {
        final radius = age * 120 - k * 18;
        if (radius <= 0) continue;
        canvas.drawCircle(
            r.at,
            radius,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = Colors.white.withValues(alpha: .5 * (1 - age / 1.2)));
      }
    }
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
