class MovimientoCaja {
  final String id;
  final double montoBs;
  final String tipo; // "INGRESO" o "EGRESO"
  final String categoria;
  final String metodoPago;
  final String conceptoManual;
  final DateTime fechaHora;

  MovimientoCaja({
    required this.id,
    required this.montoBs,
    required this.tipo,
    required this.categoria,
    required this.metodoPago,
    required this.conceptoManual,
    required this.fechaHora,
  });
}
