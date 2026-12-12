import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:merrymakin/commons/models/rsvp.dart';
import 'package:merrymakin/commons/themes/pro_themes.dart';

/// Types of celebration animations available
enum CelebrationType {
  confetti,
  shimmer,
  fireworkEmoji,
  balloonEmoji,
  none,
  // Future: emojiRain, particles, etc.
}

/// Vertical position for confetti controllers
enum ConfettiVerticalPosition {
  top,
  center,
  bottom,
}

/// Configuration for celebration animations based on RSVP status
class CelebrationConfig {
  final CelebrationType type;
  final Duration duration;
  final List<Color> colors;
  final double blastDirection;
  final double emissionFrequency;
  final int numberOfParticles;
  final double gravity;
  final double minBlastForce;
  final double maxBlastForce;
  final ConfettiVerticalPosition verticalPosition;

  /// Air resistance for confetti pieces (higher = slows faster, floats more)
  final double particleDrag;

  /// How far cannons are pulled in from the screen edges (0 = at the edges,
  /// 1 = all at the center). Applies when there are 2+ controllers.
  final double horizontalInset;

  /// Explicit vertical origin of the cannons in alignment units
  /// (-1 = top, 0 = middle, 1 = bottom). Overrides [verticalPosition] when set.
  final double? originY;

  /// Size range of each confetti piece
  final Size minParticleSize;
  final Size maxParticleSize;

  /// Number of controllers to create for fuller effect
  final int numberOfControllers;

  /// Spread angle in radians for creating a cone effect
  /// Larger values create wider spread
  final double spreadAngle;

  /// List of emojis to use for firework emoji effect
  final List<String> emojis;

  const CelebrationConfig({
    required this.type,
    required this.duration,
    required this.colors,
    this.blastDirection = 0,
    this.emissionFrequency = 0.05,
    this.numberOfParticles = 50,
    this.gravity = 0.01,
    this.minBlastForce = 0.05,
    this.maxBlastForce = 0.12,
    this.verticalPosition = ConfettiVerticalPosition.center,
    this.particleDrag = 0.05,
    this.horizontalInset = 0.0,
    this.originY,
    this.minParticleSize = const Size(20, 10),
    this.maxParticleSize = const Size(30, 15),
    this.numberOfControllers = 3,
    this.spreadAngle = 0.0,
    this.emojis = const [],
  });

  /// Compare two configs by value (not instance)
  bool isEqual(CelebrationConfig other) {
    return type == other.type &&
        duration == other.duration &&
        blastDirection == other.blastDirection &&
        emissionFrequency == other.emissionFrequency &&
        numberOfParticles == other.numberOfParticles &&
        gravity == other.gravity &&
        minBlastForce == other.minBlastForce &&
        maxBlastForce == other.maxBlastForce &&
        verticalPosition == other.verticalPosition &&
        particleDrag == other.particleDrag &&
        horizontalInset == other.horizontalInset &&
        originY == other.originY &&
        minParticleSize == other.minParticleSize &&
        maxParticleSize == other.maxParticleSize &&
        numberOfControllers == other.numberOfControllers &&
        spreadAngle == other.spreadAngle &&
        colors.length == other.colors.length &&
        colors.every((color) => other.colors.contains(color)) &&
        emojis.length == other.emojis.length &&
        emojis.every((emoji) => other.emojis.contains(emoji));
  }

  /// Get celebration configuration based on RSVP status and theme
  static CelebrationConfig forRsvpStatus(
    RSVPStatus status,
    ProThemeType themeType,
  ) {
    final theme = ProThemes.themes[themeType]?.theme;
    final primaryColor = theme?.colorScheme.primary ?? Colors.blue;
    final secondaryColor = theme?.colorScheme.secondary ?? Colors.blue.shade700;
    final tertiaryColor = theme?.colorScheme.tertiary ?? Colors.blue.shade50;

    switch (status) {
      case RSVPStatus.GOING:
        // 2 confetti controllers at bottom edges, both popping towards the center of the screen with enough force to get to middle to top of screen
        // The ConfettiEffect._getBlastDirectionForIndex method handles edge-to-center convergence:
        //   - Left edge (index 0) shoots up-right at -π/4 radians (-45°) toward center
        //   - Right edge (index 1) shoots up-left at -3π/4 radians (-135°) toward center
        return CelebrationConfig(
          type: CelebrationType.confetti,
          // One short, crisp burst from each bottom corner (like a party popper)
          duration: const Duration(milliseconds: 250),
          // Brand-led palette: theme colors dominate, one warm gold accent
          colors: [
            primaryColor,
            secondaryColor,
            tertiaryColor,
            primaryColor.withOpacity(0.7),
            const Color(0xFFFFC857),
            Colors.white,
          ],
          blastDirection: -math.pi / 2,
          emissionFrequency: 0.04, // a handful of emissions, not a stream
          numberOfParticles: 8, // ~16-20 pieces per cannon
          gravity: 0.25, // gentle fall
          minBlastForce: 35,
          maxBlastForce: 75,
          particleDrag: 0.07, // slows quickly, then floats down
          horizontalInset: 0.45, // cannons sit at x = ±0.55, not the corners
          originY: 0.35, // lower-middle of the screen, not the bottom edge
          minParticleSize: const Size(6, 4),
          maxParticleSize: const Size(11, 7),
          verticalPosition: ConfettiVerticalPosition.bottom,
          numberOfControllers: 2,
          spreadAngle: math.pi,
        );

      case RSVPStatus.MAYBE:
        // Subtle shimmer effect (can be extended later)
        return CelebrationConfig(
          type: CelebrationType.shimmer,
          duration: const Duration(seconds: 1),
          colors: [
            primaryColor.withOpacity(0.6),
            secondaryColor.withOpacity(0.4),
          ],
          emissionFrequency: 0.1,
          numberOfParticles: 20,
          gravity: 0.05,
          minBlastForce: 0.02,
          maxBlastForce: 0.04,
        );

      case RSVPStatus.NOT_GOING:
      case RSVPStatus.UNDECIDED:
        // No animation
        return CelebrationConfig(
          type: CelebrationType.none,
          duration: Duration.zero,
          colors: [],
        );
    }
  }
}
