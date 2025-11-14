import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/stop_point.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/routing_service.dart';
import 'map_screen.dart';

class TaskListScreen extends StatelessWidget {
  TaskListScreen({super.key, required this.user});

  final User user;
  final _firestore = FirestoreService();
  final _auth = AuthService();
  final _routing = RoutingService();

  void _addStopDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    final latCtrl = TextEditingController();
    final lngCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Yeni Durak'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Müşteri / Başlık'),
              ),
              TextField(
                controller: addrCtrl,
                decoration: const InputDecoration(labelText: 'Adres (not)'),
              ),
              TextField(
                controller: latCtrl,
                decoration: const InputDecoration(labelText: 'Enlem (lat)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: lngCtrl,
                decoration: const InputDecoration(labelText: 'Boylam (lng)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('İptal'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Kaydet'),
            onPressed: () async {
              final lat = double.tryParse(latCtrl.text.replaceAll(',', '.'));
              final lng = double.tryParse(lngCtrl.text.replaceAll(',', '.'));

              if (lat == null || lng == null) {
                return;
              }

              final stop = StopPoint(
                id: 'tmp',
                name: nameCtrl.text.trim(),
                address: addrCtrl.text.trim(),
                lat: lat,
                lng: lng,
              );

              await _firestore.addStop(user.uid, stop);
              // ignore: use_build_context_synchronously
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StopPoint>>(
      stream: _firestore.listenStops(user.uid),
      builder: (context, snapshot) {
        final stops = snapshot.data ?? [];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Görev Listesi'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await _auth.signOut();
                },
              ),
            ],
          ),
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : stops.isEmpty
                  ? const Center(child: Text('Hiç durak yok. + ile ekle.'))
                  : ListView.builder(
                      itemCount: stops.length,
                      itemBuilder: (context, index) {
                        final stop = stops[index];
                        return ListTile(
                          leading: Icon(
                            stop.isDone
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                          ),
                          title: Text(stop.name),
                          subtitle: Text(
                            '${stop.address}\n(${stop.lat.toStringAsFixed(5)}, ${stop.lng.toStringAsFixed(5)})',
                          ),
                          isThreeLine: true,
                          onTap: () => _firestore.toggleDone(user.uid, stop),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () =>
                                _firestore.deleteStop(user.uid, stop),
                          ),
                        );
                      },
                    ),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.extended(
                heroTag: 'map',
                onPressed: stops.isEmpty
                    ? null
                    : () {
                        final sorted = _routing.sortByNearest(stops);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MapScreen(stops: sorted),
                          ),
                        );
                      },
                icon: const Icon(Icons.map),
                label: const Text('Haritada Gör'),
              ),
              const SizedBox(height: 12),
              FloatingActionButton.extended(
                heroTag: 'add',
                onPressed: () => _addStopDialog(context),
                icon: const Icon(Icons.add_location_alt),
                label: const Text('Durak Ekle'),
              ),
            ],
          ),
        );
      },
    );
  }
}
