import 'huesped.dart';
import 'habitacion.dart';
import 'cargo_extra.dart';
import 'historial_cambio.dart';

class Estadia {
  final String id;
  Habitacion habitacion;
  final List<Huesped> huespedes;
  final DateTime fechaHoraIngresoReal;
  DateTime fechaHoraLimiteSalida;
  DateTime? fechaHoraSalidaReal;
  double tarifaPactadaActualBs;
  final List<CargoExtra> consumos;
  final List<HistorialCambio> historialCambios;
  bool checkOutCompletado;

  Estadia({
    required this.id,
    required this.habitacion,
    required this.huespedes,
    required this.fechaHoraIngresoReal,
    required this.fechaHoraLimiteSalida,
    this.fechaHoraSalidaReal,
    required this.tarifaPactadaActualBs,
    List<CargoExtra>? consumos,
    List<HistorialCambio>? historialCambios,
    this.checkOutCompletado = false,
  })  : consumos = consumos ?? [],
        historialCambios = historialCambios ?? [];

  double get totalConsumos => consumos.fold(0, (sum, item) => sum + item.montoBs);
  
  void agregarExtra(CargoExtra extra) {
    consumos.add(extra);
  }

  void cambiarHabitacion(Habitacion nueva, double nuevaTarifa, String motivo) {
    historialCambios.add(HistorialCambio(
      numeroHabitacionAnterior: habitacion.numero,
      tarifaAnteriorBs: tarifaPactadaActualBs,
      fechaHoraCambio: DateTime.now(),
      motivo: motivo,
    ));
    habitacion = nueva;
    tarifaPactadaActualBs = nuevaTarifa;
  }
}
