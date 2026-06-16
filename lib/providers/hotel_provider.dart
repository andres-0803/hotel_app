import 'dart:async';
import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/habitacion.dart';
import '../models/huesped.dart';
import '../models/estadia.dart';
import '../models/movimiento_caja.dart';
import '../models/cargo_extra.dart';
import '../models/reserva.dart';

class HotelProvider with ChangeNotifier {
  // --- Listas de Estado ---
  final List<Habitacion> _habitaciones = [];
  final List<Estadia> _estadiasActivas = [];
  final List<MovimientoCaja> _registroCaja = [];
  final List<Huesped> _registroHuespedes = [];
  final List<Reserva> _reservasPendientes = [];

  Timer? _timerRecargos;

  HotelProvider() {
    _cargarDatosIniciales();
    _iniciarTimerRecargos();
  }

  // --- Getters ---
  List<Habitacion> get habitaciones => List.unmodifiable(_habitaciones);
  List<Estadia> get estadiasActivas => List.unmodifiable(_estadiasActivas);
  List<MovimientoCaja> get registroCaja => List.unmodifiable(_registroCaja);
  List<Huesped> get registroHuespedes => List.unmodifiable(_registroHuespedes);
  List<Reserva> get reservasPendientes => List.unmodifiable(_reservasPendientes);

  int get checkoutsPendientesHoy {
    final ahora = DateTime.now();
    return _estadiasActivas.where((e) {
      return e.fechaHoraLimiteSalida.day == ahora.day &&
             e.fechaHoraLimiteSalida.month == ahora.month &&
             e.fechaHoraLimiteSalida.year == ahora.year;
    }).length;
  }

  double get saldoActual {
    double ingresos = _registroCaja
        .where((m) => m.tipo == "INGRESO")
        .fold(0, (sum, m) => sum + m.montoBs);
    double egresos = _registroCaja
        .where((m) => m.tipo == "EGRESO")
        .fold(0, (sum, m) => sum + m.montoBs);
    return ingresos - egresos;
  }

  // --- Lógica de Negocio ---

  void _cargarDatosIniciales() {
    // Datos de prueba 
    _habitaciones.addAll([
      Habitacion(numero: "101", tipo: TipoHabitacion.SIMPLE, estado: EstadoHabitacion.DISPONIBLE, tarifaBaseBs: 150.0, capacidadMaxima: 1),
      Habitacion(numero: "102", tipo: TipoHabitacion.DOBLE, estado: EstadoHabitacion.DISPONIBLE, tarifaBaseBs: 250.0, capacidadMaxima: 2),
      Habitacion(numero: "201", tipo: TipoHabitacion.MATRIMONIAL, estado: EstadoHabitacion.DISPONIBLE, tarifaBaseBs: 300.0, capacidadMaxima: 2),
      Habitacion(numero: "202", tipo: TipoHabitacion.TRIPLE, estado: EstadoHabitacion.DISPONIBLE, tarifaBaseBs: 400.0, capacidadMaxima: 3),
      Habitacion(numero: "301", tipo: TipoHabitacion.SUITE, estado: EstadoHabitacion.DISPONIBLE, tarifaBaseBs: 600.0, capacidadMaxima: 4),
    ]);
    
    // Simulación de reservas
    _reservasPendientes.add(Reserva(
      id: "R1",
      nombreCliente: "Juan Perez",
      celular: "78945612",
      fechaLlegada: DateTime.now().add(Duration(hours: 2)),
      estadoReserva: "CONFIRMADA",
      habitacion: _habitaciones[0],
    ));
  }

  void _iniciarTimerRecargos() {
    // Verifica recargos cada minuto
    _timerRecargos = Timer.periodic(Duration(minutes: 1), (timer) {
      verificarRecargosAutomaticos();
    });
  }

  void verificarRecargosAutomaticos() {
    bool huboCambios = false;
    final ahora = DateTime.now();

    for (var estadia in _estadiasActivas) {
      if (!estadia.checkOutCompletado && ahora.isAfter(estadia.fechaHoraLimiteSalida)) {
        // Regla: Sumar tarifa base y extender 24h
        estadia.agregarExtra(CargoExtra(
          concepto: "Recargo Automático (Late Check-out / Nueva Noche)",
          montoBs: estadia.tarifaPactadaActualBs,
          fechaHora: ahora,
        ));
        estadia.fechaHoraLimiteSalida = estadia.fechaHoraLimiteSalida.add(Duration(hours: 24));
        huboCambios = true;
      }
    }

    if (huboCambios) notifyListeners();
  }

