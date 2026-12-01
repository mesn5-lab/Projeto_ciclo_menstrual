import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum _TipoErro { servicoDesativado, permissaoNegada, permissaoNegadaPermanente, outro }

class _ErroLocalizacao implements Exception {
  final String mensagem;
  final _TipoErro tipo;

  const _ErroLocalizacao(this.mensagem, this.tipo);
}

/// Tela que:
///  1. verifica se o serviço de localização está ativo e pede permissão (geolocator);
///  2. obtém a posição atual do usuário (geolocator);
///  3. descobre o destino por endereço (geocoding) ou usa uma coordenada fixa de reserva;
///  4. calcula a distância entre os dois pontos (Geolocator.distanceBetween);
///  5. mostra o mapa (google_maps_flutter) com dois marcadores e InfoWindow com a distância.
class MapaDistanciaPage extends StatefulWidget {
  /// Título da AppBar.
  final String titulo;

  /// Nome mostrado no marcador do destino.
  final String nomeDestino;

  /// Endereço do destino. Se der erro no geocoding, usa [destinoFixo].
  final String? enderecoDestino;

  /// Coordenada fixa do destino (usada se não houver endereço ou se o geocoding falhar).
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

  bool _carregando = true;
  _ErroLocalizacao? _erro;

  LatLng? _minhaLocalizacao;
  LatLng? _destino;
  double? _distanciaKm;
  Set<Marker> _markers = {};

  static const MarkerId _idUsuario = MarkerId('usuario');
  static const MarkerId _idDestino = MarkerId('destino');

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Lógica
  // ---------------------------------------------------------------------------

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      // Minha localização
      final posicao = await _determinePosition();
      final minha = LatLng(posicao.latitude, posicao.longitude);

      // Destino (endereço via geocoding, ou ponto fixo)
      final destino = await _obterDestino();

      // Medir distância (em metros) e converter para km
      final metros = Geolocator.distanceBetween(
        minha.latitude,
        minha.longitude,
        destino.latitude,
        destino.longitude,
      );
      final km = metros / 1000;
      final textoDistancia = 'Distância de ${_formatarKm(km)} km';

      // Criar os Markers
      final markers = <Marker>{
        Marker(
          markerId: _idUsuario,
          position: minha,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(title: 'Você está aqui!', snippet: textoDistancia),
        ),
        Marker(
          markerId: _idDestino,
          position: destino,
          infoWindow: InfoWindow(title: widget.nomeDestino, snippet: textoDistancia),
        ),
      };

      if (!mounted) return;
      setState(() {
        _minhaLocalizacao = minha;
        _destino = destino;
        _distanciaKm = km;
        _markers = markers;
        _carregando = false;
      });
    } on _ErroLocalizacao catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erro = const _ErroLocalizacao(
          'Não foi possível obter sua localização. Tente novamente.',
          _TipoErro.outro,
        );
        _carregando = false;
      });
    }
  }

  /// Verifica serviço de localização e permissões antes de pedir a posição.
  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const _ErroLocalizacao(
        'O serviço de localização está desativado. Ative o GPS para continuar.',
        _TipoErro.servicoDesativado,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const _ErroLocalizacao(
          'A permissão de localização foi negada.',
          _TipoErro.permissaoNegada,
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const _ErroLocalizacao(
        'A permissão de localização foi negada permanentemente. '
            'Libere-a nas configurações do aplicativo.',
        _TipoErro.permissaoNegadaPermanente,
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  /// Tenta achar o destino pelo endereço (geocoding); se falhar, usa o ponto fixo.
  Future<LatLng> _obterDestino() async {
    final endereco = widget.enderecoDestino;
    if (endereco != null && endereco.trim().isNotEmpty) {
      try {
        final locations = await locationFromAddress(endereco);
        if (locations.isNotEmpty) {
          return LatLng(locations.first.latitude, locations.first.longitude);
        }
      } catch (_) {
        // Sem resultado / sem internet: cai no ponto fixo abaixo.
      }
    }
    return widget.destinoFixo;
  }

  String _formatarKm(double km) => km.toStringAsFixed(2).replaceAll('.', ',');

  /// Enquadra os dois pontos na tela e abre o balão do destino.
  Future<void> _ajustarCamera() async {
    final controller = _mapController;
    final minha = _minhaLocalizacao;
    final destino = _destino;
    if (controller == null || minha == null || destino == null) return;

    // Pequena espera para o mapa terminar de ser dimensionado.
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    try {
      final bounds = LatLngBounds(
        southwest: LatLng(
          minha.latitude < destino.latitude ? minha.latitude : destino.latitude,
          minha.longitude < destino.longitude ? minha.longitude : destino.longitude,
        ),
        northeast: LatLng(
          minha.latitude > destino.latitude ? minha.latitude : destino.latitude,
          minha.longitude > destino.longitude ? minha.longitude : destino.longitude,
        ),
      );
      await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
      await controller.showMarkerInfoWindow(_idDestino);
    } catch (_) {
      // Se não der para enquadrar, o mapa continua utilizável na posição inicial.
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.titulo,
          style: GoogleFonts.libreBaskerville(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.purple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator(color: Colors.purple))
          : _erro != null
          ? _buildErro(_erro!)
          : _buildMapa(),
    );
  }

  Widget _buildMapa() {
    final minha = _minhaLocalizacao!;
    final destino = _destino!;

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
          markers: _markers,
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.place, color: Colors.purple, size: 32),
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
                          '${_formatarKm(_distanciaKm!)} km de você',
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

  Widget _buildErro(_ErroLocalizacao erro) {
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
            if (erro.tipo == _TipoErro.servicoDesativado)
              _botao('Abrir configurações de localização', Geolocator.openLocationSettings),
            if (erro.tipo == _TipoErro.permissaoNegadaPermanente)
              _botao('Abrir configurações do app', Geolocator.openAppSettings),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(texto, style: GoogleFonts.libreBaskerville(fontWeight: FontWeight.bold)),
      ),
    );
  }
}