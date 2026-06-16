import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hotel_provider.dart';
import '../models/estadia.dart';
import '../models/habitacion.dart';
import '../models/enums.dart';

class HuespedesScreen extends StatefulWidget {
  const HuespedesScreen({super.key});

  @override
  State<HuespedesScreen> createState() => _HuespedesScreenState();
}

class _HuespedesScreenState extends State<HuespedesScreen> {
  String _query = "";

  void _abrirModalCambioHabitacion(BuildContext context, Estadia estadia) {
    final hotelProvider = context.read<HotelProvider>();
    Habitacion? nuevaHabitacionSeleccionada;
    final tarifaController = TextEditingController();
    final motivoController = TextEditingController();
    bool registrarCaja = false;

    // Habitaciones disponibles (excluyendo la actual)
    final disponibles = hotelProvider.habitaciones
        .where((h) => h.estado == EstadoHabitacion.DISPONIBLE)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          double diferencia = 0;
          if (nuevaHabitacionSeleccionada != null) {
            double nuevaTarifa = double.tryParse(tarifaController.text) ?? 0;
            diferencia = nuevaTarifa - estadia.tarifaPactadaActualBs;
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Cambio de Habitación",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                
                // Resumen Actual
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(estadia.huespedes.first.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        "Actual: Hab ${estadia.habitacion.numero} • Bs. ${estadia.tarifaPactadaActualBs.toStringAsFixed(2)}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Selector Nueva Habitación
                DropdownButtonFormField<Habitacion>(
                  decoration: const InputDecoration(
                    labelText: "Nueva Habitación",
                    border: OutlineInputBorder(),
                  ),
                  items: disponibles.map((h) {
                    return DropdownMenuItem(
                      value: h,
                      child: Text("Hab ${h.numero} (${h.tipo.name})"),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setModalState(() {
                      nuevaHabitacionSeleccionada = val;
                      if (val != null) {
                        tarifaController.text = val.tarifaBaseBs.toStringAsFixed(0);
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Nueva Tarifa
                TextField(
                  controller: tarifaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Nueva Tarifa Pactada",
                    border: OutlineInputBorder(),
                    prefixText: "Bs. ",
                  ),
                  onChanged: (_) => setModalState(() {}),
                ),
                const SizedBox(height: 16),

                // Motivo
                TextField(
                  controller: motivoController,
                  decoration: const InputDecoration(
                    labelText: "Motivo del cambio",
                    border: OutlineInputBorder(),
                    hintText: "Ej: Upgrade solicitado por el cliente",
                  ),
                ),
                const SizedBox(height: 24),

                // Diferencia Financiera
                if (nuevaHabitacionSeleccionada != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBEBCA).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                diferencia > 0 
                                  ? "Diferencia a cobrar: Bs. ${diferencia.toStringAsFixed(2)}"
                                  : "Diferencia: Bs. ${diferencia.toStringAsFixed(2)}",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF49654C)),
                              ),
                              const Text("Registrar en caja ahora", style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                        Switch(
                          value: registrarCaja,
                          activeColor: const Color(0xFF003345),
                          onChanged: (val) => setModalState(() => registrarCaja = val),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: nuevaHabitacionSeleccionada == null 
                      ? null 
                      : () {
                          hotelProvider.cambiarHabitacion(
                            estadia.id,
                            nuevaHabitacionSeleccionada!,
                            motivoController.text,
                            registrarCaja,
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Cambio de habitación realizado con éxito"), backgroundColor: Colors.green),
                          );
                        },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003345),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Confirmar Cambio y Mover Huésped", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HotelProvider>(
      builder: (context, hotelProvider, child) {
        final estadias = hotelProvider.estadiasActivas.where((e) {
          final h = e.huespedes.first;
          return h.nombre.toLowerCase().contains(_query.toLowerCase()) || 
                 h.ci.contains(_query);
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              "Huéspedes Activos",
              style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
            ),
          ),
          body: Column(
            children: [
              // Buscador
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: "Buscar por nombre o CI...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                ),
              ),

              // Lista
              Expanded(
                child: estadias.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people_outline, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          const Text("No se encontraron huéspedes activos", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: estadias.length,
                      itemBuilder: (context, index) {
                        final estadia = estadias[index];
                        final principal = estadia.huespedes.first;
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0.5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        principal.nombre,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFBFE8FF),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "Hab ${estadia.habitacion.numero}",
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF003345)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "CI: ${principal.ci} • Cel: ${principal.celular}",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                ),
                                const SizedBox(height: 16),
                                const Divider(),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("Estancia en curso", style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                                    OutlinedButton.icon(
                                      onPressed: () => _abrirModalCambioHabitacion(context, estadia),
                                      icon: const Icon(Icons.swap_horiz, size: 18),
                                      label: const Text("Cambiar Habitación", style: TextStyle(fontSize: 12)),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF003345),
                                        side: const BorderSide(color: Color(0xFF003345)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