  // 1. Check-in
  void iniciarCheckIn(Habitacion habitacion, List<Huesped> huespedes, double tarifaPactada) {
    if (huespedes.length > habitacion.capacidadMaxima) {
      throw Exception("Capacidad máxima superada");
    }

    final ahora = DateTime.now();
    // Límite: 12:00 PM del día siguiente
    final limiteSalida = DateTime(ahora.year, ahora.month, ahora.day + 1, 12, 0);

    final nuevaEstadia = Estadia(
      id: "E-${ahora.millisecondsSinceEpoch}",
      habitacion: habitacion,
      huespedes: huespedes,
      fechaHoraIngresoReal: ahora,
      fechaHoraLimiteSalida: limiteSalida,
      tarifaPactadaActualBs: tarifaPactada,
    );

    habitacion.estado = EstadoHabitacion.OCUPADA;
    _estadiasActivas.add(nuevaEstadia);
    
    // Registrar huéspedes en el catálogo global si no existen
    for (var h in huespedes) {
      if (!_registroHuespedes.any((rh) => rh.ci == h.ci)) {
        _registroHuespedes.add(h);
      }
    }

    notifyListeners();
  }

  // 2. Agregar Extra
  void agregarCargoExtra(String estadiaId, String concepto, double monto) {
    final estadia = _estadiasActivas.firstWhere((e) => e.id == estadiaId);
    estadia.agregarExtra(CargoExtra(
      concepto: concepto,
      montoBs: monto,
      fechaHora: DateTime.now(),
    ));
    notifyListeners();
  }

  // 3. Cambio de Habitación
  void cambiarHabitacion(String estadiaId, Habitacion nuevaHabitacion, String motivo, bool registrarEnCaja) {
    final estadia = _estadiasActivas.firstWhere((e) => e.id == estadiaId);
    final Habitacion habitacionAnterior = estadia.habitacion;
    
    double diferencia = nuevaHabitacion.tarifaBaseBs - habitacionAnterior.tarifaBaseBs;

    // Liberar habitación anterior
    habitacionAnterior.estado = EstadoHabitacion.LIMPIEZA;
    // Ocupar nueva
    nuevaHabitacion.estado = EstadoHabitacion.OCUPADA;

    estadia.cambiarHabitacion(nuevaHabitacion, nuevaHabitacion.tarifaBaseBs, motivo);

    if (registrarEnCaja && diferencia > 0) {
      registrarMovimientoCaja(
        monto: diferencia,
        tipo: "INGRESO",
        categoria: "CAMBIO HABITACIÓN",
        metodoPago: "EFECTIVO",
        concepto: "Diferencia por cambio de habitación ${habitacionAnterior.numero} a ${nuevaHabitacion.numero}",
      );
    }

    notifyListeners();
  }

  // 4. Check-out
  void registrarCheckOut(String estadiaId, String metodoPago) {
    final estadia = _estadiasActivas.firstWhere((e) => e.id == estadiaId);
    
    // Cálculo total: Tarifa Inicial + Consumos Extras (los recargos automáticos ya están en consumos)
    double totalPagar = estadia.tarifaPactadaActualBs + estadia.totalConsumos;

    // Registrar en caja
    registrarMovimientoCaja(
      monto: totalPagar,
      tipo: "INGRESO",
      categoria: "HOSPEDAJE",
      metodoPago: metodoPago,
      concepto: "Check-out Habitación ${estadia.habitacion.numero} - ID: ${estadia.id}",
    );

    // Cambiar estado de habitación
    estadia.habitacion.estado = EstadoHabitacion.LIMPIEZA;
    estadia.checkOutCompletado = true;
    estadia.fechaHoraSalidaReal = DateTime.now();

    _estadiasActivas.removeWhere((e) => e.id == estadiaId);
    
    notifyListeners();
  }

  // 5. Gestión de Caja
  void registrarMovimientoCaja({
    required double monto,
    required String tipo,
    required String categoria,
    required String metodoPago,
    required String concepto,
  }) {
    if (tipo == "EGRESO" && monto > saldoActual) {
      throw Exception("Saldo insuficiente en caja (Saldo: $saldoActual Bs)");
    }

    final nuevoMovimiento = MovimientoCaja(
      id: "C-${DateTime.now().millisecondsSinceEpoch}",
      montoBs: monto,
      tipo: tipo,
      categoria: categoria,
      metodoPago: metodoPago,
      conceptoManual: concepto,
      fechaHora: DateTime.now(),
    );

    _registroCaja.add(nuevoMovimiento);
    notifyListeners();
  }

  void actualizarEstadoHabitacion(Habitacion habitacion, EstadoHabitacion nuevoEstado) {
    habitacion.estado = nuevoEstado;
    notifyListeners();
  }

  // --- Gestión de Inventario ---

  void agregarHabitacion(Habitacion nueva) {
    _habitaciones.add(nueva);
    notifyListeners();
  }

  void actualizarDatosHabitacion(String numeroOriginal, Habitacion actualizada) {
    final index = _habitaciones.indexWhere((h) => h.numero == numeroOriginal);
    if (index != -1) {
      _habitaciones[index] = actualizada;
      notifyListeners();
    }
  }

  bool eliminarHabitacion(String numero) {
    final index = _habitaciones.indexWhere((h) => h.numero == numero);
    if (index != -1) {
      if (_habitaciones[index].estado == EstadoHabitacion.OCUPADA) {
        return false; // No se puede eliminar si está ocupada
      }
      _habitaciones.removeAt(index);
      notifyListeners();
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _timerRecargos?.cancel();
    super.dispose();
  }
}
