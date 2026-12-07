
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ciclo_menstrual/pages/sintomas_page.dart';
import 'package:ciclo_menstrual/pages/home_fixed.dart';
import 'package:ciclo_menstrual/pages/localizacao.dart';
import 'package:provider/provider.dart';
import 'package:ciclo_menstrual/provider/usuario_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<UsuarioProvider>();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),

          Text(
            usuario.nome.isEmpty
                ? 'Bem-vinda!'
                : 'Olá, ${usuario.nome}!',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),

          Container(
            margin: const EdgeInsets.symmetric(
              vertical: 20,
              horizontal: 25,
            ),
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              children: [
                _buildCicloCircular(),
                const SizedBox(height: 35),
                _buildGraficoHormonal(),
                const SizedBox(height: 15),
                Text(
                  "Níveis subindo: Prepare-se para a fase Lútea.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    color: Colors.purple[300],
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          _buildGridSintomas(),

          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return SintomasPage();
                    },
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                const Color.fromRGBO(173, 51, 193, 1.0),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                minimumSize: const Size(double.infinity, 30),
              ),
              child: Text(
                "+Registrar Sintomas",
                style: GoogleFonts.libreBaskerville(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCicloCircular() {
    return SizedBox(
      width: 220,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 200,
            height: 200,
            child: CircularProgressIndicator(
              value: 0.5,
              strokeWidth: 17,
              backgroundColor: Colors.pink[100],
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.purple[200]!,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Dia",
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
              Text(
                "18",
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              Text(
                "31 mar",
                style: GoogleFonts.poppins(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildGraficoHormonal() {
    return SizedBox(
      height: 100,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: [
                FlSpot(0, 1),
                FlSpot(1.5, 3),
                FlSpot(3, 1.5),
              ],
              isCurved: true,
              barWidth: 4,
              color: Colors.purple[100],
              belowBarData: BarAreaData(
                show: true,
                color: Colors.purple[100]!.withOpacity(0.2),
              ),
              dotData: FlDotData(show: false),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildGridSintomas() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _itemSintoma(Icons.water_drop, "Fluxo"),
        _itemSintoma(Icons.flash_on, "Cólica"),
        _itemSintoma(Icons.sentiment_dissatisfied, "Humor"),
        _itemSintoma(Icons.opacity, "Muco"),
      ],
    );
  }

  Widget _itemSintoma(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: Colors.purple[200],
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.roboto(
            color: Colors.purple[400],
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
