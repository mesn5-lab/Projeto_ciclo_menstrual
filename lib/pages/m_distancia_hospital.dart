import 'package:ciclo_menstrual/provider/hospital_provider.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class MapaDistanciaPage extends StatefulWidget {
  final String titulo;

  const MapaDistanciaPage({
    super.key,
    required this.titulo,
  });

  @override
  State<MapaDistanciaPage> createState() => _MapaDistanciaPageState();
}

class _MapaDistanciaPageState extends State<MapaDistanciaPage> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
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
    return context.read<HospitalProvider>().carregarTodos();
  }

  /// Move a câmera direto para o hospital selecionado com zoom aproximado.
  Future<void> _ajustarCamera(HospitalComDistancia alvo) async {
    final controller = _mapController;
    if (controller == null) return;

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(alvo.posicao, 16),
    );
    await controller.showMarkerInfoWindow(MarkerId(alvo.hospital.nome));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HospitalProvider>();
    final aindaSemDados =
        provider.selecionado == null || provider.minhaLocalizacao == null;

    Widget corpo;
    if (provider.carregando || (provider.erro == null && aindaSemDados)) {
      corpo = const Center(
        child: CircularProgressIndicator(color: Colors.purple),
      );
    } else if (provider.erro != null) {
      corpo = _buildErro(provider.erro!);
    } else {
      corpo = _buildConteudo(provider);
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

  Widget _buildConteudo(HospitalProvider provider) {
    final selecionado = provider.selecionado!;

    return Stack(
      children: [
        // Mapa em tela cheia com visão realista (satélite + nomes de ruas)
        GoogleMap(
          mapType: MapType.hybrid, // Use MapType.normal se preferir o mapa padrão de ruas
          initialCameraPosition: CameraPosition(
            target: selecionado.posicao,
            zoom: 16,
          ),
          markers: provider.markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          padding: const EdgeInsets.only(bottom: 220),
          onMapCreated: (controller) {
            _mapController = controller;
            _ajustarCamera(selecionado);
          },
        ),

        // Gaveta deslizável com a lista de hospitais
        DraggableScrollableSheet(
          initialChildSize: 0.32,
          minChildSize: 0.18,
          maxChildSize: 0.65,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Barrinha visual de arrastar
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Hospitais próximos',
                        style: GoogleFonts.libreBaskerville(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: provider.hospitais.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = provider.hospitais[index];
                        final isSelecionado =
                            selecionado.hospital.nome == item.hospital.nome;
                        final isFav = provider.ehFavorito(item.hospital.nome);

                        return ListTile(
                          selected: isSelecionado,
                          selectedTileColor: Colors.purple.shade50,
                          leading: Icon(
                            Icons.local_hospital,
                            color: isSelecionado ? Colors.purple : Colors.grey,
                          ),
                          title: Text(
                            item.hospital.nome,
                            style: GoogleFonts.libreBaskerville(
                              fontWeight: isSelecionado
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${provider.formatarKm(item.distanciaKm)} km de você'
                                '${index == 0 ? ' • Mais próximo' : ''}',
                            style: GoogleFonts.libreBaskerville(fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.purple : Colors.grey,
                            ),
                            onPressed: () {
                              provider.alternarFavorito(item.hospital.nome);
                            },
                          ),
                          onTap: () {
                            provider.selecionarHospital(item);
                            _ajustarCamera(item);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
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