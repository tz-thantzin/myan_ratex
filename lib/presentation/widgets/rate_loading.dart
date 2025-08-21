import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/app_colors.dart';

class CyclingCurrencyArc extends StatefulWidget {
  final List<String> symbols;
  final Color color;

  const CyclingCurrencyArc({
    Key? key,
    this.symbols = const <String>[r'$', '€', '¥', '£', '฿'],
    this.color = AppColors.indigo,
  }) : super(key: key);

  @override
  State<CyclingCurrencyArc> createState() => _CyclingCurrencyArcState();
}

class _CyclingCurrencyArcState extends State<CyclingCurrencyArc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get currentSymbol {
    final int count = widget.symbols.length;
    final int index = (_controller.value * count).floor() % count;
    return widget.symbols[index];
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80.w,
      height: 80.h,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              RotationTransition(
                turns: _controller,
                child: CustomPaint(
                  size: Size(60.w, 60.h),
                  painter: ArcPainter(color: widget.color),
                ),
              ),
              Text(
                currentSymbol,
                style: TextStyle(
                  fontSize: 36.sp,
                  color: widget.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ArcPainter extends CustomPainter {
  final Color color;
  ArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 4.w
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Rect arcRect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Draw an arc (¾ of a circle)
    final double startAngle = 0.0;
    final double sweepAngle = 1.5 * 3.1416; // 270°

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
