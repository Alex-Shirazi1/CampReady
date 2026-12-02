import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import 'models/campsite.dart';
import 'theme.dart';

/// A real map (OpenStreetMap) with a pin for every campsite. Drag to move,
/// pinch or use the buttons to zoom, and tap a pin to preview the campsite.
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

  /// Map tiles come from the internet. Widget tests turn them off.
  static bool loadTiles = true;

  @override
  State<CampsiteMap> createState() => _CampsiteMapState();
}

class _CampsiteMapState extends State<CampsiteMap>
    with SingleTickerProviderStateMixin {
  final _map = MapController();
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  Animation<LatLng>? _center;
  Animation<double>? _zoom;
  bool _ready = false;
  Campsite? _selected;

  static const _minZoom = 3.0;
  static const _maxZoom = 17.0;

  @override
  void initState() {
    super.initState();
    if (widget.sites.isNotEmpty) _selected = widget.sites.first;
    _move.addListener(() {
      final center = _center;
      final zoom = _zoom;
      if (_ready && center != null && zoom != null) {
        _map.move(center.value, zoom.value);
      }
    });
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
        if (mounted) _flyTo(LatLng(here.$1, here.$2), 10);
      });
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _map.dispose();
    super.dispose();
  }

  LatLng _point(Campsite site) => LatLng(site.latitude, site.longitude);

  CameraFit get _fitAll => CameraFit.coordinates(
    coordinates: [for (final site in widget.sites) _point(site)],
    padding: const EdgeInsets.fromLTRB(40, 60, 60, 40),
    maxZoom: 11,
  );

  /// Glides the map to a place and zoom.
  void _flyTo(LatLng to, double zoom) {
    if (!_ready) return;
    final camera = _map.camera;
    final curve = CurvedAnimation(parent: _move, curve: Curves.easeInOut);
    _center = LatLngTween(begin: camera.center, end: to).animate(curve);
    _zoom = Tween<double>(
      begin: camera.zoom,
      end: zoom.clamp(_minZoom, _maxZoom).toDouble(),
    ).animate(curve);
    _move.forward(from: 0);
  }

  void _zoomBy(double change) {
    if (!_ready) return;
    _flyTo(_map.camera.center, _map.camera.zoom + change);
  }

  void _showAll() {
    if (!_ready || widget.sites.isEmpty) return;
    _move.stop();
    _map.fitCamera(_fitAll);
  }

  void _select(Campsite site) {
    setState(() => _selected = site);
    final zoom = _ready ? _map.camera.zoom : 10.0;
    _flyTo(_point(site), zoom < 10 ? 10 : zoom);
  }

  Marker _pin(Campsite site, bool selected) {
    final size = selected ? 44.0 : 34.0;
    return Marker(
      key: ValueKey(site.id),
      point: _point(site),
      width: size,
      height: size,
      alignment: Alignment.topCenter,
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
            shadows: const [Shadow(color: Colors.black38, blurRadius: 4)],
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
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: const LatLng(37.3, -121.9),
                    initialZoom: 7,
                    initialCameraFit: widget.sites.isEmpty ? null : _fitAll,
                    minZoom: _minZoom,
                    maxZoom: _maxZoom,
                    backgroundColor: const Color(0xFFE8EEE6),
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onMapReady: () => _ready = true,
                  ),
                  children: [
                    if (CampsiteMap.loadTiles)
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.campready.campready',
                        tileProvider: NetworkTileProvider(
                          silenceExceptions: true,
                        ),
                      ),
                    if (here != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(here.$1, here.$2),
                            width: 22,
                            height: 22,
                            child: const _HereDot(),
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        for (final site in widget.sites)
                          if (site != selected) _pin(site, false),
                        if (selected != null) _pin(selected, true),
                      ],
                    ),
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                    ),
                  ],
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Column(
                    children: [
                      _control(Icons.add, 'Zoom in', () => _zoomBy(1)),
                      _control(Icons.remove, 'Zoom out', () => _zoomBy(-1)),
                      _control(
                        Icons.zoom_out_map,
                        'Show all campsites',
                        _showAll,
                      ),
                      if (widget.onLocate != null)
                        _control(
                          Icons.my_location,
                          'Show my location',
                          () => here == null
                              ? widget.onLocate!()
                              : _flyTo(LatLng(here.$1, here.$2), 10),
                        ),
                    ],
                  ),
                ),
              ],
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

/// The blue "you are here" dot.
class _HereDot extends StatelessWidget {
  const _HereDot();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'You are here',
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0x332F7DE1),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x552F7DE1)),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: const Color(0xFF2F7DE1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    ),
  );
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
