import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habitacion.dart';
import '../models/enums.dart';
import '../providers/hotel_provider.dart';

class ModalEditarHabitacion extends StatefulWidget {
  final Habitacion habitacion;

  const ModalEditarHabitacion({super.key, required this.habitacion});

  @override
  State<ModalEditarHabitacion> createState() => _ModalEditarHabitacionState();
}

class _ModalEditarHabitacionState extends State<ModalEditarHabitacion> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numeroController;
  late TextEditingController _costoController;
  late TipoHabitacion _tipoSeleccionado;
  late EstadoHabitacion _estadoSeleccionado;
  late int _capacidad;

  @override
  void initState() {
    super.initState();
    _numeroController = TextEditingController(text: widget.habitacion.numero);
    _costoController = TextEditingController(text: widget.habitacion.tarifaBaseBs.toStringAsFixed(0));
    _tipoSeleccionado = widget.habitacion.tipo;
    _estadoSeleccionado = widget.habitacion.estado;
    _capacidad = widget.habitacion.capacidadMaxima;
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _costoController.dispose();
    super.dispose();
  }

  void _guardarCambios() {
    if (_formKey.currentState!.validate()) {
      final actualizada = Habitacion(
        numero: _numeroController.text,
        tipo: _tipoSeleccionado,
        estado: _estadoSeleccionado,
        tarifaBaseBs: double.tryParse(_costoController.text) ?? 0.0,
        capacidadMaxima: _capacidad,
      );

      context.read<HotelProvider>().actualizarDatosHabitacion(widget.habitacion.numero, actualizada);
      Navigator.pop(context);
    }
  }

  void _eliminarHabitacion() {
    final hotelProvider = context.read<HotelProvider>();
    if (widget.habitacion.estado == EstadoHabitacion.OCUPADA) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se puede eliminar una habitación ocupada."), backgroundColor: Colors.red),
      );
      return;
    }

    final exito = hotelProvider.eliminarHabitacion(widget.habitacion.numero);
    if (exito) {
      Navigator.pop(context); // Cierra modal
      Navigator.pop(context); // Cierra detalles
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Habitación ${widget.habitacion.numero} eliminada."), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Editar Habitación ${widget.habitacion.numero}",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  )
                ],
              ),
              const SizedBox(height: 16),
              
              const Text("INFORMACIÓN GENERAL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _numeroController,
                decoration: const InputDecoration(labelText: "Número", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TipoHabitacion>(
                value: _tipoSeleccionado,
                decoration: const InputDecoration(labelText: "Tipo", border: OutlineInputBorder()),
                items: TipoHabitacion.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                onChanged: (val) => setState(() => _tipoSeleccionado = val!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _costoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Costo Bs.", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Requerido" : null,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: () => setState(() { if(_capacidad > 1) _capacidad--; }), icon: const Icon(Icons.remove_circle_outline)),
                    Text("$_capacidad Personas", style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => setState(() => _capacidad++), icon: const Icon(Icons.add_circle, color: Color(0xFF2196F3))),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const Text("ESTADO OPERATIVO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 16),
              DropdownButtonFormField<EstadoHabitacion>(
                value: _estadoSeleccionado,
                decoration: const InputDecoration(labelText: "Estado Actual", border: OutlineInputBorder()),
                items: EstadoHabitacion.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                onChanged: (val) => setState(() => _estadoSeleccionado = val!),
              ),

              const SizedBox(height: 32),
              const Text("ZONA DE PELIGRO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFCDD2))),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: widget.habitacion.estado == EstadoHabitacion.OCUPADA ? null : _eliminarHabitacion,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFBA1A1A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 44)),
                      child: const Text("Eliminar Habitación del Sistema"),
                    ),
                    const SizedBox(height: 8),
                    const Text("¿Estás seguro? Esta acción no se puede deshacer. (No disponible si la habitación está ocupada)", textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Color(0xFFBA1A1A))),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _guardarCambios,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003345), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text("Guardar Cambios", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
