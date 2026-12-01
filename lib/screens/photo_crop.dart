import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../repositories/profile_repository.dart';

/// Full-screen step after taking or choosing a profile photo. The member
/// drags and pinches the photo inside a circle; the rest is dimmed.
/// Returns the [PhotoCrop], or null if they cancel.
class PhotoCropPage extends StatefulWidget {
  const PhotoCropPage({super.key, required this.image});

  final ImageProvider image;

  @override
  State<PhotoCropPage> createState() => _PhotoCropPageState();
}

class _PhotoCropPageState extends State<PhotoCropPage> {
  final _view = TransformationController();
  double _circle = 1;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _use() {
    // No rotation, so the matrix is [zoom, 0, 0, x; 0, zoom, 0, y; ...].
    final m = _view.value.storage;
    Navigator.pop(
      context,
      PhotoCrop(zoom: m[0], x: m[12] / _circle, y: m[13] / _circle),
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
                  _circle = math.max(
                    1.0,
                    math.min(box.maxWidth, box.maxHeight) - 48,
                  );
                  return Stack(
                    children: [
                      Center(
                        child: SizedBox.square(
                          dimension: _circle,
                          child: InteractiveViewer(
                            transformationController: _view,
                            minScale: 1,
                            maxScale: 4,
                            clipBehavior: Clip.none,
                            child: Image(
                              image: widget.image,
                              width: _circle,
                              height: _circle,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _CircleMask(_circle)),
                        ),
                      ),
                    ],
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
    final placement = Matrix4.translationValues(crop.x * size, crop.y * size, 0)
      ..multiply(Matrix4.diagonal3Values(crop.zoom, crop.zoom, 1));
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: Transform(
          transform: placement,
          child: Image(
            image: image,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}
