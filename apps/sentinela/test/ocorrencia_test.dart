import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/models/ocorrencia.dart';

void main() {
  group('validarDescricao', () {
    test('rejeita vazio', () {
      expect(validarDescricao('   '), isNotNull);
    });
    test('rejeita curto demais', () {
      expect(validarDescricao('oi'), isNotNull);
    });
    test('aceita descrição razoável', () {
      expect(validarDescricao('Portão arrombado no bloco B'), isNull);
    });
    test('rejeita longo demais', () {
      expect(validarDescricao('a' * 501), isNotNull);
    });
  });

  group('coordenadaValida', () {
    test('rejeita nulo', () {
      expect(coordenadaValida(null, -46), isFalse);
    });
    test('rejeita 0,0 (leitura nula de GPS)', () {
      expect(coordenadaValida(0, 0), isFalse);
    });
    test('rejeita fora do intervalo', () {
      expect(coordenadaValida(200, 0), isFalse);
    });
    test('aceita coordenada real', () {
      expect(coordenadaValida(-23.55, -46.63), isTrue);
    });
  });

  group('Ocorrencia map round-trip', () {
    test('toMap/fromMap preserva os campos', () {
      final original = Ocorrencia(
        id: 'x1',
        autorId: 'uid123',
        descricao: 'Teste de ronda',
        criadaEm: DateTime.utc(2026, 1, 2, 3, 4, 5),
        latitude: -23.5,
        longitude: -46.6,
        status: StatusOcorrencia.atendida,
      );
      final map = original.toMap();
      final restored = Ocorrencia.fromMap('x1', map);
      expect(restored.autorId, original.autorId);
      expect(restored.descricao, original.descricao);
      expect(restored.latitude, original.latitude);
      expect(restored.longitude, original.longitude);
      expect(restored.status, original.status);
      expect(restored.criadaEm.toUtc(), original.criadaEm);
    });

    test('fromMap com campos ausentes não quebra', () {
      final restored = Ocorrencia.fromMap('x2', const {});
      expect(restored.descricao, '');
      expect(restored.status, StatusOcorrencia.aberta);
      expect(restored.temLocalizacao, isFalse);
    });
  });

  group('statusLabel', () {
    test('cobre os três estados', () {
      expect(statusLabel(StatusOcorrencia.aberta), 'Aberta');
      expect(statusLabel(StatusOcorrencia.atendida), 'Em atendimento');
      expect(statusLabel(StatusOcorrencia.fechada), 'Fechada');
    });
  });
}
