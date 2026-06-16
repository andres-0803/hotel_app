import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habitacion.dart';
import '../models/estadia.dart';
import '../providers/hotel_provider.dart';

class ConfirmacionCheckOutScreen extends StatefulWidget {
  final Estadia estadia;
  final Habitacion habitacion;

  const ConfirmacionCheckOutScreen({
    super.key,
    required this.estadia,
    required this.habitacion,
  });

  @override
  State<ConfirmacionCheckOutScreen> createState() => _ConfirmacionCheckOutScreenState();
}

class _ConfirmacionCheckOutScreenState extends State<ConfirmacionCheckOutScreen> {
  String _metodoSeleccionado = "EFECTIVO";

  void _finalizarCheckOut() {
    final hotelProvider = context.read<HotelProvider>();
    
    try {
      hotelProvider.registrarCheckOut(widget.estadia.id, _metodoSeleccionado);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Check-out exitoso. Habitación ${widget.habitacion.numero} en limpieza."),
          backgroundColor: Colors.green,
        ),
      );
      
      // Volver al Dashboard (primera ruta)
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double subtotalTarifa = widget.estadia.tarifaPactadaActualBs;
    final double subtotalExtras = widget.estadia.totalConsumos;
    final double totalFinal = subtotalTarifa + subtotalExtras;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Resumen de Salida",
          style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1B1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta de Cabecera
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("HABITACIÓN", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                          Text(widget.habitacion.numero, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF003345))),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF313034),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text("Checkout", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF003345).withOpacity(0.1),
                        radius: 24,
                        child: Text(
                          widget.estadia.huespedes.first.nombre.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF003345)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.estadia.huespedes.first.nombre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text("Huésped Principal", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Detalle de Cuenta
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Detalle de Cuenta", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  _buildDetalleRow("Estadía", "Bs. ${subtotalTarifa.toStringAsFixed(2)}"),
                  const SizedBox(height: 12),
                  ...widget.estadia.consumos.map((extra) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildDetalleRow(extra.concepto, "Bs. ${extra.montoBs.toStringAsFixed(2)}"),
                  )),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total a Pagar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        "Bs. ${totalFinal.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF003345)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Método de Pago
            const Text("Método de Pago", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildMetodoCard("EFECTIVO", Icons.money),
                const SizedBox(width: 12),
                _buildMetodoCard("QR", Icons.qr_code),
                const SizedBox(width: 12),
                _buildMetodoCard("TARJETA", Icons.credit_card),
              ],
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _finalizarCheckOut,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003345),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Confirmar Pago y Finalizar", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetalleRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14))),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildMetodoCard(String metodo, IconData icon) {
    final bool isSelected = _metodoSeleccionado == metodo;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _metodoSeleccionado = metodo),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF003345) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? const Color(0xFF003345) : Colors.grey.shade300),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 24),
              const SizedBox(height: 8),
              Text(
                metodo,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
