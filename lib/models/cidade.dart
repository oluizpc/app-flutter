class Cidade {
  final String nome;
  final String? estado;
  final String? pais;
  final double latitude;
  final double longitude;
  final String timezone;

  const Cidade({
    required this.nome,
    this.estado,
    this.pais,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      nome: json['name'],
      estado: json['admin1'],
      pais: json['country'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezone: json['timezone'] ?? 'America/Sao_Paulo',
    );
  }

  /// Ex.: "Minas Gerais, Brasil"
  String get local => [estado, pais].whereType<String>().join(', ');
}
