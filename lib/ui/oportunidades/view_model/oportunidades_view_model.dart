import 'package:flutter/foundation.dart';
import 'package:appflutter/domain/models/oportunidad.dart';
import 'package:appflutter/data/repository/oportunidades_repository.dart';

class OportunidadesViewModel extends ChangeNotifier {
  OportunidadesViewModel(this._repository);
  final OportunidadesRepository _repository;
  List<Oportunidad> get oportunidades => _repository.consultar();
  void guardar(Oportunidad resultado, {Oportunidad? anterior}) {
    _repository.guardar(resultado, anterior: anterior);
    notifyListeners();
  }
}
