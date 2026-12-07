import 'package:ciclo_menstrual/provider/hospital_provider.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

/// Mostra o mapa com a localização do usuário, o hospital e a distância.
/// O estado e a lógica ficam no [HospitalProvider].
class MapaDistanciaPage extends StatefulWidget {
  final String titulo;
  final String nomeDestino;
  final String? enderecoDestino;
  final LatLng destinoFixo;

  const MapaDistanciaPage({
    super.key,
    required this.titulo,
    required this.nomeDestino,
    required this.destinoFixo,
    this.enderecoDestino,
  });

  @override
  State<MapaDistanciaPage> createState() => _MapaDistanciaPageState();
}

class _MapaDistanciaPageState extends State<MapaDistanciaPage> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    // Só depois do primeiro frame, para não chamar notifyListeners durante o build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _carregar();
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _carregar() {
    return context.read<HospitalProvider>().carregar(
      nomeDestino: widget.nomeDestino,
      destinoFixo: widget.destinoFixo,
      enderecoDestino: widget.enderecoDestino,
    );
  }

  /// Enquadra os dois pontos na tela e abre o balão do hospital.
  Future<void> _ajustarCamera() async {
    final controller = _mapController;
    final provider = context.read<HospitalProvider>();
    final minha = provider.minhaLocalizacao;
    final destino = provider.destino;
    if (controller == null || minha == null || destino == null) return;

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    try {
      final bounds = LatLngBounds(
        southwest: LatLng(
          minha.latitude < destino.latitude ? minha.latitude : destino.latitude,
          minha.longitude < destino.longitude
              ? minha.longitude
              : destino.longitude,
        ),
        northeast: LatLng(
          minha.latitude > destino.latitude ? minha.latitude : destino.latitude,
          minha.longitude > destino.longitude
              ? minha.longitude
              : destino.longitude,
        ),
      );
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
      await controller.showMarkerInfoWindow(HospitalProvider.idDestino);
    } catch (_) {
      // Se não der para enquadrar, o mapa continua utilizável.
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HospitalProvider>();

    final aindaSemDados = provider.destino == null || provider.minhaLocalizacao == null;

    Widget corpo;
    if (provider.carregando) {
      corpo = const Center(
        child: CircularProgressIndicator(color: Colors.purple),
      );
    } else if (provider.erro != null) {
      corpo = _buildErro(provider.erro!);
    } else if (aindaSemDados) {
      // Primeiro frame, antes de o carregamento começar.
      corpo = const Center(
        child: CircularProgressIndicator(color: Colors.purple),
      );
    } else {
      corpo = _buildMapa(provider);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.titulo,
          style: GoogleFonts.libreBaskerville(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.purple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: corpo,
    );
  }

  Widget _buildMapa(HospitalProvider provider) {
    final minha = provider.minhaLocalizacao!;
    final destino = provider.destino!;

    return Stack(
      children: [
        GoogleMap(
          mapType: MapType.normal,
          initialCameraPosition: CameraPosition(
            target: LatLng(
              (minha.latitude + destino.latitude) / 2,
              (minha.longitude + destino.longitude) / 2,
            ),
            zoom: 14,
          ),
          markers: provider.markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          onMapCreated: (controller) {
            _mapController = controller;
            _ajustarCamera();
          },
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24,
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.local_hospital,
                      color: Colors.purple, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.nomeDestino,
                          style: GoogleFonts.libreBaskerville(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${provider.formatarKm(provider.distanciaKm!)} km de você',
                          style: GoogleFonts.libreBaskerville(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErro(ErroLocalizacao erro) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, size: 64, color: Colors.purple),
            const SizedBox(height: 16),
            Text(
              erro.mensagem,
              textAlign: TextAlign.center,
              style: GoogleFonts.libreBaskerville(fontSize: 16),
            ),
            const SizedBox(height: 24),
            if (erro.tipo == TipoErro.servicoDesativado)
              _botao('Abrir configurações de localização', () async {
                await Geolocator.openLocationSettings();
              }),
            if (erro.tipo == TipoErro.permissaoNegadaPermanente)
              _botao('Abrir configurações do app', () async {
                await Geolocator.openAppSettings();
              }),
            const SizedBox(height: 8),
            _botao('Tentar novamente', _carregar),
          ],
        ),
      ),
    );
  }

  Widget _botao(String texto, Future<void> Function() onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => onPressed(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: GoogleFonts.libreBaskerville(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}