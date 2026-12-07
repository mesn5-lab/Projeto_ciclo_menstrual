import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum TipoErro {
  servicoDesativado,
  permissaoNegada,
  permissaoNegadaPermanente,
  outro,
}

class ErroLocalizacao implements Exception {
  final String mensagem;
  final TipoErro tipo;

  const ErroLocalizacao(this.mensagem, this.tipo);
}

/// Guarda o estado da tela de distância até o hospital.
/// A tela só observa (context.watch) e chama [carregar].
class HospitalProvider extends ChangeNotifier {
  static const MarkerId idUsuario = MarkerId('usuario');
  static const MarkerId idDestino = MarkerId('destino');

  bool carregando = false;
  ErroLocalizacao? erro;
  LatLng? minhaLocalizacao;
  LatLng? destino;
  double? distanciaKm;
  Set<Marker> markers = {};

  String formatarKm(double km) => km.toStringAsFixed(2).replaceAll('.', ',');

  Future<void> carregar({
    required String nomeDestino,
    required LatLng destinoFixo,
    String? enderecoDestino,
  }) async {
    if (carregando) return;

    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final posicao = await _determinePosition();
      final minha = LatLng(posicao.latitude, posicao.longitude);

      final dest = await _obterDestino(enderecoDestino, destinoFixo);

      final metros = Geolocator.distanceBetween(
        minha.latitude,
        minha.longitude,
        dest.latitude,
        dest.longitude,
      );
      final km = metros / 1000;
      final textoDistancia = 'Distância de ${formatarKm(km)} km';

      minhaLocalizacao = minha;
      destino = dest;
      distanciaKm = km;
      markers = {
        Marker(
          markerId: idUsuario,
          position: minha,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(
            title: 'Você está aqui!',
            snippet: textoDistancia,
          ),
        ),
        Marker(
          markerId: idDestino,
          position: dest,
          infoWindow: InfoWindow(title: nomeDestino, snippet: textoDistancia),
        ),
      };
    } on ErroLocalizacao catch (e) {
      erro = e;
    } catch (_) {
      erro = const ErroLocalizacao(
        'Não foi possível obter sua localização. Tente novamente.',
        TipoErro.outro,
      );
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  Future<Position> _determinePosition() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      throw const ErroLocalizacao(
        'O serviço de localização está desativado. Ative o GPS para continuar.',
        TipoErro.servicoDesativado,
      );
    }

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        throw const ErroLocalizacao(
          'A permissão de localização foi negada.',
          TipoErro.permissaoNegada,
        );
      }
    }

    if (permissao == LocationPermission.deniedForever) {
      throw const ErroLocalizacao(
        'A permissão de localização foi negada permanentemente. '
            'Libere-a nas configurações do aplicativo.',
        TipoErro.permissaoNegadaPermanente,
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  /// Tenta achar o destino pelo endereço; se falhar, usa a coordenada fixa.
  Future<LatLng> _obterDestino(String? endereco, LatLng destinoFixo) async {
    if (endereco != null && endereco.trim().isNotEmpty) {
      try {
        final locais = await locationFromAddress(endereco);
        if (locais.isNotEmpty) {
          return LatLng(locais.first.latitude, locais.first.longitude);
        }
      } catch (_) {
        // Sem resultado ou sem internet: usa o ponto fixo.
      }
    }
    return destinoFixo;
  }
}