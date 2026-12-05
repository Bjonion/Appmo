String formatearPesos(num valor) {
  final digitos = valor.round().toString();
  final grupos = <String>[];

  for (var fin = digitos.length; fin > 0; fin -= 3) {
    var inicio = fin - 3;
    if (inicio < 0) {
      inicio = 0;
    }
    grupos.insert(0, digitos.substring(inicio, fin));
  }

  return r'$ ' + grupos.join('.');
}
