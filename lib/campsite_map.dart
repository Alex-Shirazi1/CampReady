import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'models/campsite.dart';
import 'theme.dart';

/// California's coastline and borders as longitude, latitude pairs, simplified
/// from the US Census cartographic boundary file (public domain).
const _california = <double>[
  -124.066, 41.465, -124.081, 41.511, -124.082, 41.548, -124.101, 41.569,
  -124.101, 41.602, -124.136, 41.657, -124.147, 41.718, -124.165, 41.740,
  -124.177, 41.746, -124.195, 41.737, -124.256, 41.783, -124.231, 41.819,
  -124.208, 41.888, -124.203, 41.941, -124.212, 41.998, -123.821, 41.995,
  -123.348, 41.999, -123.155, 42.008, -123.001, 42.003, -122.378, 42.010,
  -121.035, 41.993, -119.999, 41.995, -120.001, 39.000, -118.747, 38.125,
  -117.501, 37.220, -116.094, 36.156, -114.633, 35.002, -114.633, 34.870,
  -114.553, 34.767, -114.466, 34.692, -114.453, 34.653, -114.340, 34.451,
  -114.177, 34.349, -114.138, 34.303, -114.131, 34.260, -114.164, 34.252,
  -114.244, 34.180, -114.367, 34.119, -114.412, 34.110, -114.433, 34.088,
  -114.438, 34.023, -114.500, 33.962, -114.518, 33.918, -114.523, 33.806,
  -114.494, 33.708, -114.496, 33.697, -114.530, 33.679, -114.541, 33.591,
  -114.536, 33.569, -114.623, 33.457, -114.627, 33.434, -114.721, 33.397,
  -114.672, 33.258, -114.679, 33.160, -114.697, 33.131, -114.708, 33.091,
  -114.675, 33.048, -114.624, 33.029, -114.590, 33.026, -114.572, 33.037,
  -114.524, 33.031, -114.469, 32.972, -114.466, 32.879, -114.496, 32.822,
  -114.616, 32.728, -114.679, 32.737, -114.720, 32.719, -115.876, 32.636,
  -117.125, 32.534, -117.137, 32.619, -117.169, 32.672, -117.197, 32.689,
  -117.246, 32.669, -117.258, 32.726, -117.255, 32.787, -117.281, 32.822,
  -117.282, 32.840, -117.256, 32.859, -117.254, 32.900, -117.281, 33.012,
  -117.315, 33.094, -117.363, 33.168, -117.470, 33.296, -117.548, 33.365,
  -117.596, 33.387, -117.646, 33.441, -117.685, 33.462, -117.691, 33.454,
  -117.715, 33.461, -117.726, 33.483, -117.785, 33.542, -117.877, 33.592,
  -117.927, 33.606, -118.030, 33.676, -118.089, 33.730, -118.133, 33.753,
  -118.181, 33.763, -118.188, 33.749, -118.181, 33.717, -118.259, 33.704,
  -118.317, 33.713, -118.361, 33.737, -118.411, 33.742, -118.428, 33.775,
  -118.394, 33.804, -118.392, 33.841, -118.461, 33.969, -118.520, 34.028,
  -118.569, 34.042, -118.745, 34.032, -118.783, 34.022, -118.805, 34.001,
  -118.855, 34.034, -118.938, 34.043, -119.089, 34.098, -119.130, 34.100,
  -119.189, 34.139, -119.216, 34.146, -119.257, 34.213, -119.279, 34.267,
  -119.313, 34.276, -119.370, 34.319, -119.390, 34.318, -119.461, 34.374,
  -119.537, 34.395, -119.559, 34.413, -119.617, 34.421, -119.672, 34.416,
  -119.709, 34.395, -119.795, 34.418, -119.874, 34.409, -119.925, 34.434,
  -119.956, 34.435, -120.008, 34.460, -120.089, 34.460, -120.141, 34.473,
  -120.295, 34.471, -120.341, 34.459, -120.471, 34.448, -120.477, 34.475,
  -120.511, 34.523, -120.581, 34.557, -120.623, 34.554, -120.638, 34.566,
  -120.646, 34.581, -120.640, 34.604, -120.600, 34.705, -120.637, 34.756,
  -120.610, 34.858, -120.639, 34.880, -120.647, 34.901, -120.671, 34.904,
  -120.630, 35.062, -120.631, 35.102, -120.644, 35.140, -120.714, 35.176,
  -120.749, 35.178, -120.760, 35.160, -120.856, 35.206, -120.897, 35.248,
  -120.863, 35.347, -120.866, 35.393, -120.885, 35.430, -120.908, 35.449,
  -120.947, 35.447, -120.969, 35.460, -121.003, 35.461, -121.102, 35.549,
  -121.126, 35.593, -121.167, 35.635, -121.251, 35.657, -121.285, 35.674,
  -121.290, 35.689, -121.315, 35.713, -121.316, 35.753, -121.332, 35.783,
  -121.388, 35.823, -121.413, 35.855, -121.462, 35.886, -121.486, 35.970,
  -121.503, 36.000, -121.575, 36.025, -121.593, 36.065, -121.619, 36.088,
  -121.630, 36.114, -121.680, 36.166, -121.717, 36.195, -121.780, 36.227,
  -121.826, 36.242, -121.852, 36.278, -121.888, 36.303, -121.893, 36.340,
  -121.905, 36.358, -121.903, 36.394, -121.914, 36.404, -121.915, 36.426,
  -121.942, 36.486, -121.945, 36.522, -121.926, 36.525, -121.933, 36.560,
  -121.957, 36.564, -121.979, 36.580, -121.942, 36.618, -121.936, 36.637,
  -121.924, 36.635, -121.889, 36.602, -121.861, 36.611, -121.832, 36.645,
  -121.814, 36.683, -121.806, 36.750, -121.788, 36.804, -121.862, 36.932,
  -121.895, 36.962, -121.930, 36.978, -121.973, 36.954, -122.012, 36.965,
  -122.023, 36.962, -122.027, 36.951, -122.050, 36.949, -122.106, 36.956,
  -122.206, 37.014, -122.285, 37.102, -122.306, 37.116, -122.337, 37.117,
  -122.338, 37.136, -122.360, 37.156, -122.367, 37.173, -122.405, 37.196,
  -122.419, 37.241, -122.401, 37.359, -122.444, 37.436, -122.452, 37.481,
  -122.472, 37.501, -122.499, 37.495, -122.517, 37.521, -122.517, 37.591,
  -122.501, 37.600, -122.494, 37.644, -122.514, 37.781, -122.486, 37.791,
  -122.478, 37.811, -122.464, 37.805, -122.407, 37.811, -122.398, 37.806,
  -122.385, 37.791, -122.376, 37.735, -122.357, 37.730, -122.362, 37.715,
  -122.393, 37.708, -122.388, 37.679, -122.374, 37.662, -122.376, 37.652,
  -122.387, 37.648, -122.386, 37.638, -122.355, 37.616, -122.373, 37.614,
  -122.379, 37.606, -122.360, 37.593, -122.318, 37.591, -122.306, 37.575,
  -122.263, 37.573, -122.214, 37.539, -122.197, 37.537, -122.195, 37.522,
  -122.168, 37.504, -122.140, 37.508, -122.128, 37.500, -122.111, 37.508,
  -122.112, 37.529, -122.147, 37.588, -122.163, 37.668, -122.247, 37.722,
  -122.258, 37.740, -122.243, 37.754, -122.331, 37.784, -122.334, 37.810,
  -122.324, 37.823, -122.304, 37.830, -122.310, 37.893, -122.335, 37.909,
  -122.386, 37.908, -122.390, 37.923, -122.414, 37.937, -122.430, 37.963,
  -122.400, 37.956, -122.368, 37.978, -122.362, 37.990, -122.368, 38.013,
  -122.340, 38.004, -122.321, 38.013, -122.301, 38.011, -122.283, 38.023,
  -122.263, 38.045, -122.273, 38.074, -122.315, 38.115, -122.396, 38.150,
  -122.440, 38.117, -122.490, 38.112, -122.484, 38.072, -122.498, 38.019,
  -122.463, 38.003, -122.448, 37.985, -122.472, 37.982, -122.489, 37.967,
  -122.488, 37.949, -122.479, 37.942, -122.499, 37.939, -122.503, 37.929,
  -122.478, 37.919, -122.472, 37.903, -122.448, 37.893, -122.438, 37.881,
  -122.462, 37.869, -122.481, 37.873, -122.479, 37.825, -122.505, 37.822,
  -122.549, 37.836, -122.561, 37.852, -122.657, 37.905, -122.682, 37.906,
  -122.703, 37.894, -122.727, 37.905, -122.737, 37.926, -122.783, 37.951,
  -122.797, 37.977, -122.821, 37.997, -122.882, 38.025, -122.957, 38.029,
  -122.982, 38.009, -122.974, 37.992, -123.024, 37.995, -123.012, 38.003,
  -122.992, 38.042, -122.949, 38.154, -122.954, 38.176, -122.994, 38.238,
  -122.969, 38.243, -122.977, 38.268, -123.024, 38.311, -123.039, 38.314,
  -123.051, 38.311, -123.054, 38.299, -123.064, 38.302, -123.075, 38.323,
  -123.068, 38.360, -123.129, 38.450, -123.202, 38.494, -123.250, 38.511,
  -123.332, 38.566, -123.343, 38.590, -123.372, 38.607, -123.442, 38.700,
  -123.461, 38.717, -123.515, 38.742, -123.542, 38.777, -123.647, 38.845,
  -123.660, 38.873, -123.725, 38.917, -123.726, 38.936, -123.739, 38.954,
  -123.711, 38.977, -123.690, 39.031, -123.713, 39.108, -123.775, 39.212,
  -123.777, 39.237, -123.788, 39.264, -123.804, 39.279, -123.809, 39.324,
  -123.822, 39.344, -123.826, 39.369, -123.815, 39.447, -123.766, 39.553,
  -123.787, 39.605, -123.782, 39.621, -123.793, 39.684, -123.808, 39.711,
  -123.830, 39.723, -123.852, 39.832, -123.908, 39.863, -123.930, 39.910,
  -123.955, 39.922, -123.980, 39.962, -124.036, 40.013, -124.080, 40.030,
  -124.081, 40.066, -124.111, 40.104, -124.188, 40.131, -124.215, 40.161,
  -124.296, 40.209, -124.363, 40.261, -124.348, 40.315, -124.374, 40.393,
  -124.391, 40.407, -124.410, 40.438, -124.385, 40.490, -124.383, 40.519,
  -124.329, 40.616, -124.177, 40.844, -124.137, 40.926, -124.112, 41.028,
  -124.125, 41.049, -124.154, 41.054, -124.159, 41.122, -124.165, 41.130,
  -124.159, 41.143, -124.144, 41.145, -124.107, 41.230, -124.072, 41.375,
  -124.066, 41.465,
];

