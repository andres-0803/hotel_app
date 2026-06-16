import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/habitacion.dart';
import '../models/huesped.dart';
import '../providers/hotel_provider.dart';

class NuevoCheckInScreen extends StatefulWidget {
  final Habitacion habitacion;

  const NuevoCheckInScreen({super.key, required this.habitacion});

  @override
  State<NuevoCheckInScreen> createState() => _NuevoCheckInScreenState();
}

class _NuevoCheckInScreenState extends State<NuevoCheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores Huésped Principal
  final _nombreController = TextEditingController();
  final _ciController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _edadController = TextEditingController();

  // Lista de Acompañantes
  final List<Huesped> _acompanantes = [];

  @override
  void dispose() {
    _nombreController.dispose();
    _ciController.dispose();
    _telefonoController.dispose();
    _edadController.dispose();
    super.dispose();
  }

  void _agregarAcompanante() {
    if (_acompanantes.length + 1 >= widget.habitacion.capacidadMaxima) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Capacidad máxima de la habitación alcanzada.")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        final nomAcc = TextEditingController();
        final ciAcc = TextEditingController();
        final telAcc = TextEditingController();
        final edadAcc = TextEditingController();

        return AlertDialog(
          title: const Text("Añadir Acompañante"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomAcc,
                  decoration: const InputDecoration(labelText: "Nombre Completo"),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: ciAcc,
                  decoration: const InputDecoration(labelText: "Carnet de Identidad (CI)"),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: telAcc,
                  decoration: const InputDecoration(labelText: "Teléfono / Celular"),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: edadAcc,
                  decoration: const InputDecoration(labelText: "Edad"),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nomAcc.text.isNotEmpty && ciAcc.text.isNotEmpty) {
                  setState(() {
                    _acompanantes.add(Huesped(
                      nombre: nomAcc.text,
                      ci: ciAcc.text,
                      celular: telAcc.text,
                      edad: int.tryParse(edadAcc.text) ?? 0,
                    ));
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003345),
                foregroundColor: Colors.white,
              ),
              child: const Text("Añadir"),
            ),
          ],
        );
      },
    );
  }

  void _confirmarCheckIn() {
    if (_formKey.currentState!.validate()) {
      final principal = Huesped(
        nombre: _nombreController.text,
        ci: _ciController.text,
        celular: _telefonoController.text,
        edad: int.tryParse(_edadController.text) ?? 0,
      );

      final todosLosHuespedes = [principal, ..._acompanantes];

      context.read<HotelProvider>().iniciarCheckIn(
        widget.habitacion,
        todosLosHuespedes,
        widget.habitacion.tarifaBaseBs,
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final formatHora = DateFormat('hh:mm a');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Nuevo Check-in",
          style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1B1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta Resumen Habitación
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bed, color: Color(0xFF0D47A1)),
                        const SizedBox(width: 8),
                        Text(
                          "Habitación Seleccionada: ${widget.habitacion.numero} (${widget.habitacion.tipo.name})",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D47A1),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.payments_outlined, size: 18, color: Colors.black54),
                        const SizedBox(width: 4),
                        Text("Tarifa: Bs. ${widget.habitacion.tarifaBaseBs.toStringAsFixed(0)}/noche", 
                             style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        const SizedBox(width: 16),
                        const Icon(Icons.groups_outlined, size: 18, color: Colors.black54),
                        const SizedBox(width: 4),
                        Text("Capacidad: ${widget.habitacion.capacidadMaxima} Pers.", 
                             style: const TextStyle(fontSize: 13, color: Colors.black87)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Datos del Huésped Principal
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.person, size: 20, color: Color(0xFF003345)),
                        const SizedBox(width: 8),
                        Text("Datos del Huésped", 
                             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: "Nombre Completo",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => v!.isEmpty ? "Campo requerido" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ciController,
                      decoration: const InputDecoration(
                        labelText: "Carnet de Identidad (CI)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.fingerprint),
                      ),
                      validator: (v) => v!.isEmpty ? "Campo requerido" : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _telefonoController,
                            decoration: const InputDecoration(
                              labelText: "Teléfono / Celular",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _edadController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Edad",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Acompañantes
              const Text("Acompañantes", 
                         style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _agregarAcompanante,
                  icon: const Icon(Icons.add),
                  label: const Text("Añadir Acompañante"),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    foregroundColor: const Color(0xFF003345),
                    side: const BorderSide(color: Color(0xFF003345)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _acompanantes.length,
                itemBuilder: (context, index) {
                  final acc = _acompanantes[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_circle, color: Colors.grey),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(acc.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text("CI: ${acc.ci}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => setState(() => _acompanantes.removeAt(index)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Alertas de Tiempo
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, size: 20, color: Colors.black54),
                    const SizedBox(width: 12),
                    Text("Hora de ingreso actual: ${formatHora.format(ahora)}", 
                         style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline, size: 20, color: Color(0xFFD32F2F)),
                    const SizedBox(width: 12),
                    Text(
                      "Salida programada: Mañana a las 12:00 PM",
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFD32F2F),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100), // Espacio para el botón inferior
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _confirmarCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003345),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "Confirmar Check-in y Entregar Llave",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
