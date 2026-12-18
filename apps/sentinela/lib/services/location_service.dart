import 'package:geolocator/geolocator.dart';

/// Resultado tipado: separa "sem permissão" de "sem sinal de GPS" de
/// "localização obtida" — a tela decide o que mostrar em cada caso.
sealed class LocalizacaoResultado {
  const LocalizacaoResultado();
}

class LocalizacaoOk extends LocalizacaoResultado {
  final double latitude;
  final double longitude;
  const LocalizacaoOk(this.latitude, this.longitude);
}

class LocalizacaoSemPermissao extends LocalizacaoResultado {
  const LocalizacaoSemPermissao();
}

class LocalizacaoServicoDesligado extends LocalizacaoResultado {
  const LocalizacaoServicoDesligado();
}

class LocalizacaoFalhou extends LocalizacaoResultado {
  final String motivo;
  const LocalizacaoFalhou(this.motivo);
}

class LocationService {
  Future<LocalizacaoResultado> obterLocalizacaoAtual() async {
    final servicoLigado = await Geolocator.isLocationServiceEnabled();
    if (!servicoLigado) return const LocalizacaoServicoDesligado();

    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      return const LocalizacaoSemPermissao();
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocalizacaoOk(pos.latitude, pos.longitude);
    } catch (e) {
      return LocalizacaoFalhou(e.toString());
    }
  }
}
