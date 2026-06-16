import 'habitacion.dart';

class Reserva {
  final String id;
  final String nombreCliente;
  final String celular;
  final DateTime fechaLlegada;
  final String estadoReserva;
  final Habitacion habitacion;

  Reserva({
    required this.id,
    required this.nombreCliente,
    required this.celular,
    required this.fechaLlegada,
    required this.estadoReserva,
    required this.habitacion,
  });
}
