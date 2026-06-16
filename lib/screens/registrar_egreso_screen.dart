import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hotel_provider.dart';

class RegistrarEgresoScreen extends StatefulWidget {
  const RegistrarEgresoScreen({super.key});

  @override
  State<RegistrarEgresoScreen> createState() => _RegistrarEgresoScreenState();
}

class _RegistrarEgresoScreenState extends State<RegistrarEgresoScreen> {
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  String _categoriaSeleccionada = "Limpieza e Insumos";
  String _metodoRetiro = "Efectivo";

  final List<String> _categorias = [
    "Limpieza e Insumos",
    "Mantenimiento",
    "Servicios (Luz/Agua)",
    "Pago a Personal",
    "Otros"
  ];

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _guardarEgreso() {
    if (_montoController.text.isEmpty || _descripcionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, completa todos los campos.")),
      );
      return;
    }

    final monto = double.tryParse(_montoController.text) ?? 0.0;
    final hotelProvider = context.read<HotelProvider>();

    try {
      hotelProvider.registrarMovimientoCaja(
        monto: monto,
        tipo: "EGRESO",
        categoria: _categoriaSeleccionada,
        metodoPago: _metodoRetiro.toUpperCase(),
        concepto: _descripcionController.text,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Egreso registrado con éxito."), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
          backgroundColor: const Color(0xFFBA1A1A),
        ),
      );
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
        title: const Text(
          "Nuevo Egreso",
          style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1B1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Campo de Monto
            const Center(
              child: Text("Monto del Gasto", 
                         style: TextStyle(color: Colors.grey, fontSize: 14)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _montoController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFFBA1A1A),
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "0.00",
                prefixText: "Bs. ",
                prefixStyle: TextStyle(fontSize: 24, color: Colors.grey),
              ),
            ),
            const Divider(height: 40),

            // Categoría
            const Text("Categoría de Egreso", 
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categorias.map((cat) {
                final bool isSelected = _categoriaSeleccionada == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _categoriaSeleccionada = cat);
                  },
                  selectedColor: const Color(0xFFFFDAD6),
                  labelStyle: TextStyle(
                    color: isSelected ? const Color(0xFFBA1A1A) : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Descripción
            const Text("Descripción", 
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: "Explica en qué se gastó el dinero...",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Color(0xFFFDF8FD),
              ),
            ),
            const SizedBox(height: 32),

            // Método de Retiro
            const Text("Método de Retiro", 
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Row(
              children: ["Efectivo", "Transf. QR"].map((m) {
                final bool isSelected = _metodoRetiro == m;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => setState(() => _metodoRetiro = m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF003345) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? const Color(0xFF003345) : Colors.grey.shade300),
                        ),
                        child: Center(
                          child: Text(
                            m,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            // Aviso Informativo
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blueGrey),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Este monto se restará automáticamente del Saldo Total en Caja una vez confirmado.",
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey[700]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _guardarEgreso,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBA1A1A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "Confirmar y Guardar Egreso",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
