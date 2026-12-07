import 'package:google_maps_flutter/google_maps_flutter.dart';

class Hospital {
  final String nome;

  /// Texto usado para achar o local pelo geocoding.
  final String endereco;

  /// Coordenada fixa (opcional). Se existir, é usada no lugar do geocoding,
  /// porque é mais precisa. Para pegar uma: no Google Maps, segure o dedo sobre
  /// o hospital e copie a latitude/longitude que aparece.
  final LatLng? destinoFixo;

  const Hospital({
    required this.nome,
    required this.endereco,
    this.destinoFixo,
  });

  /// Para acrescentar mais hospitais, basta incluir um novo item aqui.
  static const List<Hospital> todos = [
    Hospital(
      nome: 'Hospital de Emergência do Agreste',
      endereco: 'Hospital de Emergência do Agreste, Rodovia AL-220, Arapiraca, AL',
      destinoFixo: LatLng(-9.744283324544353, -36.63629216229113),
    ),
    Hospital(
      nome: 'Hospital Regional de Arapiraca',
      endereco: 'Hospital Regional de Arapiraca, Arapiraca, AL',
    ),
    Hospital(
      nome: 'Hospital Afra Barbosa',
      endereco: 'Hospital Afra Barbosa, Arapiraca, AL',
    ),
  ];
}