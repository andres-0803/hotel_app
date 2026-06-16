import 'enums.dart';

class Habitacion {
  final String numero;
  final TipoHabitacion tipo;
  EstadoHabitacion estado;
  final double tarifaBaseBs;
  final int capacidadMaxima;

  Habitacion({
    required this.numero,
    required this.tipo,
    required this.estado,
    required this.tarifaBaseBs,
    required this.capacidadMaxima,
  });

  Habitacion copyWith({
    String? numero,
    TipoHabitacion? tipo,
    EstadoHabitacion? estado,
    double? tarifaBaseBs,
    int? capacidadMaxima,
  }) {
    return Habitacion(
      numero: numero ?? this.numero,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      tarifaBaseBs: tarifaBaseBs ?? this.tarifaBaseBs,
      capacidadMaxima: capacidadMaxima ?? this.capacidadMaxima,
    );
  }
}
