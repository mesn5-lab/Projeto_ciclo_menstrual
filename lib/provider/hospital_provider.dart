import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Hospital {
  final String nome;
  final String endereco;
  final LatLng? destinoFixo;

  const Hospital({
    required this.nome,
    required this.endereco,
    this.destinoFixo,
  });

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

class HospitalComDistancia {
  final Hospital hospital;
  final LatLng posicao;
  final double distanciaKm;

  const HospitalComDistancia({
    required this.hospital,
    required this.posicao,
    required this.distanciaKm,
  });
}

class HospitalProvider extends ChangeNotifier {
  static const MarkerId idUsuario = MarkerId('usuario');

  bool carregando = false;
  ErroLocalizacao? erro;
  LatLng? minhaLocalizacao;

  List<HospitalComDistancia> hospitais = [];
  HospitalComDistancia? selecionado;
  final Set<String> _favoritos = {};
  Set<Marker> markers = {};

  String formatarKm(double km) => km.toStringAsFixed(2).replaceAll('.', ',');

  bool ehFavorito(String nome) => _favoritos.contains(nome);

  Future<void> carregarTodos({List<Hospital> lista = Hospital.todos}) async {
    if (carregando) return;

    carregando = true;
    erro = null;
    notifyListeners();

    try {
      final posicao = await _determinePosition();
      final minha = LatLng(posicao.latitude, posicao.longitude);

      final resolvidos = <HospitalComDistancia>[];

      for (final h in lista) {
        final coord = await _obterCoordenada(h);
        if (coord == null) continue;

        final metros = Geolocator.distanceBetween(
          minha.latitude,
          minha.longitude,
          coord.latitude,
          coord.longitude,
        );

        resolvidos.add(
          HospitalComDistancia(
            hospital: h,
            posicao: coord,
            distanciaKm: metros / 1000,
          ),
        );
      }

      if (resolvidos.isEmpty) {
        throw const ErroLocalizacao(
          'Não foi possível localizar os hospitais próximos.',
          TipoErro.outro,
        );
      }

      // Ordena do mais próximo para o mais distante
      resolvidos.sort((a, b) => a.distanciaKm.compareTo(b.distanciaKm));

      minhaLocalizacao = minha;
      hospitais = resolvidos;
      selecionado = resolvidos.first; // Já começa no mais próximo
      _atualizarMarkers();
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

  void selecionarHospital(HospitalComDistancia item) {
    selecionado = item;
    _atualizarMarkers();
    notifyListeners();
  }

  void alternarFavorito(String nomeHospital) {
    if (_favoritos.contains(nomeHospital)) {
      _favoritos.remove(nomeHospital);
    } else {
      _favoritos.add(nomeHospital);
    }
    notifyListeners();
  }

  void _atualizarMarkers() {
    final minha = minhaLocalizacao;
    if (minha == null) return;

    final novosMarkers = <Marker>{
      Marker(
        markerId: idUsuario,
        position: minha,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Você está aqui!'),
      ),
    };

    for (final item in hospitais) {
      final isSelecionado = selecionado?.hospital.nome == item.hospital.nome;
      novosMarkers.add(
        Marker(
          markerId: MarkerId(item.hospital.nome),
          position: item.posicao,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isSelecionado
                ? BitmapDescriptor.hueViolet
                : BitmapDescriptor.hueRed,
          ),
          infoWindow: InfoWindow(
            title: item.hospital.nome,
            snippet: '${formatarKm(item.distanciaKm)} km de você',
          ),
          onTap: () => selecionarHospital(item),
        ),
      );
    }

    markers = novosMarkers;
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

  Future<LatLng?> _obterCoordenada(Hospital h) async {
    if (h.destinoFixo != null) return h.destinoFixo;

    if (h.endereco.trim().isNotEmpty) {
      try {
        final locais = await locationFromAddress(h.endereco);
        if (locais.isNotEmpty) {
          return LatLng(locais.first.latitude, locais.first.longitude);
        }
      } catch (_) {
        // Ignora se falhar o geocoding deste item
      }
    }
    return null;
  }
}