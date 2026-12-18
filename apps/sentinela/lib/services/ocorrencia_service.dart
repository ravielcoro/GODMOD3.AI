import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/ocorrencia.dart';

/// Lê e grava ocorrências no Firestore/Storage. Toda validação de conteúdo
/// (texto, coordenada) acontece em models/ocorrencia.dart antes de chegar
/// aqui — este serviço assume dados já válidos.
class OcorrenciaService {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  OcorrenciaService({FirebaseFirestore? db, FirebaseStorage? storage})
      : _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _colecao =>
      _db.collection('ocorrencias');

  Stream<List<Ocorrencia>> streamOcorrencias() {
    return _colecao
        .orderBy('criadaEm', descending: true)
        .limit(200)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Ocorrencia.fromMap(d.id, d.data())).toList());
  }

  Future<String> criar(Ocorrencia o, {File? foto}) async {
    String? fotoUrl;
    if (foto != null) {
      fotoUrl = await _enviarFoto(foto, o.autorId);
    }
    final doc = await _colecao.add(o.copyWith(fotoUrl: fotoUrl).toMap());
    return doc.id;
  }

  Future<String> _enviarFoto(File foto, String autorId) async {
    final nome =
        '${autorId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref('ocorrencias/$nome');
    final task = await ref.putFile(foto);
    return task.ref.getDownloadURL();
  }
}
