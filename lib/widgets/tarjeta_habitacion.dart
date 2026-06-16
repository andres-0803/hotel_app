import 'package:flutter/material.dart';
import '../models/habitacion.dart';
import '../models/enums.dart';

class TarjetaHabitacion extends StatelessWidget {
  final Habitacion habitacion;
  final String? nombreHuesped;
  final bool tieneAlerta;
  final VoidCallback onTap;
  final VoidCallback? onAddCheckInTap;

  const TarjetaHabitacion({
    super.key,
    required this.habitacion,
    this.nombreHuesped,
    this.tieneAlerta = false,
    required this.onTap,
    this.onAddCheckInTap,
  });

  Color _getColorEstado() {
    switch (habitacion.estado) {
      case EstadoHabitacion.DISPONIBLE:
        return const Color(0xFFCBEBCA); // Verde
      case EstadoHabitacion.OCUPADA:
        return const Color(0xFFBFE8FF); // Azul/Gris
      case EstadoHabitacion.LIMPIEZA:
        return const Color(0xFFF9E79F); // Amarillo
      case EstadoHabitacion.MANTENIMIENTO:
        return const Color(0xFFE5E1E7); // Gris
    }
  }

  IconData _getIconoFondo() {
    switch (habitacion.estado) {
      case EstadoHabitacion.LIMPIEZA:
        return Icons.cleaning_services_outlined;
      case EstadoHabitacion.MANTENIMIENTO:
        return Icons.build_outlined;
      default:
        return Icons.bed_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool esLimpieza = habitacion.estado == EstadoHabitacion.LIMPIEZA;
    final Color colorEstado = _getColorEstado();

    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 0.5,
        color: esLimpieza ? const Color(0xFFFFF9C4) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Icono de fondo con transparencia
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(
                  _getIconoFondo(),
                  size: 100,
                  color: Colors.grey.withOpacity(0.05),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Lado Izquierdo: Datos
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                habitacion.numero,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1C1B1F),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorEstado,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  habitacion.estado.name,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1C1B1F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${habitacion.tipo.name} • ${habitacion.capacidadMaxima} pers",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (habitacion.estado == EstadoHabitacion.OCUPADA)
                            Row(
                              children: [
                                const Icon(Icons.person_outline, size: 16, color: Colors.blueGrey),
                                const SizedBox(width: 4),
                                Text(
                                  nombreHuesped ?? 'Huésped desconocido',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            )
                          else if (habitacion.estado == EstadoHabitacion.DISPONIBLE)
                            Text(
                              "Bs. ${habitacion.tarifaBaseBs.toStringAsFixed(0)}/noche",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF003345),
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    // Lado Derecho: Alertas y Acciones
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (tieneAlerta)
                          const Icon(Icons.warning_rounded, color: Colors.red, size: 28),
                        if (habitacion.estado == EstadoHabitacion.DISPONIBLE && onAddCheckInTap != null)
                          GestureDetector(
                            onTap: onAddCheckInTap,
                            child: Container(
                              margin: const EdgeInsets.only(top: 20),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                shape: BoxBoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Barra de progreso inferior para Limpieza
              if (esLimpieza)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 4,
                    color: const Color(0xFFFBC02D).withOpacity(0.3),
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 100, // Simulación de progreso
                      color: const Color(0xFFFBC02D),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper para evitar error de BoxShape si se usa incorrectamente
class BoxBoxShape {
  static const BoxShape circle = BoxShape.circle;
}