/// Cities drawn on the map so people can find their way around.
const _cities = <(String, double, double)>[
  ('San Francisco', 37.775, -122.419),
  ('Sacramento', 38.582, -121.494),
  ('Fresno', 36.738, -119.787),
  ('Los Angeles', 34.052, -118.244),
  ('San Diego', 32.716, -117.161),
];

/// A map of California with a pin for every campsite. Pinch or use the
/// buttons to zoom, drag to move, and tap a pin to preview the campsite.
class CampsiteMap extends StatefulWidget {
  const CampsiteMap({
    super.key,
    required this.sites,
    required this.onOpen,
    this.onLocate,
    this.here,
    this.distanceLabel,
  });

  final List<Campsite> sites;
  final ValueChanged<Campsite> onOpen;

  /// Asks for the member's location (shows the button when set).
  final VoidCallback? onLocate;

  /// The member's position as (latitude, longitude), once known.
  final (double, double)? here;
  final String? Function(Campsite site)? distanceLabel;

  @override
  State<CampsiteMap> createState() => _CampsiteMapState();
}

class _CampsiteMapState extends State<CampsiteMap>
    with SingleTickerProviderStateMixin {
  final _view = TransformationController();
  Matrix4 _gestureStartMatrix = Matrix4.identity();
  Offset _gestureStartFocal = Offset.zero;
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  Animation<Matrix4>? _flight;
  Campsite? _selected;
  Size _size = Size.zero;

  // Equirectangular projection around 37° N, fitted to the map box.
  static const _west = -124.6;
  static const _east = -113.9;
  static const _south = 32.3;
  static const _north = 42.2;
  static final _squash = math.cos(37 * math.pi / 180);

  @override
  void initState() {
    super.initState();
    _view.addListener(_redraw);
    _move.addListener(() {
      final flight = _flight;
      if (flight != null) _view.value = flight.value;
    });
    if (widget.sites.isNotEmpty) _selected = widget.sites.first;
  }

  @override
  void didUpdateWidget(CampsiteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = _selected;
    if (selected == null || !widget.sites.contains(selected)) {
      _selected = widget.sites.isEmpty ? null : widget.sites.first;
    }
    final here = widget.here;
    if (oldWidget.here == null && here != null) {
      // Location just arrived: show where the member is.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _flyTo(here.$1, here.$2, 4);
      });
    }
  }

  @override
  void dispose() {
    _view
      ..removeListener(_redraw)
      ..dispose();
    _move.dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  Offset _project(double latitude, double longitude) {
    final size = _size;
    final width = (_east - _west) * _squash;
    const height = _north - _south;
    final scale = math.min(size.width / width, size.height / height);
    final left = (size.width - width * scale) / 2;
    final top = (size.height - height * scale) / 2;
    return Offset(
      left + (longitude - _west) * _squash * scale,
      top + (_north - latitude) * scale,
    );
  }

  Offset _onScreen(Offset point) =>
      MatrixUtils.transformPoint(_view.value, point);

  double get _zoom => _view.value.getMaxScaleOnAxis();

  /// A zoom-and-move matrix that keeps some of the map on screen.
  Matrix4 _placed(double zoom, double x, double y) {
    const margin = 120.0;
    final z = zoom.clamp(1.0, 12.0).toDouble();
    final left = x
        .clamp(_size.width - z * _size.width - margin, margin)
        .toDouble();
    final top = y
        .clamp(_size.height - z * _size.height - margin, margin)
        .toDouble();
    return Matrix4.translationValues(left, top, 0)
      ..multiply(Matrix4.diagonal3Values(z, z, 1));
  }

  void _animateTo(Matrix4 target) {
    _flight = Matrix4Tween(
      begin: _view.value.clone(),
      end: target,
    ).animate(CurvedAnimation(parent: _move, curve: Curves.easeInOut));
    _move.forward(from: 0);
  }

  void _gestureStart(ScaleStartDetails details) {
    _move.stop();
    _gestureStartMatrix = _view.value.clone();
    _gestureStartFocal = details.localFocalPoint;
  }

  /// Drag to move, pinch to zoom around the fingers.
  void _gestureUpdate(ScaleUpdateDetails details) {
    final startZoom = _gestureStartMatrix.getMaxScaleOnAxis();
    final zoom = (startZoom * details.scale).clamp(1.0, 12.0).toDouble();
    final ratio = zoom / startZoom;
    final start = _gestureStartMatrix.storage;
    final focal = details.localFocalPoint;
    _view.value = _placed(
      zoom,
      focal.dx + ratio * (start[12] - _gestureStartFocal.dx),
      focal.dy + ratio * (start[13] - _gestureStartFocal.dy),
    );
  }

  /// Centers the map on a place at the given zoom.
  void _flyTo(double latitude, double longitude, double zoom) {
    if (_size.isEmpty) return;
    final point = _project(latitude, longitude);
    final center = _size.center(Offset.zero);
    _animateTo(
      _placed(zoom, center.dx - zoom * point.dx, center.dy - zoom * point.dy),
    );
  }

  /// Zooms around the middle of the map.
  void _zoomBy(double factor) {
    final zoom = (_zoom * factor).clamp(1.0, 12.0).toDouble();
    final center = _size.center(Offset.zero);
    final point = MatrixUtils.transformPoint(
      Matrix4.inverted(_view.value),
      center,
    );
    _animateTo(
      _placed(zoom, center.dx - zoom * point.dx, center.dy - zoom * point.dy),
    );
  }

  void _select(Campsite site) {
    setState(() => _selected = site);
    if (_zoom < 3) _flyTo(site.latitude, site.longitude, 4);
  }

  Widget _pin(Campsite site, bool selected) {
    final at = _onScreen(_project(site.latitude, site.longitude));
    final size = selected ? 40.0 : 30.0;
    return Positioned(
      left: at.dx - size / 2,
      top: at.dy - size,
      width: size,
      height: size,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${site.name} map pin',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _select(site),
          child: Icon(
            Icons.location_on,
            size: size,
            color: selected ? forest : const Color(0xFFB5523B),
            shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
          ),
        ),
      ),
    );
  }

  Widget _control(IconData icon, String label, VoidCallback onPressed) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 2,
          child: IconButton(
            tooltip: label,
            onPressed: onPressed,
            icon: Icon(icon, color: forest),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final here = widget.here;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 0.9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: LayoutBuilder(
              builder: (context, box) {
                _size = box.biggest;
                final hereAt = here == null
                    ? null
                    : _onScreen(_project(here.$1, here.$2));
                return Stack(
                  children: [
                    Positioned.fill(
                      child: RawGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        gestures: {
                          _MapGestures:
                              GestureRecognizerFactoryWithHandlers<
                                _MapGestures
                              >(
                                _MapGestures.new,
                                (gestures) => gestures
                                  ..onStart = _gestureStart
                                  ..onUpdate = _gestureUpdate,
                              ),
                        },
                        child: Transform(
                          transform: _view.value,
                          child: CustomPaint(
                            size: _size,
                            painter: _CaliforniaPainter(_project),
                          ),
                        ),
                      ),
                    ),
                    for (final (name, latitude, longitude) in _cities)
                      Positioned(
                        left: _onScreen(_project(latitude, longitude)).dx - 3,
                        top: _onScreen(_project(latitude, longitude)).dy - 3,
                        child: IgnorePointer(
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: muted,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (hereAt != null)
                      Positioned(
                        left: hereAt.dx - 11,
                        top: hereAt.dy - 11,
                        width: 22,
                        height: 22,
                        child: IgnorePointer(
                          child: Semantics(
                            label: 'You are here',
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0x332F7DE1),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0x552F7DE1),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2F7DE1),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    for (final site in widget.sites)
                      if (site != selected) _pin(site, false),
                    if (selected != null) _pin(selected, true),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Column(
                        children: [
                          _control(Icons.add, 'Zoom in', () => _zoomBy(2)),
                          _control(Icons.remove, 'Zoom out', () => _zoomBy(0.5)),
                          _control(
                            Icons.zoom_out_map,
                            'Show all of California',
                            () => _animateTo(Matrix4.identity()),
                          ),
                          if (widget.onLocate != null)
                            _control(
                              Icons.my_location,
                              'Show my location',
                              () => here == null
                                  ? widget.onLocate!()
                                  : _flyTo(here.$1, here.$2, 4),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (selected != null) ...[
          const SizedBox(height: 12),
          _SelectedSite(
            site: selected,
            distance: widget.distanceLabel?.call(selected),
            onOpen: () => widget.onOpen(selected),
          ),
        ],
      ],
    );
  }
}

/// Pan and pinch that claim the touch right away, so dragging the map
/// moves the map instead of scrolling the page.
class _MapGestures extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// The preview card under the map for the selected pin.
class _SelectedSite extends StatelessWidget {
  const _SelectedSite({
    required this.site,
    required this.onOpen,
    this.distance,
  });

  final Campsite site;
  final String? distance;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outline),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                site.image,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                semanticLabel: site.name,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    site.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  Text(
                    [?distance, site.area.split(',').first].join(' · '),
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                  Text(
                    site.price,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            FilledButton(
              // The app theme makes buttons full width; keep this one small.
              style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
              onPressed: onOpen,
              child: const Text('View'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ocean, land and coastline. Drawn inside the zoomable layer.
class _CaliforniaPainter extends CustomPainter {
  _CaliforniaPainter(this.project);

  final Offset Function(double latitude, double longitude) project;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFDCEAF0),
    );
    final land = Path();
    for (var i = 0; i < _california.length; i += 2) {
      final point = project(_california[i + 1], _california[i]);
      if (i == 0) {
        land.moveTo(point.dx, point.dy);
      } else {
        land.lineTo(point.dx, point.dy);
      }
    }
    land.close();
    canvas.drawPath(land, Paint()..color = const Color(0xFFEEF2E4));
    canvas.drawPath(
      land,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF9DB3A0),
    );
  }

  @override
  bool shouldRepaint(_CaliforniaPainter oldDelegate) => false;
}
