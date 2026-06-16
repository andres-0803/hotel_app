import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/hotel_provider.dart';
import 'registrar_egreso_screen.dart';

class CajaScreen extends StatelessWidget {
  const CajaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formatFecha = DateFormat('dd/MM/yyyy HH:mm');

    return Consumer<HotelProvider>(
      builder: (context, hotelProvider, child) {
        final movimientos = hotelProvider.registroCaja.reversed.toList();
        final saldo = hotelProvider.saldoActual;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              "Control de Caja",
              style: TextStyle(color: Color(0xFF1C1B1F), fontWeight: FontWeight.bold),
            ),
          ),
          body: Column(
            children: [
              // Header: Saldo Total
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF003345),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF003345).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Saldo Total en Caja",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Bs. ${saldo.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Título Movimientos
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      "Movimientos Recientes",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Lista de Movimientos
              Expanded(
                child: movimientos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history, size: 64, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            const Text("No hay movimientos registrados", 
                                       style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: movimientos.length,
                        itemBuilder: (context, index) {
                          final mov = movimientos[index];
                          final bool esIngreso = mov.tipo == "INGRESO";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: esIngreso 
                                    ? const Color(0xFFCBEBCA) 
                                    : const Color(0xFFFFDAD6),
                                child: Icon(
                                  esIngreso ? Icons.arrow_upward : Icons.arrow_downward,
                                  color: esIngreso ? const Color(0xFF49654C) : const Color(0xFFBA1A1A),
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                mov.conceptoManual,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          mov.metodoPago,
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        formatFecha.format(mov.fechaHora),
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Text(
                                "${esIngreso ? '+' : '-'} Bs. ${mov.montoBs.toStringAsFixed(2)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: esIngreso ? Colors.green[700] : Colors.red[700],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegistrarEgresoScreen()),
              );
            },
            backgroundColor: const Color(0xFFBA1A1A),
            icon: const Icon(Icons.arrow_downward, color: Colors.white),
            label: const Text("Registrar Egreso", style: TextStyle(color: Colors.white)),
          ),
        );
      },
    );
  }
}
