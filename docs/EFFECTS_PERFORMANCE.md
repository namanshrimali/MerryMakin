# Background effects: performance rules

Effects (snowflakes, hearts, sakura, ...) in `lib/commons/widgets/pro_theme_effects.dart`
run on every frame over the whole page. On Flutter web (CanvasKit) each canvas call
crosses JS -> wasm, so drawing a detailed shape per particle per frame is very
expensive (a recursive snowflake took ~57% of frame time before this was fixed).

## The contract

1. **Never draw directly inside the `EffectPainter.paint` loop.** Every particle goes
   through `_blit(...)`. It records the particle once into a `ui.Picture`
   (`EffectSpriteCache`) and replays it with `translate / rotate / scale`.
2. **Per-frame motion = transform only.** Position, rotation, flip (`scaleY`),
   pulse (`uniformScale`). If the look itself changes, see 3.
3. **Looks that animate** (shimmer, sparkle) must declare `timeBuckets`. The picture
   is re-recorded only when the bucket changes (hearts: every ~2.5s), never per frame.
4. **Anything expensive** (`MaskFilter.blur`, shaders, gradients, `saveLayer`, deep
   recursion) belongs inside `record:` only. It runs once per
   (kind, colour, pixel size, bucket).
5. **No per-frame allocation** of `Paint`, `Path`, `Shader` or lists in `paint`.
6. Keep the effect layer inside its `RepaintBoundary`, and keep the controller stopped
   when `effectType == none` (see `_syncEffects`).

## Adding an effect

1. Add the value to `ProEffectType` (the exhaustive `switch` in `paint` will not
   compile until you handle it, and so will `displayName`).
2. Write `_drawMyThing(Canvas, Offset center, double size, Paint paint)` centred on
   the origin, un-rotated.
3. Add a `case` that calls `_blit(...)`.
4. Run `flutter test test/commons/widgets/pro_theme_effects_test.dart`. It runs every
   effect type and fails if steady-state frames re-record sprites.

## Checking on web

`flutter run -d chrome --profile`, DevTools -> Performance. With an effect on, the
frame should be dominated by `drawPicture` / raster, not `EffectPainter.paint`.
Building with `--wasm` (if plugins allow) improves it further.
