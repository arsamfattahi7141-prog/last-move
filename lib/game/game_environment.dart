
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';

class GameEnvironment extends Component
    with HasGameReference<FlameGame> {
  double _scrollOffset = 0;

  @override
  void update(double dt) {
    super.update(dt);

    _scrollOffset += dt * 150;

    if (_scrollOffset >= 100) {
      _scrollOffset -= 100;
    }
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);

    final width = game.size.x;
    final height = game.size.y;

    // پس‌زمینه چندلایه
    final backgroundPaint = ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 0),
        ui.Offset(0, height),
        const [
          ui.Color(0xFF202629),
          ui.Color(0xFF343B3D),
          ui.Color(0xFF171D20),
        ],
        const [0.0, 0.52, 1.0],
      );

    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, width, height),
      backgroundPaint,
    );

    // نور مرکزی
    final lightPaint = ui.Paint()
      ..shader = ui.Gradient.radial(
        ui.Offset(width / 2, height * 0.42),
        width * 0.8,
        const [
          ui.Color(0x223F7770),
          ui.Color(0x003F7770),
        ],
      );

    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, width, height),
      lightPaint,
    );

    // سطح مسیر
    final roadPaint = ui.Paint()
      ..shader = ui.Gradient.linear(
        ui.Offset(width * 0.12, 0),
        ui.Offset(width * 0.92, 0),
        const [
          ui.Color(0xFF252B2D),
          ui.Color(0xFF414648),
          ui.Color(0xFF252B2D),
        ],
      );

    canvas.drawRect(
      ui.Rect.fromLTRB(
        width * 0.08,
        0,
        width * 0.92,
        height,
      ),
      roadPaint,
    );

    // سایه کناره‌های مسیر
    final shadowPaint = ui.Paint()
      ..color = const ui.Color(0x66000000);

    canvas.drawRect(
      ui.Rect.fromLTRB(
        width * 0.08,
        0,
        width * 0.105,
        height,
      ),
      shadowPaint,
    );

    canvas.drawRect(
      ui.Rect.fromLTRB(
        width * 0.895,
        0,
        width * 0.92,
        height,
      ),
      shadowPaint,
    );

    // خطوط فلزی کناری
    final railPaint = ui.Paint()
      ..color = const ui.Color(0xFF85877F)
      ..strokeWidth = 2;

    canvas.drawLine(
      ui.Offset(width * 0.08, 0),
      ui.Offset(width * 0.08, height),
      railPaint,
    );

    canvas.drawLine(
      ui.Offset(width * 0.92, 0),
      ui.Offset(width * 0.92, height),
      railPaint,
    );

    // خطوط متحرک کف مسیر
    final floorPaint = ui.Paint()
      ..color = const ui.Color(0x287F9991)
      ..strokeWidth = 1;

    const spacing = 100.0;
    final visibleLines = (height / spacing).ceil() + 2;

    for (var i = 0; i < visibleLines; i++) {
      final y = (i * spacing + _scrollOffset) % (height + spacing);

      canvas.drawLine(
        ui.Offset(width * 0.11, y),
        ui.Offset(width * 0.89, y),
        floorPaint,
      );
    }

    // نشانه‌های متحرک مرکزی مسیر
    final centerPaint = ui.Paint()
      ..color = const ui.Color(0x6655D6BE);

    const dashSpacing = 120.0;
    const dashHeight = 32.0;
    final dashCount = (height / dashSpacing).ceil() + 2;

    for (var i = 0; i < dashCount; i++) {
      final y = (i * dashSpacing + _scrollOffset * 1.3) %
          (height + dashSpacing);

      final rect = ui.RRect.fromRectAndRadius(
        ui.Rect.fromCenter(
          center: ui.Offset(width / 2, y),
          width: 3,
          height: dashHeight,
        ),
        const ui.Radius.circular(2),
      );

      canvas.drawRRect(rect, centerPaint);
    }

    // نور گرم محیط
    final centerLight = ui.Paint()
      ..color = const ui.Color(0x1855D6BE)
      ..maskFilter = const ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        24,
      );

    canvas.drawCircle(
      ui.Offset(width / 2, height * 0.48),
      width * 0.22,
      centerLight,
    );

    // حاشیه تاریک
    final vignettePaint = ui.Paint()
      ..shader = ui.Gradient.radial(
        ui.Offset(width / 2, height / 2),
        width * 0.85,
        const [
          ui.Color(0x00000000),
          ui.Color(0x88000000),
        ],
        const [0.55, 1.0],
      );

    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, width, height),
      vignettePaint,
    );
  }
}
