import 'package:ciclo_menstrual/pages/home_fixed.dart';
import 'package:ciclo_menstrual/provider/hospital_provider.dart';
import 'package:ciclo_menstrual/provider/lembrete_provider.dart';
import 'package:ciclo_menstrual/provider/usuario_provider.dart';
import 'package:ciclo_menstrual/pages/loginPage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HospitalProvider()),
        ChangeNotifierProvider(create: (_) => LembreteProvider()),
        ChangeNotifierProvider(create: (_) => UsuarioProvider()),
      ],
      child: const MaterialApp(
        home: LoginPage(),
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}
