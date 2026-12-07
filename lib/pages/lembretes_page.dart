import 'package:ciclo_menstrual/db/fake_db_lembretes.dart';
import 'package:ciclo_menstrual/domain/lembretes.dart';
import 'package:ciclo_menstrual/pages/mapa_farmacia.dart';
import 'package:ciclo_menstrual/widget/container_lembretes.dart';
import 'package:ciclo_menstrual/db/LembretesDao.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ciclo_menstrual/provider/lembrete_provider.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ciclo_menstrual/pages/lembretes_importantes.dart';

import 'home_fixed.dart';
//
class LembretesPage extends StatefulWidget {
  final Lembretes? lembretes; //final define que o valor é imutável, ? diz que a variável pode ficar vazia sem interferir no código
  const LembretesPage({super.key, this.lembretes});

  @override
  State<LembretesPage> createState() => _LembretesPage();
}

class _LembretesPage extends State<LembretesPage>{
  //List<Lembretes> listaLembretes = [];
  late Future<List<Lembretes>> futureListaLembretes;

  @override
  //método executado apenas na hora de criação, para fazer configurações iniciais
  void initState() {
    super.initState();
    loadData(); //busca os dados, é uma tarefa assíncrona
  }

  loadData() async {
    //a tarefa assíncrona vai até o banco de dados, puxa todas as linhas da tabela e joga nas variáveis
    futureListaLembretes = LembretesDao().listarLembretes();
    await Future.delayed(Duration(seconds: 2)); //cria uma pausa forçada
    setState(() { //serve pra preencher a tela, quando há atualização
    });
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Os serviços de localização estão desativados.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('A permissão de localização foi negada.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'A permissão de localização foi negada permanentemente.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }
  @override
  Widget build(BuildContext context){
   // final listaLembretes = FakeDatabase_Lembretes.listaLembretes;

    return SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //Ícone de voltar e título
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 13),
                    child: Text(
                      "Lembretes",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.libreBaskerville(
                        color: const Color.fromRGBO(157, 88, 209, 1),
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        shadows: [Shadow(color: Colors.black26, blurRadius: 4.0)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            FutureBuilder(
              future: futureListaLembretes,
              builder: (context, snapshot){
                if(snapshot.hasData){
                  List<Lembretes> listaLembretes = snapshot.requireData;
                  return  buildListView(listaLembretes);
                }

                return Center(child: CircularProgressIndicator());
              }
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: 350,
              height: 80,
              child: ElevatedButton( //botão mais dinâmico
                onPressed: () {},
                style: ElevatedButton.styleFrom(//define as configurações visuais do botão, centralizando-as
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text(
                  "Adicionar lembrete",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: 350,
              height: 80,
              child: ElevatedButton( //botão mais dinâmico
                onPressed: () async {
                  var myPosition = await _determinePosition();
                  LatLng myLocation = LatLng(myPosition.latitude, myPosition.longitude);
                  LatLng locationFarmacia = LatLng(-9.751485276907383, -36.65879970224245);

                  // Medir distância (resultado em METROS)
                  double distance = Geolocator.distanceBetween(
                    myLocation.latitude,
                    myLocation.longitude,
                    locationFarmacia.latitude,
                    locationFarmacia.longitude,
                  );
                  // Converter p/ km
                  double distanceInKm = distance / 1000;

                  Set<Marker> markers = {
                    Marker(
                      markerId: MarkerId('1'),
                      position: myLocation,
                      infoWindow: InfoWindow(title: 'Você está aqui!'),
                    ),
                    Marker(
                      markerId: MarkerId('2'),
                      position: locationFarmacia,
                      infoWindow: InfoWindow(
                        title: 'Farmácia',
                        snippet: 'Distância de ${distanceInKm.toStringAsFixed(2)} km',
                      ),
                    ),
                  };

                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) {
                            return MapFarmacia(
                              location: myLocation,
                              markers: markers,
                            );
                          }
                      )
                  );
                },
                style: ElevatedButton.styleFrom(//define as configurações visuais do botão, centralizando-as
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text(
                  "Farmácias",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: 350,
              height: 80,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return HomeFixed(child: LembretesImportantesPage());

                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text(
                  "Importantes",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.libreBaskerville(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
    );

  }

  buildListView(listaLembretes){
    return ListView.builder(
      // Num de repeticoes
      itemCount: listaLembretes.length,
      // Children
      itemBuilder: (context, i) {
        return ContainerLembretes(lembretes: listaLembretes[i], aoDeletar: () {}, aoEditar: () {},);
      },
    );
  }
}