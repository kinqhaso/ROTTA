class StopPoint {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final bool isDone;

  StopPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'lat': lat,
      'lng': lng,
      'isDone': isDone,
    };
  }

  factory StopPoint.fromMap(String id, Map<String, dynamic> map) {
    return StopPoint(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      lat: (map['lat'] ?? 0).toDouble(),
      lng: (map['lng'] ?? 0).toDouble(),
      isDone: map['isDone'] ?? false,
    );
  }
}
