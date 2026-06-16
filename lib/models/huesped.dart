class Huesped {
  final String nombre;
  final String ci;
  final String celular;
  final int edad;

  Huesped({
    required this.nombre,
    required this.ci,
    required this.celular,
    required this.edad,
  });

  Huesped copyWith({
    String? nombre,
    String? ci,
    String? celular,
    int? edad,
  }) {
    return Huesped(
      nombre: nombre ?? this.nombre,
      ci: ci ?? this.ci,
      celular: celular ?? this.celular,
      edad: edad ?? this.edad,
    );
  }
}
