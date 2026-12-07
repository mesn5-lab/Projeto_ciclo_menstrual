import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:ciclo_menstrual/provider/lembrete_provider.dart';
import 'package:ciclo_menstrual/widget/container_lembretes.dart';

class MapFarmacia extends StatefulWidget {
  final LatLng location;
  final Set<Marker> markers;
  const MapFarmacia({super.key, required this.location, required this.markers});

  @override
  State<MapFarmacia> createState() => MapFarmaciaState();
}

class MapFarmaciaState extends State<MapFarmacia> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(-9.755161545689413, -36.663380921596925), //arapiraca

    zoom: 14.4746,
  );

  static const CameraPosition _kLake = CameraPosition(
    bearing: 192.8334901395799,
    target: LatLng(-9.751485276907383, -36.65879970224245), //farmacia
    tilt: 59.440717697143555,
    zoom: 19.151926040649414,
  );

  @override
  Widget build(BuildContext context) {
    // NOVO: garante que o marcador da farmácia sempre exista no mapa
    Set<Marker> todosMarkers = {...widget.markers};
    bool temFarmacia = todosMarkers.any((m) => m.markerId == MarkerId('2'));
    if (!temFarmacia) {
      todosMarkers.add(
        Marker(
          markerId: MarkerId('2'),
          position: _kLake.target,
          infoWindow: InfoWindow(title: 'Farmácia'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Consumer<LembreteProvider>(
          builder: (context, provider, child) {
            return Text('Lembretes importantes: ${provider.importantes.length}');
          },
        ),
      ),
      body: Column(
          children: [
            Consumer<LembreteProvider>(
              builder: (context, provider, child) {
                if (provider.importantes.isEmpty) {
                  return SizedBox.shrink();
                }

                return SizedBox(
                  height: 150,
                  child: ListView(
                    children: [
                      for (var item in provider.importantes)
                        ContainerLembretes(lembretes: item, aoDeletar: () {}, aoEditar: () {}),
                    ],
                  ),
                );
              },
            ),
            Expanded(
              child: GoogleMap(
                mapType: MapType.hybrid,
                markers: todosMarkers, // NOVO: usa o conjunto com a farmácia garantida
                initialCameraPosition: CameraPosition(target: widget.location, zoom: 14),
                onMapCreated: (GoogleMapController controller) {
                  _controller.complete(controller);
                },
              ),
            ),
          ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToPharmacy,
        label: const Text('Encontrar farmácia!'),
        icon: const Icon(Icons.directions_boat),
      ),
    );
  }

  Future<void> _goToPharmacy() async {
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(CameraUpdate.newCameraPosition(_kLake));
  }
}