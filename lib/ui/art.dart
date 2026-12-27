import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// All SVG drawings from `assets/svg`, decoded once when the app starts.
///
/// Having them in memory means every drawing is there from the first frame,
/// and painters can use the same art as widgets.
class Art {
  Art._(this._pictures);

  static const _root = 'assets/svg/';

  static Future<Art> load(AssetBundle bundle) async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final paths = manifest.listAssets().where((p) => p.startsWith(_root));
    final pictures = await Future.wait([
      for (final path in paths)
        vg.loadPicture(
          AssetBytesLoader(path, assetBundle: bundle),
          null,
          clipViewbox: false,
        ),
    ]);
    return Art._({
      for (final (index, path) in paths.indexed)
        path.substring(_root.length, path.length - '.svg'.length):
            pictures[index],
    });
  }

  final Map<String, PictureInfo> _pictures;

  Size sizeOf(String name) => _picture(name).size;

  bool has(String name) => _pictures.containsKey(name);

  /// Paints a drawing so that it fits [rect] without distortion.
  void paint(Canvas canvas, String name, Rect rect) {
    final picture = _picture(name);
    final fitted = applyBoxFit(BoxFit.contain, picture.size, rect.size);
    final target = Alignment.center.inscribe(fitted.destination, rect);
    canvas
      ..save()
      ..translate(target.left, target.top)
      ..scale(target.width / picture.size.width)
      ..drawPicture(picture.picture)
      ..restore();
  }

  /// Paints a drawing around [center], for things that fly around.
  void sprite(
    Canvas canvas,
    String name,
    Offset center,
    double width, {
    double angle = 0,
    double scaleX = 1,
  }) {
    final picture = _picture(name);
    final scale = width / picture.size.width;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..scale(scale * scaleX, scale)
      ..translate(-picture.size.width / 2, -picture.size.height / 2)
      ..drawPicture(picture.picture)
      ..restore();
  }

  PictureInfo _picture(String name) =>
      _pictures[name] ?? (throw ArgumentError('No drawing called $name'));
}

/// Filled in by `main` before the first frame.
final artProvider = Provider<Art>((ref) => throw UnimplementedError());

/// One drawing as a widget. Decorative unless it has a [label].
class SvgArt extends ConsumerWidget {
  const SvgArt(this.name, {super.key, this.width, this.height, this.label});

  final String name;
  final double? width;
  final double? height;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = ref.watch(artProvider);
    final size = art.sizeOf(name);
    final w =
        width ?? (height == null ? size.width : height! * size.aspectRatio);
    final h = height ?? w / size.aspectRatio;
    return Semantics(
      image: label != null,
      label: label,
      child: CustomPaint(size: Size(w, h), painter: _ArtPainter(art, name)),
    );
  }
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.art, this.name);

  final Art art;
  final String name;

  @override
  void paint(Canvas canvas, Size size) =>
      art.paint(canvas, name, Offset.zero & size);

  @override
  bool shouldRepaint(_ArtPainter old) => old.name != name || old.art != art;
}
