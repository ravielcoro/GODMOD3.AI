// ARQUIVO PLACEHOLDER — NÃO USE EM PRODUÇÃO.
//
// Os valores abaixo são UNSET de propósito. Rode:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// na raiz do projeto, com o SEU projeto Firebase escolhido. Isso
// sobrescreve este arquivo com as chaves reais do seu app — chave de API,
// appId, projectId etc. não existem ainda e não foram inventados aqui.
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web não configurado. Rode flutterfire configure.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Plataforma não configurada. Rode flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'UNSET',
    appId: 'UNSET',
    messagingSenderId: 'UNSET',
    projectId: 'UNSET',
    storageBucket: 'UNSET',
  );
}
