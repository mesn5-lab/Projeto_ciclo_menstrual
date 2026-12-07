import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ciclo_menstrual/pages/home_fixed.dart';
import 'package:ciclo_menstrual/db/usuario_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => UsuarioProvider(),
      child: MaterialApp(
        home: HomeFixed(),
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}
