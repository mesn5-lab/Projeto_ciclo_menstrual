import 'package:ciclo_menstrual/domain/lembretes.dart';
import 'package:ciclo_menstrual/provider/lembrete_provider.dart';
import 'package:ciclo_menstrual/widget/container_lembretes.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LembretesImportantesPage extends StatefulWidget {
  const LembretesImportantesPage({super.key});

  @override
  State<LembretesImportantesPage> createState() => _LembretesImportantesPageState();
}

class _LembretesImportantesPageState extends State<LembretesImportantesPage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //ícone de voltar e título
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: Color.fromRGBO(157, 88, 209, 1.0),
                  size: 30,
                ),
                onPressed: () {
                  //voltar para a tela de lembretes
                  Navigator.pop(context);
                },
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 13),
                  child: Text(
                    "Lembretes importantes",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.libreBaskerville(
                      color: const Color.fromRGBO(157, 88, 209, 1),
                      fontSize: 26,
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

          // Lista lida do Provider
          Consumer<LembreteProvider>(
            builder: (context, provider, child) {
              List<Lembretes> listaLembretes = provider.importantes;

              if (listaLembretes.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "Nenhum lembrete importante marcado",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.libreBaskerville(
                        fontSize: 18,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: listaLembretes.length,
                itemBuilder: (context, i) {
                  return ContainerLembretes(
                    lembretes: listaLembretes[i],
                    aoDeletar: () {
                      // desmarca o lembrete; o Consumer atualiza a tela
                      provider.removeImportante(listaLembretes[i]);
                    },
                    aoEditar: () {},
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}