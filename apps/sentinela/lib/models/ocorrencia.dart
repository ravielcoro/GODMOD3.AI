/// Modelo e funções puras de Ocorrência — sem Firebase, sem Flutter widgets.
/// Testáveis isoladamente em test/ocorrencia_test.dart.
library;

enum StatusOcorrencia { aberta, atendida, fechada }

StatusOcorrencia statusFromString(String s) {
  switch (s) {
    case 'atendida':
      return StatusOcorrencia.atendida;
    case 'fechada':
      return StatusOcorrencia.fechada;
    default:
      return StatusOcorrencia.aberta;
  }
}

String statusToString(StatusOcorrencia s) => s.name;

String statusLabel(StatusOcorrencia s) {
  switch (s) {
    case StatusOcorrencia.aberta:
      return 'Aberta';
    case StatusOcorrencia.atendida:
      return 'Em atendimento';
    case StatusOcorrencia.fechada:
      return 'Fechada';
  }
}

class Ocorrencia {
  final String id;
  final String autorId;
  final String descricao;
  final double? latitude;
  final double? longitude;
  final String? fotoUrl;
  final StatusOcorrencia status;
  final DateTime criadaEm;

  const Ocorrencia({
    required this.id,
    required this.autorId,
    required this.descricao,
    required this.criadaEm,
    this.latitude,
    this.longitude,
    this.fotoUrl,
    this.status = StatusOcorrencia.aberta,
  });

  bool get temLocalizacao => latitude != null && longitude != null;

  Ocorrencia copyWith({StatusOcorrencia? status, String? fotoUrl}) {
    return Ocorrencia(
      id: id,
      autorId: autorId,
      descricao: descricao,
      criadaEm: criadaEm,
      latitude: latitude,
      longitude: longitude,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'autorId': autorId,
      'descricao': descricao,
      'latitude': latitude,
      'longitude': longitude,
      'fotoUrl': fotoUrl,
      'status': statusToString(status),
      'criadaEm': criadaEm.toUtc().toIso8601String(),
    };
  }

  static Ocorrencia fromMap(String id, Map<String, dynamic> map) {
    final criadaEmRaw = map['criadaEm'];
    final criadaEm = criadaEmRaw is String
        ? DateTime.tryParse(criadaEmRaw)?.toLocal() ?? DateTime.now()
        : DateTime.now();
    return Ocorrencia(
      id: id,
      autorId: (map['autorId'] as String?) ?? '',
      descricao: (map['descricao'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      fotoUrl: map['fotoUrl'] as String?,
      status: statusFromString((map['status'] as String?) ?? 'aberta'),
      criadaEm: criadaEm,
    );
  }
}

/// Valida o texto da ocorrência antes de salvar. Retorna null se válido,
/// ou a mensagem de erro para mostrar na tela.
String? validarDescricao(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return 'Descreva o que está acontecendo.';
  if (t.length < 5) return 'Descrição muito curta.';
  if (t.length > 500) return 'Descrição muito longa (máx. 500 caracteres).';
  return null;
}

/// Coordenadas plausíveis: finitas e dentro do intervalo físico válido.
/// Protege contra leitura de GPS zerada/corrompida indo pro banco.
bool coordenadaValida(double? lat, double? lng) {
  if (lat == null || lng == null) return false;
  if (!lat.isFinite || !lng.isFinite) return false;
  if (lat == 0 && lng == 0) return false; // leitura nula clássica de GPS
  return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
}
