import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const total = 4.8; // seconds
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4800))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    })
    ..forward();
  bool _left = false;

  void _next() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(pageBuilder: (_, __, ___) => const OnboardingScreen(), transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c)));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final t = _c.value;
            final sec = t * total;
            return Stack(children: [
              Positioned.fill(child: DecoratedBox(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF06331F), Color(0xFF0D6B3C), C.green, Color(0xFF8EE3AC)], stops: [0, .4, .72, 1])))),
              Positioned.fill(child: CustomPaint(painter: _ScenePainter(sec, t))),
              // brand block
              Positioned(
                top: size.height * 0.1,
                left: 0,
                right: 0,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  builder: (_, v, w) => Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: Transform.translate(offset: Offset(0, -(1 - v) * 50), child: w)),
                  child: Column(children: [
                    Transform.translate(
                      offset: Offset(0, -sin(sec * 2.8) * 5),
                      child: Transform.rotate(angle: -0.09, child: Container(width: 82, height: 82, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 30, offset: const Offset(0, 16))]), child: const Center(child: Text('f', style: TextStyle(color: C.green, fontSize: 58, fontWeight: FontWeight.w800))))),
                    ),
                    const SizedBox(height: 14),
                    const Text('foodzy', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1.5)),
                    const SizedBox(height: 18),
                    const Text('FOODZY DELIVERY', style: TextStyle(color: Color(0xFFBFF3D3), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 3)),
                    const SizedBox(height: 8),
                    const Text("Hungry? We'll be\nthere in minutes.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500, height: 1.12, letterSpacing: -0.8)),
                  ]),
                ),
              ),
              Positioned(
                bottom: 52,
                left: size.width / 2 - 60,
                child: ClipRRect(borderRadius: BorderRadius.circular(4), child: SizedBox(width: 120, height: 4, child: LinearProgressIndicator(value: Curves.easeInOut.transform(t), backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.white)))),
              ),
              const Positioned(bottom: 22, left: 0, right: 0, child: Center(child: Text('Tap anywhere to skip', style: TextStyle(color: Color(0xFFE4F8EC), fontSize: 11)))),
            ]);
          },
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final double sec, t;
  _ScenePainter(this.sec, this.t);

  static const back = [[0, 46, 90], [52, 38, 125], [96, 52, 80], [154, 34, 140], [194, 56, 100], [256, 40, 120], [302, 50, 76], [358, 42, 110]];
  static const front = [[10, 54, 70], [70, 40, 100], [116, 60, 60], [182, 44, 92], [232, 56, 66], [294, 42, 108], [342, 56, 78]];

  void _skyline(Canvas c, Size s, List<List<int>> items, Color fill, Color win, double bottom, double speed) {
    final off = -((sec * speed) % 400);
    final scale = s.width / 390;
    for (var rep = 0; rep < 3; rep++) {
      for (var bi = 0; bi < items.length; bi++) {
        final b = items[bi];
        final x = (off + rep * 400 + b[0]) * scale, w = b[1] * scale, h = b[2].toDouble();
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, s.height - bottom - h, w, h), const Radius.circular(3));
        c.drawRRect(rect, Paint()..color = fill);
        for (var r = 0; r < (h - 12) ~/ 16; r++) {
          for (var col = 0; col < max(1, (b[1] - 10) ~/ 14); col++) {
            final lit = (r + col + bi) % 3 == 0;
            c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + (8 + col * 14) * scale, s.height - bottom - h + 10 + r * 16, 6 * scale, 8), const Radius.circular(1.5)), Paint()..color = win.withOpacity(lit ? 1 : .35));
          }
        }
      }
    }
  }

  @override
  void paint(Canvas c, Size s) {
    // stars + sun
    final sp = Paint()..color = Colors.white.withOpacity(.55 + .35 * sin(sec * 2));
    for (var i = 0; i < 18; i++) {
      c.drawCircle(Offset((i * 83) % s.width, 30 + (i * 47) % (s.height * 0.28)), i % 3 == 0 ? 1.8 : 1.2, sp);
    }
    c.drawCircle(Offset(s.width - 60, 80), 24, Paint()..color = const Color(0xFFFFF6C9)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    c.drawCircle(Offset(s.width - 60, 80), 22, Paint()..color = const Color(0xFFFFF6C9));
    // clouds
    for (var i = 0; i < 3; i++) {
      final x = ((sec * (16 + i * 7) + i * 140) % (s.width + 200)) - 100;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, s.height * (0.38 + i * 0.05), 60 - i * 8, 14), const Radius.circular(8)), Paint()..color = Colors.white.withOpacity(.16));
    }
    _skyline(c, s, back, const Color(0xB3063C22), const Color(0x80DCFFE6), 130, 22);
    _skyline(c, s, front, const Color(0xFF062A19), const Color(0xFFFFE27A), 118, 50);
    // road
    final roadTop = s.height - 125;
    c.drawRect(Rect.fromLTWH(0, roadTop, s.width, 125), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF123524), Color(0xFF08170F)]).createShader(Rect.fromLTWH(0, roadTop, s.width, 125)));
    c.drawRect(Rect.fromLTWH(0, roadTop, s.width, 5), Paint()..color = const Color(0xFF5CC88A));
    final lane = Paint()..color = C.yellow;
    final shift = -((sec * 150) % 68);
    for (var x = shift; x < s.width; x += 68) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, roadTop + 74, 34, 5), const Radius.circular(2)), lane);
    }
    // rider path: in (0-26%), hold, out (74-100%)
    double dx;
    if (t < .26) {
      dx = -480 * (1 - Curves.easeOutCubic.transform(t / .26));
    } else if (t < .74) {
      dx = 0;
    } else {
      dx = 560 * Curves.easeInCubic.transform((t - .74) / .26);
    }
    const bikeW = 270.0;
    final scale = bikeW / 230;
    final left = s.width / 2 - bikeW / 2 + dx;
    final bottomY = roadTop + 58 + 28; // wheel contact near lane
    c.save();
    c.translate(left, bottomY - 150 * scale);
    // shadow
    c.drawOval(Rect.fromLTWH(24 * scale, 140 * scale, 180 * scale, 10), Paint()..color = Colors.black.withOpacity(.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    // speed lines + dust
    final spd = Paint()..strokeCap = StrokeCap.round..strokeWidth = 4;
    for (var i = 0; i < 3; i++) {
      final p = ((sec * 2 + i * .33) % 1);
      spd.color = Colors.white.withOpacity((p < .3 ? p / .3 : 1 - p) * .7);
      c.drawLine(Offset(-60 + 20 - p * 50 + i * 8, 52 * scale + i * 18), Offset(-8 - p * 50 + i * 8, 52 * scale + i * 18), spd);
    }
    for (var i = 0; i < 3; i++) {
      final p = ((sec * 1.4 + i * .33) % 1);
      c.drawCircle(Offset(4 - p * 46, 140 * scale - p * 18), 3 + p * 8, Paint()..color = Colors.white.withOpacity((1 - p) * .55));
    }
    c.scale(scale);
    final bob = sin(sec * 2 * pi / .42) * 1.6;
    c.translate(0, bob - 1.6);
    _rider(c, sec);
    c.restore();
  }

  void _wheel(Canvas c, double cx, double cy, double ang) {
    c.drawCircle(Offset(cx, cy), 22, Paint()..color = const Color(0xFF1C1C1C));
    c.drawCircle(Offset(cx, cy), 14, Paint()..color = const Color(0xFFF1F1F1));
    final sp = Paint()..color = const Color(0xFFBDBDBD)..strokeWidth = 1.6..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = ang + i * pi / 4;
      c.drawLine(Offset(cx + cos(a) * 13, cy + sin(a) * 13), Offset(cx - cos(a) * 13, cy - sin(a) * 13), sp);
    }
    c.drawCircle(Offset(cx, cy), 4.5, Paint()..color = C.green);
  }

  void _line(Canvas c, Offset a, Offset b, Color col, double w) => c.drawLine(a, b, Paint()..color = col..strokeWidth = w..strokeCap = StrokeCap.round);

  void _rider(Canvas c, double sec) {
    final ang = sec * 2 * pi / .35;
    // delivery box
    c.save();
    c.translate(40, 96);
    c.rotate(-sin(sec * 2 * pi / .42) * .03);
    c.translate(-40, -96);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 52, 52, 42), const Radius.circular(8)), Paint()..color = Colors.white);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14, 52, 52, 11), const Radius.circular(6)), Paint()..color = const Color(0xFFBFEACF));
    final tp = TextPainter(text: const TextSpan(text: 'f', style: TextStyle(color: C.green, fontSize: 24, fontWeight: FontWeight.w800)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, Offset(40 - tp.width / 2, 64));
    c.restore();
    _line(c, const Offset(22, 96), const Offset(58, 96), const Color(0xFF2B2B2B), 4);
    // scarf
    final flap = sin(sec * 2 * pi / .26) * 5;
    final scarf = Path()..moveTo(116, 50)..quadraticBezierTo(98, 46 + flap, 86, 58)..quadraticBezierTo(96, 56, 106, 62 + flap)..quadraticBezierTo(98, 64, 92, 72)..quadraticBezierTo(106, 64, 122, 64)..close();
    c.drawPath(scarf, Paint()..color = C.yellow);
    // back leg
    final legB = Path()..moveTo(86, 84)..lineTo(110, 94)..lineTo(104, 116);
    c.drawPath(legB, Paint()..color = const Color(0xFF2A2A5A).withOpacity(.75)..style = PaintingStyle.stroke..strokeWidth = 11..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    // bike body
    _line(c, const Offset(48, 118), const Offset(72, 94), const Color(0xFF2B2B2B), 7);
    c.drawPath(Path()..moveTo(66, 94)..quadraticBezierTo(84, 78, 114, 82)..lineTo(138, 92)..lineTo(132, 102)..lineTo(70, 102)..close(), Paint()..color = Colors.white);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(88, 98, 38, 20), const Radius.circular(5)), Paint()..color = const Color(0xFF333333));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(58, 84, 46, 8), const Radius.circular(4)), Paint()..color = const Color(0xFF1C1C1C));
    _line(c, const Offset(140, 84), const Offset(172, 118), const Color(0xFF444444), 6);
    _line(c, const Offset(138, 80), const Offset(152, 74), const Color(0xFF1C1C1C), 6);
    c.drawPath(Path()..moveTo(150, 86)..quadraticBezierTo(160, 84, 160, 92)..lineTo(152, 94)..close(), Paint()..color = const Color(0xFFFFE27A));
    _wheel(c, 48, 118, ang);
    _wheel(c, 172, 118, ang);
    // torso, arm
    _line(c, const Offset(86, 84), const Offset(112, 52), C.yellow, 24);
    _line(c, const Offset(112, 56), const Offset(146, 78), C.yellow, 10);
    c.drawCircle(const Offset(148, 79), 6, Paint()..color = const Color(0xFFF6C9A0));
    // front leg
    final legF = Path()..moveTo(88, 84)..lineTo(116, 92)..lineTo(108, 118);
    c.drawPath(legF, Paint()..color = const Color(0xFF3B3B8F)..style = PaintingStyle.stroke..strokeWidth = 11..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(100, 114, 20, 9), const Radius.circular(4.5)), Paint()..color = Colors.white);
    // head + helmet
    c.drawCircle(const Offset(122, 36), 14, Paint()..color = const Color(0xFFF6C9A0));
    c.drawPath(Path()..moveTo(107, 36)..arcToPoint(const Offset(137, 34), radius: const Radius.circular(15))..lineTo(137, 38)..lineTo(107, 38)..close(), Paint()..color = const Color(0xFF1C1C1C));
    c.drawLine(const Offset(107, 36), const Offset(137, 36), Paint()..color = C.yellow..strokeWidth = 3);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(130, 33, 13, 6), const Radius.circular(3)), Paint()..color = const Color(0xFF7FD1FF));
    c.drawCircle(const Offset(130, 43), 1.8, Paint()..color = const Color(0xFF1C1C1C));
    c.drawArc(const Rect.fromLTWH(128, 42, 8, 6), 0.2, 2.7, false, Paint()..color = const Color(0xFFA5532B)..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.sec != sec;
}
