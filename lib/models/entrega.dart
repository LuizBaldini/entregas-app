class Entrega {
  final int? id;
  final String codigo;
  final String destinatario;
  final String endereco;
  final String status;
  final double latitude;
  final double longitude;
  final String dataHora;
  final String? firebaseKey;

  Entrega({
    this.id,
    required this.codigo,
    required this.destinatario,
    required this.endereco,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.dataHora,
    this.firebaseKey,
  });

  // Para salvar no SQLite (inclui firebaseKey)
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'codigo': codigo,
      'destinatario': destinatario,
      'endereco': endereco,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dataHora': dataHora,
      // firebaseKey não vai para o Firebase, só para o SQLite
    };
  }

  // Para salvar no Firebase (sem id e sem firebaseKey)
  Map<String, Object?> toFirebaseMap() {
    return {
      'codigo': codigo,
      'destinatario': destinatario,
      'endereco': endereco,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dataHora': dataHora,
    };
  }

  // Para ler do SQLite ou Firebase
  factory Entrega.fromMap(Map<String, dynamic> map) {
    return Entrega(
      id: map['id'] as int?,
      codigo: map['codigo'] as String,
      destinatario: map['destinatario'] as String,
      endereco: map['endereco'] as String,
      status: map['status'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      dataHora: map['dataHora'] as String,
      firebaseKey: map['firebaseKey'] as String?,
    );
  }

  @override
  String toString() {
    return 'Entrega{id: $id, codigo: $codigo, destinatario: $destinatario, '
        'status: $status, latitude: $latitude, longitude: $longitude, dataHora: $dataHora}';
  }
}
