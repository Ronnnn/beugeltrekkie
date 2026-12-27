import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/animation.dart';

import '../../app/theme.dart';
import '../../domain/celebration_plan.dart';
import '../../ui/art.dart';
import '../../ui/mascot.dart';
import 'scenes/confetti_scene.dart';
import 'scenes/disco_scene.dart';
import 'scenes/emoji_rain_scene.dart';
import 'scenes/fairy_scene.dart';
import 'scenes/fireworks_scene.dart';
import 'scenes/rocket_scene.dart';
import 'scenes/toothpaste_scene.dart';
import 'scenes/ufo_scene.dart';

/// A full-screen celebration.
///
/// A scene is a pure function of time: it keeps no state between frames, so
/// every moment can be painted, tested and frozen on its own.
abstract class PartyScene {
  const PartyScene();

  factory PartyScene.of(Party party) => switch (party) {
    Party.confetti => const ConfettiScene(),
    Party.rocket => const RocketScene(),
    Party.disco => const DiscoScene(),
    Party.fireworks => const FireworksScene(),
    Party.emojiRain => const EmojiRainScene(),
    Party.ufo => const UfoScene(),
    Party.toothpaste => const ToothpasteScene(),
    Party.fairy => const FairyScene(),
  };

  List<Color> get sky => const [AppColors.space, AppColors.spaceLight];

  void paint(PartyFrame frame);
}

/// Everything a scene needs to paint one moment.
class PartyFrame {
  PartyFrame(this.canvas, this.size, this.t, this.sprites, {this.outfit = 0});

  final Canvas canvas;
  final Size size;

  /// Seconds since the party started.
  final double t;
  final Sprites sprites;
  final int outfit;

  double get width => size.width;
  double get height => size.height;

  /// Scenes happen above this line, the texts are below it.
  double get floor => size.height * 0.56;

  /// Reference size for the mascot and big props.
  double get unit => min(size.width, size.height * 0.5);

  /// Paints something that disappears behind the hill instead of flying
  /// through the texts on it.
  void aboveGround(VoidCallback paint) {
    canvas
      ..save()
      ..clipPath(
        Path()
          ..moveTo(0, -height)
          ..lineTo(width, -height)
          ..lineTo(width, floor + 14)
          ..quadraticBezierTo(width / 2, floor - 22, 0, floor + 14)
          ..close(),
      );
    paint();
    canvas.restore();
  }

  void sprite(
    String name,
    Offset center,
    double width, {
    double angle = 0,
    double scaleX = 1,
    double opacity = 1,
  }) => sprites.draw(
    canvas,
    name,
    center,
    width,
    angle: angle,
    scaleX: scaleX,
    opacity: opacity,
  );

  /// Paints Knars standing at [feet].
  void knars(
    Offset feet, {
    double scale = 1,
    double angle = 0,
    double squash = 0,
    bool mirrored = false,
    MascotMood mood = MascotMood.happy,
  }) {
    final width = unit * 0.5 * scale;
    canvas
      ..save()
      ..translate(feet.dx, feet.dy)
      ..rotate(angle)
      ..scale((mirrored ? -1 : 1) * (1 + squash), 1 - squash)
      ..translate(-width / 2, -width * 0.88);
    MascotPainter(
      art: sprites.art,
      ambient: AlwaysStoppedAnimation(t / 3 % 1),
      brace: const AlwaysStoppedAnimation(1),
      mood: mood,
      outfit: outfit,
    ).paint(canvas, Size.square(width));
    canvas.restore();
  }
}

/// Small drawings turned into textures, so that a hundred of them can fly
/// around without slowing down the phone.
class Sprites {
  Sprites(this.art);

  static const _pixels = 192.0;

  final Art art;
  final _images = <String, ui.Image>{};

  void draw(
    Canvas canvas,
    String name,
    Offset center,
    double width, {
    double angle = 0,
    double scaleX = 1,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    if (width > 90 && opacity >= 1) {
      art.sprite(canvas, name, center, width, angle: angle, scaleX: scaleX);
      return;
    }
    final image = _images[name] ??= _render(name);
    final height = width * image.height / image.width;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..scale(scaleX, 1)
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, opacity.clamp(0, 1)),
      )
      ..restore();
  }

  ui.Image _render(String name) {
    final size = art.sizeOf(name);
    final height = _pixels / size.aspectRatio;
    final recorder = ui.PictureRecorder();
    art.paint(Canvas(recorder), name, Rect.fromLTWH(0, 0, _pixels, height));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_pixels.round(), height.round());
    picture.dispose();
    return image;
  }

  void dispose() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }
}

/// A repeatable random number from 0 to 1 for particle [index].
double chance(int index, [int salt = 0]) {
  final value = sin(index * 127.1 + salt * 311.7 + 17.3) * 43758.5453;
  return value - value.floorToDouble();
}

/// Progress from 0 to 1 between two moments, optionally eased.
double during(
  double t,
  double from,
  double to, [
  Curve curve = Curves.linear,
]) => curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

/// Height above the ground of something that is dropped from [height] and
/// bounces with less and less energy.
double bounceHeight(double time, double height, {double gravity = 1500}) {
  if (time < 0) return height;
  var fall = sqrt(2 * height / gravity);
  if (time < fall) return height - gravity * time * time / 2;
  var left = time - fall;
  var speed = gravity * fall;
  for (var i = 0; i < 5; i++) {
    speed *= 0.55;
    fall = 2 * speed / gravity;
    if (left < fall) return speed * left - gravity * left * left / 2;
    left -= fall;
  }
  return 0;
}
