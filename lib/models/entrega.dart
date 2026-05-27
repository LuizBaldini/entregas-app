class Entrega {
  final int? id;
  final String codigo;
  final String destinatario;
  final String endereco;
  final String status;
  final double latitude;
  final double longitude;
  final String dataHora;

  Entrega({
    this.id,
    required this.codigo,
    required this.destinatario,
    required this.endereco,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.dataHora,
  });

  // Converte objeto Entrega em Map (para salvar no banco)
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'codigo': codigo,
      'destinatario': destinatario,
      'endereco': endereco,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dataHora': dataHora,
    };
  }

  // Converte Map em objeto Entrega (para ler do banco)
  factory Entrega.fromMap(Map<String, dynamic> map) {
    return Entrega(
      id: map['id'] as int?,
      codigo: map['codigo'] as String,
      destinatario: map['destinatario'] as String,
      endereco: map['endereco'] as String,
      status: map['status'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      dataHora: map['dataHora'] as String,
    );
  }

  @override
  String toString() {
    return 'Entrega{id: $id, codigo: $codigo, destinatario: $destinatario, '
        'status: $status, latitude: $latitude, longitude: $longitude, dataHora: $dataHora}';
  }
}
