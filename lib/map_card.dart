import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'models.dart';

/// Карта поиска на базе Yandex MapKit Mobile SDK.
class MapCard extends StatefulWidget {
  const MapCard({
    super.key,
    required this.track,
    required this.user,
    required this.onLocate,
    required this.onClear,
    required this.onCommand,
    required this.connected,
    required this.apiKey,
  });

  final List<ll.LatLng> track;
  final ll.LatLng? user;
  final Future<ll.LatLng?> Function() onLocate;
  final VoidCallback onClear;
  final ValueChanged<String> onCommand;
  final bool connected;
  final String apiKey;

  @override
  State<MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<MapCard> {
  YandexMapController? _controller;
  bool _centered = false;

  ll.LatLng? get _device => widget.track.isEmpty ? null : widget.track.last;

  Point _point(ll.LatLng p) => Point(latitude: p.latitude, longitude: p.longitude);

  void _move(ll.LatLng p, {double zoom = 16}) {
    final controller = _controller;
    if (controller == null) return;
    controller.moveCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _point(p), zoom: zoom),
    ));
    _centered = true;
  }

  @override
  void didUpdateWidget(covariant MapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.track.isNotEmpty && widget.track.last != oldWidget.track.last) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _move(widget.track.last);
      });
    }
  }

  List<MapObject> get _objects => [
    if (widget.track.length > 1)
      PolylineMapObject(
        mapId: const MapObjectId('search-track'),
        polyline: Polyline(points: widget.track.map(_point).toList()),
        strokeColor: C.acc,
        strokeWidth: 4,
      ),
    if (widget.user != null)
      CircleMapObject(
        mapId: const MapObjectId('user-location'),
        circle: Circle(center: _point(widget.user!), radius: 22),
        fillColor: C.blue.withOpacity(.8),
        strokeColor: Colors.white,
        strokeWidth: 2,
      ),
    if (_device != null)
      CircleMapObject(
        mapId: const MapObjectId('device-location'),
        circle: Circle(center: _point(_device!), radius: 35),
        fillColor: C.acc.withOpacity(.85),
        strokeColor: Colors.white,
        strokeWidth: 2,
      ),
  ];

  @override
  Widget build(BuildContext context) {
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
          child: widget.apiKey.trim().isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Для отображения Яндекс Карт добавьте ключ MapKit Mobile SDK в настройках и перезапустите приложение.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.mute),
                    ),
                  ),
                )
              : YandexMap(
                  key: ValueKey(widget.apiKey),
                  nightModeEnabled: C.dark,
                  mapObjects: _objects,
                  onMapCreated: (controller) {
                    _controller = controller;
                    final target = _device ?? widget.user ?? const ll.LatLng(56.8527, 53.2115);
                    _move(target, zoom: _device == null ? 13 : 16);
                  },
                ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton(
            onPressed: () async {
              final location = widget.user ?? await widget.onLocate();
              if (location != null) _move(location, zoom: 15);
            },
            child: const Text('Где я'),
          ),
          OutlinedButton(onPressed: widget.onClear, child: const Text('Очистить')),
          FilledButton(
            onPressed: widget.connected ? () => widget.onCommand('START_SEARCH') : null,
            child: const Text('Начать поиск'),
          ),
          OutlinedButton(
            onPressed: widget.connected ? () => widget.onCommand('STOP_SEARCH') : null,
            child: const Text('Остановить поиск'),
          ),
          OutlinedButton(
            onPressed: widget.connected ? () => widget.onCommand('SIGNAL_ON') : null,
            child: const Text('Включить сигнал'),
          ),
          OutlinedButton(
            onPressed: widget.connected ? () => widget.onCommand('SIGNAL_OFF') : null,
            child: const Text('Выключить сигнал'),
          ),
        ]),
      ],
    );
  }
}
