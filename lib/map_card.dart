import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'models.dart';

/// Карта поиска (OpenStreetMap).
class MapCard extends StatefulWidget {
  const MapCard({
    super.key,
    required this.track,
    required this.user,
    required this.onLocate,
    required this.onClear,
  });

  final List<LatLng> track;
  final LatLng? user;
  final Future<LatLng?> Function() onLocate;
  final VoidCallback onClear;

  @override
  State<MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<MapCard> {
  final _mc = MapController();
  bool _ready = false, _centered = false;

  LatLng? get _device => widget.track.isEmpty ? null : widget.track.last;

  void _follow() {
    final d = _device;
    if (d == null) {
      _centered = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_ready) return;
      try {
        _mc.move(d, _centered ? _mc.camera.zoom : 16);
        _centered = true;
      } catch (_) {}
    });
  }

  @override
  void didUpdateWidget(covariant MapCard old) {
    super.didUpdateWidget(old);
    final oldLast = old.track.isEmpty ? null : old.track.last;
    if (_device != oldLast || widget.track.isEmpty) _follow();
  }

  @override
  Widget build(BuildContext context) {
    final dev = _device;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 340,
          decoration: BoxDecoration(
            color: C.panel,
            border: Border.all(color: C.line),
            borderRadius: BorderRadius.circular(6),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mc,
                options: MapOptions(
                  initialCenter: dev ?? LatLng(56.8527, 53.2115),
                  initialZoom: dev == null ? 13 : 16,
                  onMapReady: () {
                    _ready = true;
                    _centered = dev != null;
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'ru.oduvanchik.oduvanchik',
                  ),
                  if (widget.track.length > 1)
                    PolylineLayer(polylines: [
                      Polyline(
                          points: widget.track, strokeWidth: 3, color: C.acc),
                    ]),
                  MarkerLayer(markers: [
                    if (widget.user != null)
                      Marker(
                        point: widget.user!,
                        width: 24,
                        height: 24,
                        child: const Icon(Icons.circle, color: C.blue, size: 18),
                      ),
                    if (dev != null)
                      Marker(
                        point: dev,
                        width: 32,
                        height: 32,
                        child: const Icon(Icons.location_on,
                            color: C.acc, size: 30),
                      ),
                  ]),
                ],
              ),
              const Positioned(
                right: 6,
                bottom: 4,
                child: Text('© OpenStreetMap',
                    style: TextStyle(fontSize: 10, color: C.mute)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          OutlinedButton(
            onPressed: () async {
              final u = widget.user ?? await widget.onLocate();
              if (u != null && _ready) {
                try {
                  _mc.move(u, 15);
                } catch (_) {}
              }
            },
            child: const Text('Где я'),
          ),
          OutlinedButton(onPressed: widget.onClear, child: const Text('Очистить')),
        ]),
      ],
    );
  }
}
