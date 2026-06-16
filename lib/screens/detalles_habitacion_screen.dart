import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/habitacion.dart';
import '../models/estadia.dart';
import '../models/enums.dart';
import '../providers/hotel_provider.dart';
import 'confirmacion_checkout_screen.dart';
import '../widgets/modal_editar_habitacion.dart';

class DetallesHabitacionScreen extends StatefulWidget {
  final Habitacion habitacion;

  const DetallesHabitacionScreen({super.key, required this.habitacion});

  @override
  State<DetallesHabitacionScreen> createState() => _DetallesHabitacionScreenState();
}

class _DetallesHabitacionScreenState extends State<DetallesHabitacionScreen> {
  final formatFecha = DateFormat('dd/MM/yyyy HH:mm');

  void _abrirModalConsumoExtra(BuildContext context, String estadiaId) {
    final conceptoController = TextEditingController();
    final montoController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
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
            const Text(
              "Agregar Consumo Extra",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: conceptoController,
              decoration: const InputDecoration(
                labelText: "Concepto del cargo",
                border: OutlineInputBorder(),
                hintText: "Ej: Toallas adicionales, Minibar",
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: montoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Monto Bs.",
                border: OutlineInputBorder(),
                prefixText: "Bs. ",
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (conceptoController.text.isNotEmpty && montoController.text.isNotEmpty) {
                    final monto = double.tryParse(montoController.text) ?? 0.0;
                    context.read<HotelProvider>().agregarCargoExtra(
                      estadiaId,
                      conceptoController.text,
                      monto,
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003345),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Añadir Cargo"),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _abrirModalEditarHabitacion(BuildContext context, Habitacion habitacion) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ModalEditarHabitacion(habitacion: habitacion),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelProvider = context.watch<HotelProvider>();
    
    // Buscar la habitación actualizada en el provider (por si se cambió el número)
    final Habitacion habitacionActual = hotelProvider.habitaciones.firstWhere(
      (h) => h.numero == widget.habitacion.numero,
      orElse: () => widget.habitacion,
    );

    final Estadia? estadia = hotelProvider.estadiasActivas.cast<Estadia?>().firstWhere(
      (e) => e?.habitacion.numero == habitacionActual.numero,
      orElse: () => null,
    );

    final bool estaOcupada = habitacionActual.estado == EstadoHabitacion.OCUPADA && estadia != null;
    final bool estaEnLimpieza = habitacionActual.estado == EstadoHabitacion.LIMPIEZA;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Text(
              "Habitación ${habitacionActual.numero}",
              style: const TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: estaOcupada 
                    ? const Color(0xFFBFE8FF) 
                    : estaEnLimpieza 
                        ? const Color(0xFFF9E79F) 
                        : const Color(0xFFCBEBCA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                estaOcupada ? "OCUPADA" : habitacionActual.estado.name,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF003345)),
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1B1F)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: () => _abrirModalEditarHabitacion(context, habitacionActual),
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF1C1B1F)),
          ),
        ],
      ),
      body: estaOcupada 
        ? _buildHabitacionOcupadaView(context, estadia!, habitacionActual)
        : estaEnLimpieza 
            ? _buildHabitacionLimpiezaView(context, habitacionActual)
            : _buildHabitacionLibreView(context),
    );
  }

  Widget _buildHabitacionLimpiezaView(BuildContext context, Habitacion habitacion) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cleaning_services_outlined, size: 100, color: Color(0xFFFBC02D)),
            const SizedBox(height: 24),
            const Text(
              "Habitación en proceso de limpieza",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1C1B1F)),
            ),
            const SizedBox(height: 12),
            Text(
              "El personal de limpieza está trabajando en esta habitación. Marca la tarea como terminada para que vuelva a estar disponible.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  context.read<HotelProvider>().actualizarEstadoHabitacion(
                    habitacion, 
                    EstadoHabitacion.DISPONIBLE
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003345),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Marcar Limpieza Terminada",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitacionLibreView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bed_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            "Habitación Disponible",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            "Esta habitación no tiene huéspedes actualmente.",
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text("Volver al Recepción"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003345),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitacionOcupadaView(BuildContext context, Estadia estadia, Habitacion habitacion) {
    final double totalPagar = estadia.tarifaPactadaActualBs + estadia.totalConsumos;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("HUÉSPED ACTUAL", 
                         style: TextStyle(color: Colors.grey[600], fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          estadia.huespedes.first.nombre,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const Icon(Icons.person_pin, size: 32, color: Color(0xFF003345)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Entrada", style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                            Text(formatFecha.format(estadia.fechaHoraIngresoReal), 
                                 style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Salida Programada", style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                            Text(formatFecha.format(estadia.fechaHoraLimiteSalida), 
                                 style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFFBA1A1A))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text("Consumos y Cargos Extra", 
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: const Text("Tarifa Base Pactada", style: TextStyle(fontSize: 14)),
                    trailing: Text("Bs. ${estadia.tarifaPactadaActualBs.toStringAsFixed(2)}", 
                                   style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const Divider(height: 1),
                  if (estadia.consumos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text("Sin consumos extras registrados", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    )
                  else
                    ...estadia.consumos.map((extra) => Column(
                      children: [
                        ListTile(
                          dense: true,
                          title: Text(extra.concepto, style: const TextStyle(fontSize: 14)),
                          subtitle: Text(formatFecha.format(extra.fechaHora), style: const TextStyle(fontSize: 10)),
                          trailing: Text("Bs. ${extra.montoBs.toStringAsFixed(2)}", 
                                         style: const TextStyle(fontWeight: FontWeight.w500)),
                        ),
                        const Divider(height: 1),
                      ],
                    )),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _abrirModalConsumoExtra(context, estadia.id),
                icon: const Icon(Icons.add_shopping_cart_outlined),
                label: const Text("Agregar Toalla o Consumo Extra"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: const Color(0xFF003345),
                  side: const BorderSide(color: Color(0xFF003345)),
                ),
              ),
            ),
            const SizedBox(height: 150),
          ],
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total a Pagar", style: TextStyle(fontSize: 16, color: Colors.grey)),
                    Text(
                      "Bs. ${totalPagar.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003345)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ConfirmacionCheckOutScreen(
                            estadia: estadia,
                            habitacion: habitacion,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003345),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      "Proceder a Check-out",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
    );
  }
}
