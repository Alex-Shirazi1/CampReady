import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../repositories/profile_repository.dart';

/// The size of a photo scaled to cover a [side] x [side] square without
/// changing its shape: the short edge fits, the long edge runs past it.
Size _coverSize(double side, double aspect) =>
    Size(side * math.max(1.0, aspect), side * math.max(1.0, 1 / aspect));

/// Where the photo's top-left corner goes for [crop] in a square of [side].
/// No offset means centered, so a photo saved without a crop looks right.
Offset _origin(PhotoCrop crop, double side, Size photo) => Offset(
  (side - crop.zoom * photo.width) / 2 + crop.x * side,
  (side - crop.zoom * photo.height) / 2 + crop.y * side,
);

/// Full-screen step after taking or choosing a profile photo. The whole
/// photo shows; the member drags and pinches it so the part they want sits
/// in the circle, and the rest is dimmed. Returns the [PhotoCrop], or null
/// if they cancel.
class PhotoCropPage extends StatefulWidget {
  const PhotoCropPage({super.key, required this.image});

  final ImageProvider image;

  @override
  State<PhotoCropPage> createState() => _PhotoCropPageState();
}

class _PhotoCropPageState extends State<PhotoCropPage> {
  final _view = TransformationController();
  double _side = 1;
  Size _photo = const Size(1, 1);
  (double, Size)? _centeredFor;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  /// Starts with the photo centered on the circle (once per size).
  void _center(double side, Size photo) {
    if (_centeredFor == (side, photo)) return;
    _centeredFor = (side, photo);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final at = _origin(PhotoCrop.none, side, photo);
      _view.value = Matrix4.translationValues(at.dx, at.dy, 0);
    });
  }

  void _use() {
    // No rotation, so the matrix is [zoom, 0, 0, x; 0, zoom, 0, y; ...].
    final m = _view.value.storage;
    final zoom = m[0];
    Navigator.pop(
      context,
      PhotoCrop(
        zoom: zoom,
        x: (m[12] - (_side - zoom * _photo.width) / 2) / _side,
        y: (m[13] - (_side - zoom * _photo.height) / 2) / _side,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Move and scale'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final side = math.max(
                    1.0,
                    math.min(box.maxWidth, box.maxHeight) - 48,
                  );
                  return _WithAspect(
                    image: widget.image,
                    builder: (context, aspect) {
                      final photo = _coverSize(side, aspect);
                      _side = side;
                      _photo = photo;
                      _center(side, photo);
                      return Stack(
                        children: [
                          Center(
                            child: SizedBox.square(
                              dimension: side,
                              child: InteractiveViewer(
                                transformationController: _view,
                                constrained: false,
                                minScale: 1,
                                maxScale: 5,
                                clipBehavior: Clip.none,
                                child: Image(
                                  image: widget.image,
                                  width: photo.width,
                                  height: photo.height,
                                  fit: BoxFit.fill,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: _CircleMask(side)),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Text(
                'Drag and pinch to center your photo',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _use,
                      child: const Text('Use photo'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dims everything except a circle in the middle, with a thin outline.
class _CircleMask extends CustomPainter {
  _CircleMask(this.diameter);

  final double diameter;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final hole = Rect.fromCircle(center: center, radius: diameter / 2);
    final shade = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(hole),
    );
    canvas.drawPath(shade, Paint()..color = const Color(0xA6000000));
    canvas.drawOval(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xCCFFFFFF),
    );
  }

  @override
  bool shouldRepaint(_CircleMask oldDelegate) =>
      oldDelegate.diameter != diameter;
}

/// A photo placed in its circle the way the member cropped it.
class CroppedPhoto extends StatelessWidget {
  const CroppedPhoto({
    super.key,
    required this.image,
    required this.size,
    this.crop = PhotoCrop.none,
  });

  final ImageProvider image;
  final double size;
  final PhotoCrop crop;

  @override
  Widget build(BuildContext context) {
    return _WithAspect(
      image: image,
      builder: (context, aspect) {
        final photo = _coverSize(size, aspect);
        final at = _origin(crop, size, photo);
        return ClipOval(
          child: SizedBox.square(
            dimension: size,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: photo.width,
              maxWidth: photo.width,
              minHeight: photo.height,
              maxHeight: photo.height,
              child: Transform(
                transform: Matrix4.translationValues(at.dx, at.dy, 0)
                  ..multiply(Matrix4.diagonal3Values(crop.zoom, crop.zoom, 1)),
                child: Image(
                  image: image,
                  width: photo.width,
                  height: photo.height,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Builds with the photo's width / height once it is decoded (1 until then).
class _WithAspect extends StatefulWidget {
  const _WithAspect({required this.image, required this.builder});

  final ImageProvider image;
  final Widget Function(BuildContext context, double aspect) builder;

  @override
  State<_WithAspect> createState() => _WithAspectState();
}

class _WithAspectState extends State<_WithAspect> {
  double _aspect = 1;
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_loaded);

  void _loaded(ImageInfo info, bool synchronousCall) {
    final aspect = info.image.width / info.image.height;
    info.dispose();
    if (!mounted || aspect == _aspect) return;
    if (synchronousCall) {
      _aspect = aspect;
    } else {
      setState(() => _aspect = aspect);
    }
  }

  void _resolve() {
    final stream = widget.image.resolve(
      createLocalImageConfiguration(context),
    );
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(_WithAspect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _resolve();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _aspect);
}
