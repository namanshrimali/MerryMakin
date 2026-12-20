import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../themes/pro_themes.dart';

enum ProEffectType {
  none,
  snowflake,
  fall_leaves,
  sakura,
  stars,
  balloons,

  bubbles,
  confetti,
  hearts,
  // lanterns,
}

enum SnowflakeType {
  classic, // 6-branched recursive snowflake
  star, // 8-pointed star-like snowflake
  hexagonal, // Hexagonal center with detailed branches
}

extension ProEffectTypeExtension on ProEffectType {
  String get displayName {
    switch (this) {
      case ProEffectType.none:
        return 'No Effects';
      case ProEffectType.balloons:
        return 'Floating Balloons';
      case ProEffectType.snowflake:
        return 'Snowflakes';
      case ProEffectType.stars:
        return 'Twinkling Stars';
      case ProEffectType.bubbles:
        return 'Rising Bubbles';
      case ProEffectType.confetti:
        return 'Party Confetti';
      case ProEffectType.hearts:
        return 'Floating Hearts';
      // case ProEffectType.lanterns:
      //   return 'Glowing Lanterns';
      case ProEffectType.fall_leaves:
        return 'Fall leaves';
      case ProEffectType.sakura:
        return 'Sakura Petals';
    }
  }
}

class ProThemeEffects extends StatefulWidget {
  final ProThemeType themeType;
  final ProEffectType effectType;
  final Widget child;
  final Size size;

  const ProThemeEffects({
    Key? key,
    required this.themeType,
    required this.effectType,
    required this.child,
    required this.size,
  }) : super(key: key);

  @override
  State<ProThemeEffects> createState() => _ProThemeEffectsState();
}

