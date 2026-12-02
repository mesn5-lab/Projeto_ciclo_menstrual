import 'package:flutter/material.dart';
import 'package:ciclo_menstrual/domain/lembretes.dart';

class LembreteProvider extends ChangeNotifier{
  List<Lembretes> importantes = [];

  addImportante(Lembretes lembrete){
    importantes.add(lembrete);
    notifyListeners();
  }

  removeImportante(Lembretes lembrete){
    importantes.removeWhere((l) => l.medicamento == lembrete.medicamento);
    notifyListeners();
  }

  isImportante(Lembretes lembrete){
    for(var l in importantes){
      if(l.medicamento == lembrete.medicamento){
        return true;
      }
    }
    return false;
  }
}