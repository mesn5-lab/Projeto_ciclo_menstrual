import 'package:ciclo_menstrual/pages/cadastro_page.dart';
import 'package:ciclo_menstrual/pages/loginPage.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class TelaLocalizacao extends StatefulWidget {
   const TelaLocalizacao({super.key});

   @override
   State<TelaLocalizacao> createState() => _TelaLocalizacaoState();
}

class _TelaLocalizacaoState extends State<TelaLocalizacao> {

   GoogleMapController? _mapController;

   LatLng _location = const LatLng(-9.745403224347099, -36.63123632390604);

   Set<Marker> _markers = {};

   bool _carregando = false;

   Future<void> obterLocalizacao() async {
      setState(() {
         _carregando = true;
      });

      try {
         bool servicoAtivo =
         await Geolocator.isLocationServiceEnabled();

         if (!servicoAtivo) {
            throw Exception('Ative a localização do celular.');
         }

         LocationPermission permissao =
         await Geolocator.checkPermission();

         if (permissao == LocationPermission.denied) {
            permissao = await Geolocator.requestPermission();
         }

         if (permissao == LocationPermission.denied ||
             permissao == LocationPermission.deniedForever) {
            throw Exception('Permissão de localização não concedida.');
         }

         Position posicao = await Geolocator.getCurrentPosition();

         LatLng novaLocalizacao = LatLng(
            posicao.latitude,
            posicao.longitude,
         );

         setState(() {
            _location = novaLocalizacao;

            _markers = {
               Marker(
                  markerId: const MarkerId('minha_localizacao'),
                  position: novaLocalizacao,
                  infoWindow: const InfoWindow(
                     title: 'Minha localização',
                  ),
               ),
            };
         });

         _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(novaLocalizacao, 16),
         );
      } catch (e) {
         if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text(e.toString())),
            );
         }
      } finally {
         if (mounted) {
            setState(() {
               _carregando = false;
            });
         }
      }
   }

   @override
   Widget build(BuildContext context) {
      return Scaffold(
         backgroundColor: const Color(0xFFD8B4E2),

         body: SizedBox.expand(
            child: Stack(
               children: [
                  Container(
                     color: const Color(0xFFD8B4E2),
                  ),

                  Positioned(
                     top: 0,
                     left: 0,
                     right: 0,
                     child: IgnorePointer(
                        child: Image.asset(
                           'assets/images/topo.png',
                           fit: BoxFit.cover,
                        ),
                     ),
                  ),

                  Positioned(
                     bottom: 0,
                     left: 0,
                     right: 0,
                     child: IgnorePointer(
                        child: Image.asset(
                           'assets/images/rodape.png',
                           fit: BoxFit.cover,
                        ),
                     ),
                  ),

                  Center(
                     child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                           const Text(
                              'Informe sua localização',
                              style: TextStyle(
                                 fontSize: 20,
                                 fontWeight: FontWeight.bold,
                              ),
                           ),

                           const SizedBox(height: 20),

                           Container(
                              height: 300,
                              width: MediaQuery.of(context).size.width - 40,
                              decoration: BoxDecoration(
                                 borderRadius: BorderRadius.circular(20),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: GoogleMap(
                                 mapType: MapType.normal,
                                 initialCameraPosition: CameraPosition(
                                    target: _location,
                                    zoom: 14,
                                 ),
                                 markers: _markers,
                                 onMapCreated: (controller) {
                                    _mapController = controller;
                                 },
                              ),
                           ),

                           const SizedBox(height: 20),

                           ElevatedButton(
                              onPressed:
                              _carregando ? null : obterLocalizacao,
                              child: Text(
                                 _carregando
                                     ? 'Buscando localização...'
                                     : 'Usar minha localização',
                              ),
                           ),
                           const SizedBox(height: 12),

                           ElevatedButton(
                              onPressed: _markers.isEmpty
                                 ? null
                                 : (){
                                 ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Localização confirmada com sucesso!!"),
                                 ),
                                 );

                                 Navigator.pushReplacement(
                                     context,
                                     MaterialPageRoute(
                                         builder: (context) => const CadastroPage(),
                                     ),
                                 );
                              },
                              child: const Text('Confirmar localização'),
                           )
                        ],
                     ),
                  ),
               ],
            ),
         ),
      );
   }
}