class _ProThemeEffectsState extends State<ProThemeEffects>
    with TickerProviderStateMixin {
  late List<EffectItem> effects;
  late AnimationController _controller;
  final Random random = Random();

  @override
  void initState() {
    // get size of screen, height and width
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 300),
      vsync: this,
    );
    _syncEffects();
  }

  bool get _hasEffect => widget.effectType != ProEffectType.none;

  // Only run the ticker when there is something to draw. A ticker that runs
  // for ProEffectType.none forces a full-page frame every vsync.
  void _syncEffects() {
    effects = _hasEffect
        ? List.generate(15, (index) => _createEffect(initialSize: index))
        : <EffectItem>[];
    if (_hasEffect) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didUpdateWidget(covariant ProThemeEffects oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.effectType != widget.effectType) _syncEffects();
  }

  EffectItem _createEffect({int initialSize = 0}) {
    // Randomly assign snowflake type if effect is snowflake
    SnowflakeType? snowflakeType;
    if (widget.effectType == ProEffectType.snowflake) {
      final types = SnowflakeType.values;
      snowflakeType = types[random.nextInt(types.length)];
    }
    
    // Add rotation speed for snowflakes - each rotates at different rate
    double rotationSpeed = 0;
    if (widget.effectType == ProEffectType.snowflake) {
      // Random rotation speed between 0.5 and 2.0 radians per full cycle
      rotationSpeed = 5 + random.nextDouble() * 1.5;
    }
    
    if (widget.effectType == ProEffectType.sakura) {
      // Controller runs 300s per cycle; ~60-100 cycles gives a 3-5s flutter
      rotationSpeed = 60 + random.nextDouble() * 40;
    }

    // Determine wind sensitivity based on effect type
    double windSensitivity = 0.0;
    if (widget.effectType == ProEffectType.fall_leaves ||
        widget.effectType == ProEffectType.sakura) {
      // Leaves and petals are most affected by wind
      windSensitivity = 20 + random.nextDouble() * 10;
    } else if (widget.effectType == ProEffectType.snowflake) {
      // Snowflakes drift with wind but less than leaves
      // All snowflakes use same sensitivity range for consistency
      windSensitivity = 10 + random.nextDouble() * 10;
    } else if (widget.effectType == ProEffectType.confetti) {
      // Confetti is affected by wind
      windSensitivity = 20 + random.nextDouble() * 0.3;
    } else if (widget.effectType == ProEffectType.balloons) {
      // Balloons drift with wind
      windSensitivity = 20 + random.nextDouble() * 0.3;
    }
    
    // For snowflakes, use same wind phase (0) so they all follow same wind direction
    // For other effects, use random phase for individual variation
    final windPhase = (widget.effectType == ProEffectType.snowflake) 
        ? 0.0 
        : random.nextDouble() * 2 * pi;
    
    return EffectItem(
      position: Offset(
        random.nextDouble() * widget.size.width,
        random.nextDouble() * widget.size.height,
      ),
      size: initialSize + 10 + random.nextDouble() * 20,
      speed: widget.effectType == ProEffectType.sakura
          ? 7.5 + random.nextDouble() * 1.5
          : 5 + random.nextDouble(),
      angle: random.nextDouble() * pi * 2,
      rotationSpeed: rotationSpeed,
      snowflakeType: snowflakeType,
      windSensitivity: windSensitivity,
      windPhase: windPhase,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_hasEffect)
          Positioned.fill(
            child: IgnorePointer(
              // Isolate the per-frame repaint from the page underneath.
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: EffectPainter(
                        themeType: widget.themeType,
                        effectType: widget.effectType,
                        progress: _controller.value,
                        effects: effects,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class EffectItem {
  Offset position;
  final double size;
  final double speed;
  final double angle;
  final double rotationSpeed;
  final SnowflakeType? snowflakeType;
  final double windSensitivity;
  final double windPhase;

  EffectItem({
    required this.position,
    required this.size,
    required this.speed,
    this.angle = 0,
    this.rotationSpeed = 0,
    this.snowflakeType,
    this.windSensitivity = 0.0,
    this.windPhase = 0.0,
  });
}

class EffectPainter extends CustomPainter {
  final ProThemeType themeType;
  final ProEffectType effectType;
  final double progress;
  final List<EffectItem> effects;

  EffectPainter({
    required this.themeType,
    required this.effectType,
    required this.progress,
    required this.effects,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final theme = ProThemes.themes[themeType]!.theme;

    // Get theme-specific colors for Chinese New Year
    List<Color> effectColors = [theme.primaryColor];
    if (themeType == ProThemeType.chineseNewYear ||
        themeType == ProThemeType.christmasWinter) {
      effectColors = [
        theme.primaryColor, // Orange
        theme.colorScheme.secondary, // Gold
        theme.colorScheme.tertiary, // Red
        theme.colorScheme.tertiary.withRed(240), // Light red
      ];
    }
    if (effectType == ProEffectType.fall_leaves) {
      effectColors = [Colors.orangeAccent, Colors.red];
    }
    if (effectType == ProEffectType.sakura) {
      effectColors = const [
        Color(0xFFFFD1DC), // Pale blossom
        Color(0xFFFFB7C5), // Sakura pink
        Color(0xFFFFC8D6),
        Color(0xFFF9A8BE),
        Color(0xFFFFE0E8), // Almost white
      ];
    }
    // Romantic colors for hearts - soft pinks, roses, and warm reds
    if (effectType == ProEffectType.hearts) {
      if (themeType == ProThemeType.romantic) {
        effectColors = [
          const Color(0xFFFFB6C1), // Light Pink
          const Color(0xFFFF69B4), // Hot Pink
          const Color(0xFFFF1493), // Deep Pink
          const Color(0xFFFFC0CB), // Pink
          const Color(0xFFFFB6C1), // Light Pink
        ];
      } else {
        effectColors = [
          const Color(0xFFFF69B4), // Hot Pink
          const Color(0xFFFF1493), // Deep Pink
          const Color(0xFFFF6B9D), // Rose Pink
          const Color(0xFFFFB6C1), // Light Pink
          const Color(0xFFFFC0CB), // Pink
          const Color(0xFFFF69B4), // Hot Pink
        ];
      }
    }

    // Wind is global (same for every particle) - compute once per frame.
    final windDirectionBase =
        sin(progress * 2 * pi * 0.03) * pi * 0.7 + sin(progress * 2 * pi * 0.08) * 0.5 * 0.3;
    final windStrength1 = sin(progress * 2 * pi * 0.3);
    final windStrength2 = sin(progress * 2 * pi * 0.5);
    final windStrength3 = sin(progress * 2 * pi * 0.2);
    final windStrength =
        ((windStrength1 * 0.5 + windStrength2 * 0.3 + windStrength3 * 0.2 + 1.0) / 2.0) * 0.2;
    final direction =
        (effectType == ProEffectType.balloons || effectType == ProEffectType.bubbles) ? -1 : 1;
    final usesPalette = effectType == ProEffectType.confetti ||
        effectType == ProEffectType.fall_leaves ||
        effectType == ProEffectType.sakura ||
        effectType == ProEffectType.snowflake ||
        effectType == ProEffectType.hearts;

    for (var i = 0; i < effects.length; i++) {
      final effect = effects[i];
      final color = usesPalette
          ? effectColors[i % effectColors.length].withOpacity(0.6)
          : theme.primaryColor.withOpacity(0.2);

      final windDirection = windDirectionBase + effect.windPhase;
      final windDriftX = cos(windDirection) * windStrength * effect.windSensitivity * size.width;
      final windDriftY = sin(windDirection) * windStrength * effect.windSensitivity * size.height;
      final yOffset = direction * ((progress * effect.speed * size.height) % size.height);

      final finalX = (effect.position.dx + windDriftX) % size.width;
      final finalY = (effect.position.dy + yOffset + windDriftY) % size.height;
      final position = Offset(finalX < 0 ? finalX + size.width : finalX,
          finalY < 0 ? finalY + size.height : finalY);

      // ---------------------------------------------------------------
      // PERFORMANCE CONTRACT: effects never draw directly in this loop.
      // Every effect goes through _blit(), which records the particle once
      // into a cached ui.Picture and replays it with a cheap transform.
      // Per-frame motion = translate / rotate / scale only.
      // See EffectSpriteCache below and docs/EFFECTS_PERFORMANCE.md.
      // ---------------------------------------------------------------
      switch (effectType) {
        case ProEffectType.none:
          break;
        case ProEffectType.snowflake:
          final flakeType = effect.snowflakeType ?? SnowflakeType.classic;
          _blit(canvas,
              kind: (ProEffectType.snowflake, flakeType),
              color: color,
              size: effect.size,
              position: position,
              rotation: effect.angle + (progress * 2 * pi * effect.rotationSpeed),
              record: (c, paint, sz, _) =>
                  _drawSnowflake(c, Offset.zero, sz, 0, paint, snowflakeType: flakeType));
          break;
        case ProEffectType.stars:
          _blit(canvas,
              kind: ProEffectType.stars,
              color: color,
              size: effect.size,
              position: position,
              record: (c, paint, sz, _) => _drawStar(c, Offset.zero, sz, paint));
          break;
        case ProEffectType.bubbles:
          _blit(canvas,
              kind: ProEffectType.bubbles,
              color: color,
              size: effect.size,
              position: position,
              record: (c, paint, sz, _) => _drawBubble(c, Offset.zero, sz, paint));
          break;
        case ProEffectType.confetti:
          _blit(canvas,
              kind: ProEffectType.confetti,
              color: color,
              size: effect.size,
              position: position,
              rotation: progress * 2 * pi,
              record: (c, paint, sz, _) => _drawConfetti(c, Offset.zero, sz, paint));
          break;
        case ProEffectType.hearts:
          // Slow shimmer/sparkle phase is quantised into buckets: the picture
          // is re-recorded only when the bucket changes (every ~2.5s).
          _blit(canvas,
              kind: ProEffectType.hearts,
              color: color,
              size: effect.size,
              position: position,
              rotation: effect.angle + (progress * 2 * pi * 0.2),
              uniformScale: 1.0 + sin(progress * 2 * pi * 2.5) * 0.1, // beating
              timeBuckets: 120,
              record: (c, paint, sz, phase) =>
                  _drawHeart(c, Offset.zero, sz, paint, 0, phase));
          break;
        case ProEffectType.balloons:
          _blit(canvas,
              kind: ProEffectType.balloons,
              color: color,
              size: effect.size,
              position: position,
              record: (c, paint, sz, _) => _drawBalloon(c, Offset.zero, sz, paint));
          break;
        case ProEffectType.sakura:
          final t = progress * 2 * pi * effect.rotationSpeed;
          final sway = sin(t + effect.windPhase) * 12;
          _blit(canvas,
              kind: ProEffectType.sakura,
              color: color,
              size: effect.size * 0.9,
              position: position.translate(sway, 0),
              rotation: effect.angle +
                  sin(t * 0.7 + effect.windPhase) * 0.9 +
                  windDirection * 0.2,
              scaleY: 0.25 + 0.75 * cos(t * 1.3 + effect.angle).abs(), // 3D flutter
              record: (c, paint, sz, _) =>
                  _drawSakuraPetal(c, Offset.zero, sz, 0, 1.0, paint));
          break;
        case ProEffectType.fall_leaves:
          _blit(canvas,
              kind: ProEffectType.fall_leaves,
              color: color,
              size: effect.size,
              position: position,
              rotation: effect.angle + windDirection * 0.4,
              record: (c, paint, sz, _) => _drawMapleLeaf(c, Offset.zero, sz, 0, paint));
          break;
      }
    }
  }

  /// Draws one particle from the sprite cache. This is the ONLY way effects
  /// should put pixels on the canvas from [paint].
  ///
  /// [record] draws the particle centred on the origin, un-rotated, at
  /// [size] pixels. It runs once per (kind, colour, whole-pixel size, time
  /// bucket) and is then replayed as a single drawPicture call.
  void _blit(
    Canvas canvas, {
    required Object kind,
    required Color color,
    required double size,
    required Offset position,
    required void Function(Canvas canvas, Paint paint, double size, double phase) record,
    double rotation = 0,
    double scaleY = 1,
    double uniformScale = 1,
    int timeBuckets = 1,
  }) {
    final picture = EffectSpriteCache.get(
      kind: kind,
      color: color,
      sizePx: max(1, size.round()),
      bucket: timeBuckets <= 1 ? 0 : (progress * timeBuckets).floor() % timeBuckets,
      timeBuckets: timeBuckets,
      record: record,
    );
    canvas.save();
    canvas.translate(position.dx, position.dy);
    if (rotation != 0) canvas.rotate(rotation);
    if (uniformScale != 1 || scaleY != 1) {
      canvas.scale(uniformScale, uniformScale * scaleY);
    }
    canvas.drawPicture(picture);
    canvas.restore();
  }

  void _drawSakuraPetal(Canvas canvas, Offset center, double size,
      double rotation, double flip, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    // Flip squashes the petal along one axis, like it turning in the air
    canvas.scale(1.0, 0.25 + 0.75 * flip.abs());

    final w = size * 0.5;
    final h = size * 0.6;
    // Heart-ish petal with the signature notch at the tip
    final path = Path()
      ..moveTo(0, h)
      ..cubicTo(-w * 1.3, h * 0.5, -w * 1.1, -h * 0.7, -w * 0.25, -h)
      ..lineTo(0, -h * 0.72) // notch
      ..lineTo(w * 0.25, -h)
      ..cubicTo(w * 1.1, -h * 0.7, w * 1.3, h * 0.5, 0, h)
      ..close();

    final base = paint.color;
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.8),
          radius: 1.3,
          colors: [
            Color.lerp(base, const Color(0xFFE75480), 0.5)!
                .withOpacity(base.opacity),
            base,
            Colors.white.withOpacity(base.opacity * 0.8),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTRB(-w, -h, w, h)),
    );
    // Faint centre vein
    canvas.drawLine(
      Offset(0, h * 0.9),
      Offset(0, -h * 0.4),
      Paint()
        ..color = const Color(0xFFE75480).withOpacity(0.15)
        ..strokeWidth = 0.6,
    );
    canvas.restore();
  }

  void _drawBubble(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawCircle(center, size / 2, paint);

    // Add highlight to bubble
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(center.dx - size * 0.2, center.dy - size * 0.2),
      size * 0.2,
      highlightPaint,
    );
  }

  void _drawConfetti(Canvas canvas, Offset center, double size, Paint paint) {
    // Rotation is applied by _blit as a transform.
    canvas.drawRect(
        Rect.fromCenter(center: center, width: size * 0.4, height: size), paint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint, double rotation, double progress) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    
    final double heartSize = size * 0.5;
    
    // Create romantic, delicate heart shape with many smooth, elegant curves
    // Using multiple bezier curves for ultra-smooth, detailed heart shape
    final path = Path();
    
    // Start from bottom point - more rounded and delicate
    path.moveTo(0, heartSize * 0.35);
    
    // Bottom left curve - first curve segment (more detailed)
    path.cubicTo(
      -heartSize * 0.15, heartSize * 0.28,  // Control point 1
      -heartSize * 0.25, heartSize * 0.18, // Control point 2
      -heartSize * 0.32, heartSize * 0.08, // End point
    );
    
    // Left side curve - second curve segment
    path.cubicTo(
      -heartSize * 0.38, heartSize * 0.0,  // Control point 1
      -heartSize * 0.42, -heartSize * 0.12, // Control point 2
      -heartSize * 0.45, -heartSize * 0.25, // End point
    );
    
    // Left lower lobe curve - third curve segment
    path.cubicTo(
      -heartSize * 0.48, -heartSize * 0.38, // Control point 1
      -heartSize * 0.50, -heartSize * 0.48, // Control point 2
      -heartSize * 0.50, -heartSize * 0.58, // End point
    );
    
    // Left upper lobe curve - fourth curve segment
    path.cubicTo(
      -heartSize * 0.50, -heartSize * 0.65, // Control point 1
      -heartSize * 0.48, -heartSize * 0.72, // Control point 2
      -heartSize * 0.44, -heartSize * 0.78, // End point
    );
    
    // Top of left lobe - fifth curve segment (more rounded)
    path.cubicTo(
      -heartSize * 0.40, -heartSize * 0.82, // Control point 1
      -heartSize * 0.34, -heartSize * 0.85, // Control point 2
      -heartSize * 0.26, -heartSize * 0.80, // End point
    );
    
    // Left lobe inner curve - sixth curve segment
    path.cubicTo(
      -heartSize * 0.20, -heartSize * 0.75, // Control point 1
      -heartSize * 0.16, -heartSize * 0.70, // Control point 2
      -heartSize * 0.14, -heartSize * 0.65, // End point
    );
    
    // Approaching center dip - seventh curve segment
    path.cubicTo(
      -heartSize * 0.12, -heartSize * 0.60, // Control point 1
      -heartSize * 0.10, -heartSize * 0.68, // Control point 2
      -heartSize * 0.08, -heartSize * 0.72, // End point
    );
    
    // Top center dip - eighth curve segment (deeper and more romantic)
    path.cubicTo(
      -heartSize * 0.05, -heartSize * 0.74, // Control point 1
      heartSize * 0.05, -heartSize * 0.74,  // Control point 2
      heartSize * 0.08, -heartSize * 0.72,  // End point
    );
    
    // Leaving center dip - ninth curve segment
    path.cubicTo(
      heartSize * 0.10, -heartSize * 0.68, // Control point 1
      heartSize * 0.12, -heartSize * 0.60, // Control point 2
      heartSize * 0.14, -heartSize * 0.65, // End point
    );
    
    // Right lobe inner curve - tenth curve segment
    path.cubicTo(
      heartSize * 0.16, -heartSize * 0.70, // Control point 1
      heartSize * 0.20, -heartSize * 0.75, // Control point 2
      heartSize * 0.26, -heartSize * 0.80, // End point
    );
    
    // Top of right lobe - eleventh curve segment (more rounded)
    path.cubicTo(
      heartSize * 0.34, -heartSize * 0.85, // Control point 1
      heartSize * 0.40, -heartSize * 0.82, // Control point 2
      heartSize * 0.44, -heartSize * 0.78, // End point
    );
    
    // Right upper lobe curve - twelfth curve segment
    path.cubicTo(
      heartSize * 0.48, -heartSize * 0.72, // Control point 1
      heartSize * 0.50, -heartSize * 0.65, // Control point 2
      heartSize * 0.50, -heartSize * 0.58, // End point
    );
    
    // Right lower lobe curve - thirteenth curve segment
    path.cubicTo(
      heartSize * 0.50, -heartSize * 0.48, // Control point 1
      heartSize * 0.48, -heartSize * 0.38, // Control point 2
      heartSize * 0.45, -heartSize * 0.25, // End point
    );
    
    // Right side curve - fourteenth curve segment
    path.cubicTo(
      heartSize * 0.42, -heartSize * 0.12, // Control point 1
      heartSize * 0.38, heartSize * 0.0,  // Control point 2
      heartSize * 0.32, heartSize * 0.08, // End point
    );
    
    // Bottom right curve - fifteenth curve segment (completing the heart)
    path.cubicTo(
      heartSize * 0.25, heartSize * 0.18, // Control point 1
      heartSize * 0.15, heartSize * 0.28, // Control point 2
      0, heartSize * 0.35,                // Back to start
    );
    
    path.close();
    
    // Create romantic gradient with warm, soft colors
    // Use shimmer effect based on progress for romantic sparkle
    final shimmerOffset = sin(progress * 2 * pi * 3) * 0.3;
    final gradient = LinearGradient(
      begin: Alignment(-0.5 + shimmerOffset, -0.8),
      end: Alignment(0.5 - shimmerOffset, 0.8),
      colors: [
        paint.color,
        _brightenColor(paint.color, 0.2),
        paint.color,
        _brightenColor(paint.color, 0.15),
        paint.color.withOpacity(0.8),
        paint.color.withOpacity(0.6),
      ],
      stops: const [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
    );
    
    final gradientPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCenter(
          center: Offset.zero,
          width: heartSize * 2.5,
          height: heartSize * 2.5,
        ),
      )
      ..style = PaintingStyle.fill;
    
    // Draw romantic glow effect - warmer and more intense
    final glowPaint = Paint()
      ..color = paint.color.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    
    canvas.drawPath(path, glowPaint);
    
    // Draw outer romantic glow layer
    final outerGlowPaint = Paint()
      ..color = paint.color.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    
    canvas.drawPath(path, outerGlowPaint);
    
    // Draw main heart with romantic gradient
    canvas.drawPath(path, gradientPaint);
    
    // Add beautiful, soft highlights for romantic 3D effect
    final highlightPath = Path();
    
    // Left highlight - larger and softer
    highlightPath.moveTo(-heartSize * 0.12, -heartSize * 0.35);
    highlightPath.quadraticBezierTo(
      -heartSize * 0.28,
      -heartSize * 0.48,
      -heartSize * 0.18,
      -heartSize * 0.58,
    );
    highlightPath.quadraticBezierTo(
      -heartSize * 0.08,
      -heartSize * 0.52,
      -heartSize * 0.04,
      -heartSize * 0.42,
    );
    highlightPath.quadraticBezierTo(
      -heartSize * 0.08,
      -heartSize * 0.32,
      -heartSize * 0.12,
      -heartSize * 0.35,
    );
    
    // Right highlight - larger and softer
    highlightPath.moveTo(heartSize * 0.12, -heartSize * 0.35);
    highlightPath.quadraticBezierTo(
      heartSize * 0.28,
      -heartSize * 0.48,
      heartSize * 0.18,
      -heartSize * 0.58,
    );
    highlightPath.quadraticBezierTo(
      heartSize * 0.08,
      -heartSize * 0.52,
      heartSize * 0.04,
      -heartSize * 0.42,
    );
    highlightPath.quadraticBezierTo(
      heartSize * 0.08,
      -heartSize * 0.32,
      heartSize * 0.12,
      -heartSize * 0.35,
    );
    
    // Center highlight for extra romantic shimmer
    highlightPath.addOval(
      Rect.fromCenter(
        center: Offset(0, -heartSize * 0.5),
        width: heartSize * 0.15,
        height: heartSize * 0.12,
      ),
    );
    
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(highlightPath, highlightPaint);
    
    // Add shimmer sparkles around the heart
    final sparklePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    
    final sparklePositions = [
      Offset(-heartSize * 0.7, -heartSize * 0.3),
      Offset(heartSize * 0.7, -heartSize * 0.3),
      Offset(-heartSize * 0.5, heartSize * 0.1),
      Offset(heartSize * 0.5, heartSize * 0.1),
      Offset(0, -heartSize * 0.9),
    ];
    
    for (var i = 0; i < sparklePositions.length; i++) {
      final sparklePos = sparklePositions[i];
      final sparkleOpacity = (sin(progress * 2 * pi * 4 + i) + 1) / 2;
      final sparkleSize = 2.0 + sin(progress * 2 * pi * 3 + i) * 1.0;
      
      final sparkle = Paint()
        ..color = Colors.white.withOpacity(0.6 * sparkleOpacity)
        ..style = PaintingStyle.fill;
      
      // Draw sparkle as a small cross
      canvas.drawCircle(sparklePos, sparkleSize, sparkle);
      canvas.drawCircle(sparklePos, sparkleSize * 0.5, sparklePaint);
    }
    
    // Add subtle inner glow for depth
    final innerGlowPaint = Paint()
      ..color = paint.color.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    
    canvas.save();
    canvas.scale(0.88);
    canvas.drawPath(path, innerGlowPaint);
    canvas.restore();
    
    // Add soft, romantic outline
    final outlinePaint = Paint()
      ..color = paint.color.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    canvas.drawPath(path, outlinePaint);
    
    // Add inner outline for extra definition
    final innerOutlinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    
    canvas.save();
    canvas.scale(0.92);
    canvas.drawPath(path, innerOutlinePaint);
    canvas.restore();
    
    canvas.restore();
  }
  
  // Helper function to brighten colors for romantic shimmer effect
  Color _brightenColor(Color color, double amount) {
    return Color.fromARGB(
      color.alpha,
      (color.red + (255 - color.red) * amount).clamp(0, 255).toInt(),
      (color.green + (255 - color.green) * amount).clamp(0, 255).toInt(),
      (color.blue + (255 - color.blue) * amount).clamp(0, 255).toInt(),
    );
  }

  void _drawFlower(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final angle = (i * 2 * pi) / 5;
      final petalPath = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(
          center.dx + cos(angle) * size,
          center.dy + sin(angle) * size,
          center.dx + cos(angle + pi / 5) * size,
          center.dy + sin(angle + pi / 5) * size,
        );
      path.addPath(petalPath, Offset.zero);
    }
    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final angle = (i * 2 * pi) / 5 - pi / 2;
      final point = Offset(
        center.dx + cos(angle) * size,
        center.dy + sin(angle) * size,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawBalloon(Canvas canvas, Offset center, double size, Paint paint) {
    // Balloon body
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size,
        height: size * 1.2,
      ),
      paint,
    );

    // Balloon string
    final stringPaint = Paint()
      ..color = paint.color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(center.dx, center.dy + size * 0.6)
      ..quadraticBezierTo(
        center.dx + size * 0.2,
        center.dy + size,
        center.dx,
        center.dy + size * 1.2,
      );

    canvas.drawPath(path, stringPaint);
  }

  void _drawLantern(Canvas canvas, Offset center, double size, Paint paint) {
    // Save canvas state
    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Create glow effect
    final glowPaint = Paint()
      ..color = paint.color.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    // Draw glow
    canvas.drawCircle(Offset.zero, size * 0.8, glowPaint);

    // Draw lantern body
    final lanternPath = Path();

    // Top cap
    lanternPath.moveTo(-size * 0.2, -size * 0.5);
    lanternPath.lineTo(size * 0.2, -size * 0.5);

    // Main body - slightly curved sides
    lanternPath.quadraticBezierTo(
      size * 0.3,
      0,
      size * 0.2,
      size * 0.4,
    );
    lanternPath.lineTo(-size * 0.2, size * 0.4);
    lanternPath.quadraticBezierTo(
      -size * 0.3,
      0,
      -size * 0.2,
      -size * 0.5,
    );

    // Bottom tassel
    final tasselPath = Path()
      ..moveTo(-size * 0.1, size * 0.4)
      ..lineTo(0, size * 0.6)
      ..lineTo(size * 0.1, size * 0.4);

    // Draw with slight gradient for 3D effect
    final gradient = RadialGradient(
      center: const Alignment(0.2, -0.2),
      radius: 0.8,
      colors: [
        paint.color,
        paint.color.withOpacity(0.7),
      ],
    );

    final lanternPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: Offset.zero, radius: size),
      )
      ..style = PaintingStyle.fill;

    canvas.drawPath(lanternPath, lanternPaint);
    canvas.drawPath(tasselPath, paint);

    // Add decorative lines
    final linePaint = Paint()
      ..color = paint.color.withOpacity(0.8)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Horizontal decorative lines
    for (var i = 1; i < 3; i++) {
      final y = -size * 0.3 + (i * size * 0.2);
      canvas.drawLine(
        Offset(-size * 0.2, y),
        Offset(size * 0.2, y),
        linePaint,
      );
    }

    // Restore canvas state
    canvas.restore();
  }

  void _drawMapleLeaf(
      Canvas canvas, Offset center, double size, double angle, Paint paint) {
    canvas.save();

    // Move canvas origin to center and rotate by given angle (in radians)
    canvas.translate(center.dx, center.dy);
    // final angle = Random().nextDouble(); // Random rotation in radians
    canvas.rotate(angle);

    final Path path = Path();
    final double s = size;

    // Define the leaf shape relative to the rotated coordinate system
    path.moveTo(0, s * 0.8);
    path.quadraticBezierTo(-s * 0.4, s * 0.4, -s * 0.5, s * 0.1);
    path.quadraticBezierTo(-s * 0.7, 0, -s * 0.4, -s * 0.1);
    path.quadraticBezierTo(-s * 0.7, -s * 0.6, -s * 0.2, -s * 0.6);
    path.quadraticBezierTo(0, -s * 1.2, s * 0.2, -s * 0.6);
    path.quadraticBezierTo(s * 0.7, -s * 0.6, s * 0.4, -s * 0.1);
    path.quadraticBezierTo(s * 0.7, 0, s * 0.5, s * 0.1);
    path.quadraticBezierTo(s * 0.4, s * 0.4, 0, s * 0.8);
    path.close();

    // Draw the leaf
    canvas.drawPath(path, paint);

    // Optional: draw the stem
    final Paint stemPaint = Paint()
      ..color = paint.color
      ..strokeWidth = size * 0.05
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, s * 0.8), Offset(0, s * 1.2), stemPaint);

    // Restore canvas state (so next leaf is not affected by rotation)
    canvas.restore();
  }

  void _drawSnowflake(
      Canvas canvas, Offset center, double size, double angle, Paint paint,
      {SnowflakeType snowflakeType = SnowflakeType.classic}) {
    switch (snowflakeType) {
      case SnowflakeType.classic:
        _drawClassicSnowflake(canvas, center, size, angle, paint);
        break;
      case SnowflakeType.star:
        _drawStarSnowflake(canvas, center, size, angle, paint);
        break;
      case SnowflakeType.hexagonal:
        _drawHexagonalSnowflake(canvas, center, size, angle, paint);
        break;
    }
  }

  void _drawClassicSnowflake(
      Canvas canvas, Offset center, double size, double angle, Paint paint,
      {int branches = 6, int depth = 3}) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final double radius = size / 2;
    final double angleStep = (2 * pi) / branches;

    // Draw beautiful hexagonal center with inner detail
    final hexRadius = radius * 0.12;
    final hexPath = Path();
    for (int i = 0; i < 6; i++) {
      final double hexAngle = i * pi / 3;
      final double x = cos(hexAngle) * hexRadius;
      final double y = sin(hexAngle) * hexRadius;
      if (i == 0) {
        hexPath.moveTo(x, y);
      } else {
        hexPath.lineTo(x, y);
      }
    }
    hexPath.close();
    
    // Draw center hexagon with gradient effect
    final centerPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.fill;
    canvas.drawPath(hexPath, centerPaint);
    
    // Inner hexagon for depth
    final innerHexPath = Path();
    final innerHexRadius = hexRadius * 0.6;
    for (int i = 0; i < 6; i++) {
      final double hexAngle = i * pi / 3;
      final double x = cos(hexAngle) * innerHexRadius;
      final double y = sin(hexAngle) * innerHexRadius;
      if (i == 0) {
        innerHexPath.moveTo(x, y);
      } else {
        innerHexPath.lineTo(x, y);
      }
    }
    innerHexPath.close();
    final innerPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawPath(innerHexPath, innerPaint);

    // Draw each arm with enhanced recursive branches
    for (int i = 0; i < branches; i++) {
      canvas.save();
      canvas.rotate(i * angleStep);
      _drawEnhancedFlakeBranch(canvas, radius * 0.85, paint, depth, hexRadius);
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawStarSnowflake(
      Canvas canvas, Offset center, double size, double angle, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    // Create beautiful plate-style snowflake with lace-like circular patterns
    final double radius = size / 2;
    final int segments = 12; // More segments for smoother circular pattern
    final double angleStep = (2 * pi) / segments;

    // Draw beautiful circular center with intricate patterns
    final centerRadius = radius * 0.16;
    final centerPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, centerRadius, centerPaint);
    
    // Inner circle for depth
    final innerPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, centerRadius * 0.6, innerPaint);
    
    // Decorative rings around center
    final ringPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset.zero, centerRadius * 1.2, ringPaint);
    canvas.drawCircle(Offset.zero, centerRadius * 1.4, ringPaint);

    // Create beautiful plate-style snowflake with lace-like patterns
    final mainPatternPaint = Paint()
      ..color = paint.color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final delicatePatternPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.8)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final finePatternPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.65)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final ultraFinePaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.5)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw radial patterns creating a lace-like plate effect
    for (int i = 0; i < segments; i++) {
      final double currentAngle = i * angleStep;
      
      canvas.save();
      canvas.rotate(currentAngle);
      
      // Main radial pattern - elegant curved lines
      final List<Map<String, dynamic>> radialPatterns = [
        {'radius': 0.25, 'width': 0.08, 'style': 0},
        {'radius': 0.40, 'width': 0.06, 'style': 1},
        {'radius': 0.55, 'width': 0.05, 'style': 2},
        {'radius': 0.70, 'width': 0.04, 'style': 3},
        {'radius': 0.85, 'width': 0.03, 'style': 3},
      ];
      
      for (final pattern in radialPatterns) {
        final double patternRadius = radius * (pattern['radius'] as double);
        final double patternWidth = radius * (pattern['width'] as double);
        final int patternStyle = pattern['style'] as int;
        
        Paint currentPaint;
        switch (patternStyle) {
          case 0:
            currentPaint = mainPatternPaint;
            break;
          case 1:
            currentPaint = delicatePatternPaint;
            break;
          case 2:
            currentPaint = finePatternPaint;
            break;
          default:
            currentPaint = ultraFinePaint;
        }
        
        // Create elegant curved radial lines
        final path = Path();
        path.moveTo(centerRadius * 1.5, 0);
        
        // Create a beautiful curve
        final controlX = patternRadius * 0.3;
        final controlY = -patternRadius * 0.4;
        final endX = patternRadius;
        final endY = -patternRadius * 0.2;
        
        path.quadraticBezierTo(controlX, controlY, endX, endY);
        canvas.drawPath(path, currentPaint);
        
        // Add mirror curve on the other side
        final mirrorPath = Path();
        mirrorPath.moveTo(centerRadius * 1.5, 0);
        mirrorPath.quadraticBezierTo(-controlX, controlY, -endX, endY);
        canvas.drawPath(mirrorPath, currentPaint);
        
        // Add decorative elements at pattern points
        if (patternStyle == 0 || patternStyle == 1) {
          final decorPaint = Paint()
            ..color = paint.color.withOpacity(paint.color.opacity * 0.4)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(Offset(endX, endY), patternWidth * 0.3, decorPaint);
          canvas.drawCircle(Offset(-endX, endY), patternWidth * 0.3, decorPaint);
        }
      }
      
      // Add intricate connecting patterns between radials
      if (i % 2 == 0) {
        final List<double> connectionRadii = [0.32, 0.48, 0.64, 0.78];
        for (final connRadius in connectionRadii) {
          final double connX = cos(angleStep / 2) * radius * connRadius;
          final double connY = sin(angleStep / 2) * radius * connRadius;
          
          final connPath = Path();
          connPath.moveTo(centerRadius * 1.3, 0);
          connPath.quadraticBezierTo(
            connX * 0.5,
            connY * 0.5,
            connX,
            connY,
          );
          canvas.drawPath(connPath, finePatternPaint);
        }
      }
      
      canvas.restore();
    }

    // Add beautiful circular decorative rings
    final List<double> ringRadii = [0.30, 0.50, 0.68, 0.82];
    for (final ringRadius in ringRadii) {
      final ringPaint = Paint()
        ..color = paint.color.withOpacity(paint.color.opacity * 0.25)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(Offset.zero, radius * ringRadius, ringPaint);
    }

    // Add delicate dot patterns for texture
    final dotPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.4)
      ..style = PaintingStyle.fill;
    
    final List<double> dotRadii = [0.35, 0.52, 0.70];
    for (final dotRadius in dotRadii) {
      for (int i = 0; i < segments * 2; i++) {
        final double dotAngle = i * pi / (segments);
        final double dotX = cos(dotAngle) * radius * dotRadius;
        final double dotY = sin(dotAngle) * radius * dotRadius;
        canvas.drawCircle(Offset(dotX, dotY), radius * 0.006, dotPaint);
      }
    }

    // Add outer edge decorative elements
    final outerDecorPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.6)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    for (int i = 0; i < segments; i++) {
      final double outerAngle = i * angleStep;
      final double outerX = cos(outerAngle) * radius * 0.92;
      final double outerY = sin(outerAngle) * radius * 0.92;
      
      canvas.save();
      canvas.translate(outerX, outerY);
      canvas.rotate(outerAngle + pi / 2);
      
      // Delicate outer decorations
      for (final dir in [-1, 1]) {
        canvas.save();
        canvas.rotate(dir * pi / 6);
        final outerPath = Path();
        outerPath.moveTo(0, 0);
        outerPath.quadraticBezierTo(
          dir * radius * 0.03,
          -radius * 0.04,
          0,
          -radius * 0.06,
        );
        canvas.drawPath(outerPath, outerDecorPaint);
        canvas.restore();
      }
      
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawHexagonalSnowflake(
      Canvas canvas, Offset center, double size, double angle, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final int branches = 6;
    final double angleStep = (2 * pi) / branches;
    final double radius = size / 2;

    // Draw beautiful multi-layered hexagonal center
    final hexRadius = radius * 0.18;
    final hexPath = Path();
    for (int i = 0; i < 6; i++) {
      final double currentAngle = i * pi / 3;
      final double x = cos(currentAngle) * hexRadius;
      final double y = sin(currentAngle) * hexRadius;
      
      if (i == 0) {
        hexPath.moveTo(x, y);
      } else {
        hexPath.lineTo(x, y);
      }
    }
    hexPath.close();
    
    // Outer hexagon
    final centerPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.fill;
    canvas.drawPath(hexPath, centerPaint);
    
    // Middle hexagon for depth
    final midHexPath = Path();
    final midHexRadius = hexRadius * 0.7;
    for (int i = 0; i < 6; i++) {
      final double currentAngle = i * pi / 3;
      final double x = cos(currentAngle) * midHexRadius;
      final double y = sin(currentAngle) * midHexRadius;
      if (i == 0) {
        midHexPath.moveTo(x, y);
      } else {
        midHexPath.lineTo(x, y);
      }
    }
    midHexPath.close();
    final midPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawPath(midHexPath, midPaint);
    
    // Inner hexagon
    final innerHexPath = Path();
    final innerHexRadius = hexRadius * 0.4;
    for (int i = 0; i < 6; i++) {
      final double currentAngle = i * pi / 3;
      final double x = cos(currentAngle) * innerHexRadius;
      final double y = sin(currentAngle) * innerHexRadius;
      if (i == 0) {
        innerHexPath.moveTo(x, y);
      } else {
        innerHexPath.lineTo(x, y);
      }
    }
    innerHexPath.close();
    canvas.drawPath(innerHexPath, centerPaint);

    // Draw main branches with intricate detailed side branches
    final mainBranchPaint = Paint()
      ..color = paint.color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final sideBranchPaint = Paint()
      ..color = paint.color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    final thinBranchPaint = Paint()
      ..color = paint.color.withOpacity(paint.color.opacity * 0.8)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    for (int i = 0; i < branches; i++) {
      final double currentAngle = i * angleStep;
      final double branchLength = radius * 0.75;
      
      canvas.save();
      canvas.rotate(currentAngle);
      
      // Main branch with tapered effect
      canvas.drawLine(Offset(0, -hexRadius), Offset(0, -branchLength), mainBranchPaint);
      
      // Primary side branches at strategic positions
      final List<Map<String, double>> sideBranches = [
        {'pos': 0.25, 'length': 0.35, 'angle': pi / 3},
        {'pos': 0.45, 'length': 0.28, 'angle': pi / 3.5},
        {'pos': 0.65, 'length': 0.22, 'angle': pi / 4},
        {'pos': 0.85, 'length': 0.15, 'angle': pi / 5},
      ];
      
      for (final branch in sideBranches) {
        final double yPos = -hexRadius - branchLength * branch['pos']!;
        final double sideLength = branchLength * branch['length']!;
        final double sideAngle = branch['angle']!;
        
        // Left side branch
        canvas.save();
        canvas.translate(0, yPos);
        canvas.rotate(-sideAngle);
        canvas.drawLine(Offset.zero, Offset(0, -sideLength), sideBranchPaint);
        
        // Secondary branches on left side
        final List<double> secondaryPositions = [0.4, 0.7];
        for (final secPos in secondaryPositions) {
          canvas.save();
          canvas.translate(0, -sideLength * secPos);
          for (final dir in [-1, 1]) {
            canvas.save();
            canvas.rotate(dir * pi / 4);
            canvas.drawLine(Offset.zero, Offset(0, -sideLength * 0.3), thinBranchPaint);
            canvas.restore();
          }
          canvas.restore();
        }
        canvas.restore();
        
        // Right side branch
        canvas.save();
        canvas.translate(0, yPos);
        canvas.rotate(sideAngle);
        canvas.drawLine(Offset.zero, Offset(0, -sideLength), sideBranchPaint);
        
        // Secondary branches on right side
        for (final secPos in secondaryPositions) {
          canvas.save();
          canvas.translate(0, -sideLength * secPos);
          for (final dir in [-1, 1]) {
            canvas.save();
            canvas.rotate(dir * pi / 4);
            canvas.drawLine(Offset.zero, Offset(0, -sideLength * 0.3), thinBranchPaint);
            canvas.restore();
          }
          canvas.restore();
        }
        canvas.restore();
      }
      
      // Elegant end branches with decorative elements
      canvas.save();
      canvas.translate(0, -branchLength);
      
      // Main end branches
      for (final direction in [-1, 1]) {
        canvas.save();
        canvas.rotate(direction * pi / 4);
        final endLength = branchLength * 0.18;
        canvas.drawLine(Offset.zero, Offset(0, -endLength), sideBranchPaint);
        
        // Tiny decorative branches at end
        canvas.save();
        canvas.translate(0, -endLength);
        for (final dir in [-1, 1]) {
          canvas.save();
          canvas.rotate(dir * pi / 3);
          canvas.drawLine(Offset.zero, Offset(0, -endLength * 0.5), thinBranchPaint);
          canvas.restore();
        }
        canvas.restore();
        
        canvas.restore();
      }
      
      // Decorative circle at branch end
      final decorPaint = Paint()
        ..color = paint.color.withOpacity(paint.color.opacity * 0.6)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset.zero, radius * 0.015, decorPaint);
      
      canvas.restore();
      
      // Add small decorative dots along main branch
      for (final pos in [0.3, 0.6]) {
        final double dotY = -hexRadius - branchLength * pos;
        final dotPaint = Paint()
          ..color = paint.color.withOpacity(paint.color.opacity * 0.4)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(0, dotY), radius * 0.01, dotPaint);
      }
      
      canvas.restore();
    }

    canvas.restore();
  }

