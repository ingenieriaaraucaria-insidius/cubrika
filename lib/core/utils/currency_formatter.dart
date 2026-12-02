/// Formatea enteros/números a moneda chilena estándar: $48.000
String formatoClp(num valor) {
  final entero = valor.round();
  final negativo = entero < 0;
  final digitos = entero.abs().toString();
  final buffer = StringBuffer();

  for (int i = 0; i < digitos.length; i++) {
    final desdeFinal = digitos.length - i;
    if (i > 0 && desdeFinal % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digitos[i]);
  }

  return '${negativo ? '-' : ''}\$${buffer.toString()}';
}

/// Formatea cantidades de cubicación con coma decimal chilena: 15,60
String formatoCantidad(double valor, {int decimales = 2}) {
  return valor.toStringAsFixed(decimales).replaceAll('.', ',');
}

/// Formatea porcentajes (ej: 0.35 -> 35%)
String formatoPorcentaje(double factor) {
  final pct = factor * 100;
  if (pct == pct.roundToDouble()) {
    return '${pct.round()}%';
  }
  return '${pct.toStringAsFixed(1).replaceAll('.', ',')}%';
}