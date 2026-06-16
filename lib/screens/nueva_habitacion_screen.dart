import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habitacion.dart';
import '../models/enums.dart';
import '../providers/hotel_provider.dart';

class NuevaHabitacionScreen extends StatefulWidget {
  const NuevaHabitacionScreen({super.key});

  @override
  State<NuevaHabitacionScreen> createState() => _NuevaHabitacionScreenState();
}

class _NuevaHabitacionScreenState extends State<NuevaHabitacionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroController = TextEditingController();
  final _costoController = TextEditingController();
  
  TipoHabitacion _tipoSeleccionado = TipoHabitacion.SIMPLE;
  EstadoHabitacion _estadoSeleccionado = EstadoHabitacion.DISPONIBLE;
  int _capacidad = 2;

  @override
  void dispose() {
    _numeroController.dispose();
    _costoController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      final nueva = Habitacion(
        numero: _numeroController.text,
        tipo: _tipoSeleccionado,
        estado: _estadoSeleccionado,
        tarifaBaseBs: double.tryParse(_costoController.text) ?? 0.0,
        capacidadMaxima: _capacidad,
      );

      context.read<HotelProvider>().agregarHabitacion(nueva);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bed_outlined, color: Color(0xFF003345)),
            SizedBox(width: 8),
            Text("Nueva Habitación", style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold)),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1B1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _numeroController,
                decoration: const InputDecoration(
                  labelText: "Número de habitación",
                  hintText: "Ej: 107",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<TipoHabitacion>(
                value: _tipoSeleccionado,
                decoration: const InputDecoration(
                  labelText: "Tipo de Habitación",
                  border: OutlineInputBorder(),
                ),
                items: TipoHabitacion.values.map((t) {
                  return DropdownMenuItem(value: t, child: Text(t.name));
                }).toList(),
                onChanged: (val) => setState(() => _tipoSeleccionado = val!),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _costoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Costo por noche",
                  prefixText: "Bs. ",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              const SizedBox(height: 24),
              const Text("Capacidad Máxima", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => setState(() { if(_capacidad > 1) _capacidad--; }),
                      icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF003345)),
                    ),
                    Text("$_capacidad Personas", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF003345))),
                    IconButton(
                      onPressed: () => setState(() { _capacidad++; }),
                      icon: const Icon(Icons.add_circle, color: Color(0xFF2196F3)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<EstadoHabitacion>(
                value: _estadoSeleccionado,
                decoration: const InputDecoration(
                  labelText: "Estado Inicial",
                  border: OutlineInputBorder(),
                ),
                items: [EstadoHabitacion.DISPONIBLE, EstadoHabitacion.LIMPIEZA, EstadoHabitacion.MANTENIMIENTO].map((e) {
                  return DropdownMenuItem(value: e, child: Text(e.name));
                }).toList(),
                onChanged: (val) => setState(() => _estadoSeleccionado = val!),
              ),
              const SizedBox(height: 40),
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
              onPressed: _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003345),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Guardar Habitación", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }
}
