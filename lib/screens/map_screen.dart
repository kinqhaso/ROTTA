import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import '../models/stop_point.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.stops});

  final List<StopPoint> stops;

  @override
  Widget build(BuildContext context) {
    if (stops.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Harita')),
        body: const Center(child: Text('Gösterilecek durak yok')),
      );
    }

    final first = stops.first;

    final List<MapObject> mapObjects = stops
        .map(
          (s) => PlacemarkMapObject(
            mapId: MapObjectId(s.id),
            point: Point(latitude: s.lat, longitude: s.lng),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Harita')),
      body: YandexMap(
        mapObjects: mapObjects,
        onMapCreated: (controller) {
          controller.moveCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: Point(latitude: first.lat, longitude: first.lng),
                zoom: 12,
              ),
            ),
          );
        },
      ),
    );
  }
}
