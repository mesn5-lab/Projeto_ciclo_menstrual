import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'm_distancia_hospital.dart';

class MapBiblioteca extends StatelessWidget {
  const MapBiblioteca({super.key});

  @override
  Widget build(BuildContext context) {
    return const MapaDistanciaPage(
      titulo: 'Hospitais',
      nomeDestino: 'Hospital de Emergência do Agreste',
      enderecoDestino: 'Hospital de Emergência do Agreste, Arapiraca, AL',
      // Usada se o geocoding falhar ou estiver sem internet.
      destinoFixo: LatLng(-9.744283324544353, -36.63629216229113),
    );
  }
}