// Enhanced recursive helper to draw a single arm with beautiful fractal branches
  void _drawEnhancedFlakeBranch(Canvas canvas, double length, Paint paint, int depth, double startOffset) {
    if (depth == 0) return;

    // Draw main line with varying thickness
    final mainPaint = Paint()
      ..color = paint.color
      ..strokeWidth = depth == 3 ? 1.8 : (depth == 2 ? 1.3 : 0.9)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawLine(Offset(0, -startOffset), Offset(0, -length), mainPaint);

    // Position at intervals along the main branch to draw smaller arms
    final int segments = depth == 3 ? 4 : 3;
    for (int i = 1; i <= segments; i++) {
      final double y = -startOffset - length * (i / (segments + 1));
      final double side = length * (depth == 3 ? 0.45 : 0.4);
      final double branchAngle = depth == 3 ? pi / 5.5 : pi / 6;

      // Left and right side arms with varied angles
      for (final direction in [-1, 1]) {
        canvas.save();
        canvas.translate(0, y);
        canvas.rotate(direction * branchAngle);
        _drawEnhancedFlakeBranch(canvas, side, paint, depth - 1, 0);
        canvas.restore();
      }
      
      // Add tiny decorative branches for depth 3
      if (depth == 3 && i == segments) {
        final thinPaint = Paint()
          ..color = paint.color.withOpacity(paint.color.opacity * 0.7)
          ..strokeWidth = 0.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        
        for (final direction in [-1, 1]) {
          canvas.save();
          canvas.translate(0, y);
          canvas.rotate(direction * pi / 3);
          canvas.drawLine(Offset.zero, Offset(0, -side * 0.3), thinPaint);
          canvas.restore();
        }
      }
    }
    
    // Add decorative element at branch end for top-level branches
    if (depth == 3) {
      final decorPaint = Paint()
        ..color = paint.color.withOpacity(paint.color.opacity * 0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(0, -length), length * 0.03, decorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EffectPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.effectType != effectType;
  }
}

/// Cache of recorded effect particles.
///
/// The painter is re-created every frame, so this must be static. Entries are
/// bounded: one picture per (kind, colour, whole-pixel size). Animated sprites
/// ([timeBuckets] > 1) replace their picture when the time bucket changes, so
/// at most one bucket per sprite is alive.
@visibleForTesting
class EffectSpriteCache {
  static final Map<(Object, int, int), _SpriteEntry> _entries = {};

  /// Number of picture recordings since start-up. Used by tests to assert the
  /// steady state does no re-recording.
  static int recordCount = 0;

  static int get length => _entries.length;

  static void clear() {
    _entries.clear();
    recordCount = 0;
  }

  static ui.Picture get({
    required Object kind,
    required Color color,
    required int sizePx,
    required int bucket,
    required int timeBuckets,
    required void Function(Canvas, Paint, double, double) record,
  }) {
    final key = (kind, color.value, sizePx);
    final existing = _entries[key];
    if (existing != null && existing.bucket == bucket) return existing.picture;
    // The replaced picture is left to the GC: the layer tree of the frame in
    // flight may still reference it.

    final recorder = ui.PictureRecorder();
    record(
      Canvas(recorder),
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
      sizePx.toDouble(),
      timeBuckets <= 1 ? 0 : bucket / timeBuckets,
    );
    recordCount++;
    final picture = recorder.endRecording();
    _entries[key] = _SpriteEntry(bucket, picture);
    return picture;
  }
}

class _SpriteEntry {
  final int bucket;
  final ui.Picture picture;
  _SpriteEntry(this.bucket, this.picture);
}
