import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merrymakin/commons/themes/pro_themes.dart';
import 'package:merrymakin/commons/widgets/pro_theme_effects.dart';

/// Performance guard for background effects.
///
/// Effects must be recorded once and replayed (see docs/EFFECTS_PERFORMANCE.md).
/// These tests fail if an effect starts re-recording its particles every frame.
void main() {
  const size = Size(400, 800);

  EffectPainter painterFor(ProEffectType type, double progress, List<EffectItem> items) =>
      EffectPainter(
        themeType: ProThemeType.classic,
        effectType: type,
        progress: progress,
        effects: items,
      );

  List<EffectItem> items(ProEffectType type) => List.generate(
        15,
        (i) => EffectItem(
          position: Offset(i * 20.0, i * 40.0),
          size: 10.0 + i,
          speed: 5,
          rotationSpeed: 5,
          snowflakeType:
              type == ProEffectType.snowflake ? SnowflakeType.values[i % 3] : null,
        ),
      );

  void paintOnce(EffectPainter p) {
    final recorder = ui.PictureRecorder();
    p.paint(Canvas(recorder), size);
    recorder.endRecording();
  }

  for (final type in ProEffectType.values.where((t) => t != ProEffectType.none)) {
    test('$type: steady-state frames do not re-record particles', () {
      EffectSpriteCache.clear();
      final list = items(type);

      paintOnce(painterFor(type, 0.0001, list)); // warm-up
      final recordedAfterWarmup = EffectSpriteCache.recordCount;
      expect(recordedAfterWarmup, greaterThan(0));

      // 120 more frames within the same animation bucket (hearts' bucket is
      // 1/120 of the 300s cycle; stay well inside it).
      for (var f = 1; f <= 120; f++) {
        paintOnce(painterFor(type, 0.0001 + f * 1e-6, list));
      }
      expect(EffectSpriteCache.recordCount, recordedAfterWarmup,
          reason: '$type re-recorded sprites on steady-state frames');
    });
  }

  test('cache stays bounded', () {
    EffectSpriteCache.clear();
    for (final type in ProEffectType.values.where((t) => t != ProEffectType.none)) {
      for (var f = 0; f < 50; f++) {
        paintOnce(painterFor(type, f / 50, items(type)));
      }
    }
    expect(EffectSpriteCache.length, lessThan(300));
  });
}
