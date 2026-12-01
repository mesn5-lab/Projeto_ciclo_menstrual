import 'package:flutter/material.dart';
import 'package:ciclo_menstrual/domain/lembretes.dart';

class LembreteProvider extends ChangeNotifier{
  List<Lembretes> lembretes = [];


}

/*List<Lembrete> lembretes = [];

  addLembrete(Lembrete lembrete) {
    lembretes.add(lembrete);
    notifyListeners();
  }

  isLembrete(Lembrete lembrete) {
    for (var l in lembretes) {
      if (l.id == lembrete.id) {
        return true;
      }
    }

    return false;
  }
}*/