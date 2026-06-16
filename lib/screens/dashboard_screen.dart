import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hotel_provider.dart';
import '../widgets/tarjeta_habitacion.dart';
import '../models/enums.dart';
import 'nuevo_checkin_screen.dart';
import 'detalles_habitacion_screen.dart';
import 'nueva_habitacion_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _filtroSeleccionado = "Todas";

  String get _textoEncabezado {
    final ahora = DateTime.now();
    
    // Lógica de Fecha en Español (Mapeo manual para robustez)
    final dias = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"];
    final meses = [
      "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
      "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"
    ];
    
    final fecha = "${dias[ahora.weekday - 1]}, ${ahora.day} de ${meses[ahora.month - 1]}";

    // Lógica de Turno
    String turno;
    final hora = ahora.hour;
    if (hora >= 6 && hora < 14) {
      turno = "Turno Mañana";
    } else if (hora >= 14 && hora < 22) {
      turno = "Turno Tarde";
    } else {
      turno = "Turno Noche";
    }

    return "$fecha - $turno";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HotelProvider>(
      builder: (context, hotelProvider, child) {
        final habitaciones = hotelProvider.habitaciones;
        
        final habitacionesFiltradas = habitaciones.where((h) {
          if (_filtroSeleccionado == "Todas") return true;
          if (_filtroSeleccionado == "Ocupadas") return h.estado == EstadoHabitacion.OCUPADA;
          if (_filtroSeleccionado == "Disponibles") return h.estado == EstadoHabitacion.DISPONIBLE;
          if (_filtroSeleccionado == "Limpieza") return h.estado == EstadoHabitacion.LIMPIEZA;
          return true;
        }).toList();

        final ocupacionActual = habitaciones.where((h) => h.estado == EstadoHabitacion.OCUPADA).length;
        final totalHabitaciones = habitaciones.length;

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: CustomScrollView(
            slivers: [
              // Header con Título y Alerta
              SliverAppBar(
                floating: true,
                expandedHeight: 80,
                backgroundColor: Theme.of(context).colorScheme.surface,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recepción',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22,
                                ),
                          ),
                          Text(
                            _textoEncabezado,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_active_outlined),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Saldo Actual en Caja',
                              style: TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bs. ${hotelProvider.saldoActual.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              title: "Ocupación",
                              value: "$ocupacionActual/$totalHabitaciones",
                              subtitle: "Habitaciones ocupadas",
                              progress: totalHabitaciones > 0 ? ocupacionActual / totalHabitaciones : 0,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              context,
                              title: "Check-outs",
                              value: hotelProvider.checkoutsPendientesHoy.toString(),
                              subtitle: "Pendientes hoy",
                              color: const Color(0xFFFFDAD6),
                              textColor: const Color(0xFF93000A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: ["Todas", "Disponibles", "Ocupadas", "Limpieza"].map((filtro) {
                      bool isSelected = _filtroSeleccionado == filtro;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(filtro),
                          selected: isSelected,
                          onSelected: (val) {
                            setState(() => _filtroSeleccionado = filtro);
                          },
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                          labelStyle: TextStyle(
                            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final habitacion = habitacionesFiltradas[index];
                    final estadia = hotelProvider.estadiasActivas.cast<dynamic>().firstWhere(
                      (e) => e.habitacion.numero == habitacion.numero,
                      orElse: () => null,
                    );
                    
                    bool tieneAlerta = false;
                    if (estadia != null) {
                      tieneAlerta = DateTime.now().isAfter(estadia.fechaHoraLimiteSalida);
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: TarjetaHabitacion(
                        habitacion: habitacion,
                        nombreHuesped: estadia?.huespedes.first.nombre,
                        tieneAlerta: tieneAlerta,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetallesHabitacionScreen(habitacion: habitacion),
                            ),
                          );
                        },
                        onAddCheckInTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NuevoCheckInScreen(habitacion: habitacion),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: habitacionesFiltradas.length,
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NuevaHabitacionScreen()),
              );
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Agregar Habitación", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Widget _buildMetricCard(BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    double? progress,
    Color? color,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: textColor ?? Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: textColor ?? Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (progress != null) ...[
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              color: Theme.of(context).colorScheme.secondary,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
            const SizedBox(height: 4),
          ],
          Text(subtitle, style: TextStyle(color: textColor?.withOpacity(0.7) ?? Colors.grey[500], fontSize: 10)),
        ],
      ),
    );
  }
}
