import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
    target: LatLng(-9.746715760032755, -36.63376093221348), //farmacia permanente
    tilt: 59.440717697143555,
    zoom: 19.151926040649414,
  );

  @override
  Widget build(BuildContext context) {

    //colocar o provider
    return Scaffold(
      body: GoogleMap(
        mapType: MapType.hybrid,
        initialCameraPosition: _kGooglePlex,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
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