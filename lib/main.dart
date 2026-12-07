import 'package:ciclo_menstrual/pages/home_fixed.dart';
import 'package:ciclo_menstrual/provider/hospital_provider.dart';
import 'package:ciclo_menstrual/provider/lembrete_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
      MultiProvider(providers: [
        ChangeNotifierProvider(create: (_) => HospitalProvider()),
        ChangeNotifierProvider(create: (_) => LembreteProvider()),
      ],
      child: const MaterialApp(
          home:HomeFixed(),
          debugShowCheckedModeBanner: false
      ),
    ),
  );
}
