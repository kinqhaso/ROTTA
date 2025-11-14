import 'dart:math';
import '../models/stop_point.dart';

class RoutingService {
  double _distance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371e3;
    final phi1 = lat1 * pi / 180;
    final phi2 = lat2 * pi / 180;
    final dPhi = (lat2 - lat1) * pi / 180;
    final dLambda = (lng2 - lng1) * pi / 180;

    final a = sin(dPhi / 2) * sin(dPhi / 2) +
        cos(phi1) * cos(phi2) * sin(dLambda / 2) * sin(dLambda / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c;
  }

  List<StopPoint> sortByNearest(List<StopPoint> stops, {StopPoint? start}) {
    if (stops.isEmpty) return [];
    final List<StopPoint> remaining = List.from(stops);
    final List<StopPoint> route = [];

    StopPoint current = start ?? remaining.first;
    route.add(current);
    remaining.remove(current);

    while (remaining.isNotEmpty) {
      remaining.sort((a, b) {
        final da = _distance(current.lat, current.lng, a.lat, a.lng);
        final db = _distance(current.lat, current.lng, b.lat, b.lng);
        return da.compareTo(db);
      });
      current = remaining.first;
      remaining.removeAt(0);
      route.add(current);
    }

    return route;
  }
}
