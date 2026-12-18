import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ocorrencia.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/ocorrencia_service.dart';

class NovaOcorrenciaScreen extends StatefulWidget {
  const NovaOcorrenciaScreen({super.key});

  @override
  State<NovaOcorrenciaScreen> createState() => _NovaOcorrenciaScreenState();
}

class _NovaOcorrenciaScreenState extends State<NovaOcorrenciaScreen> {
  final _descricaoCtrl = TextEditingController();
  final _ocorrenciaService = OcorrenciaService();
  final _locationService = LocationService();
  final _auth = AuthService();

  File? _foto;
  double? _lat;
  double? _lng;
  bool _buscandoLocal = false;
  bool _enviando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _buscarLocalizacao();
  }

  @override
  void dispose() {
    _descricaoCtrl.dispose();
    super.dispose();
  }

  Future<void> _buscarLocalizacao() async {
    setState(() => _buscandoLocal = true);
    final r = await _locationService.obterLocalizacaoAtual();
    if (!mounted) return;
    setState(() {
      _buscandoLocal = false;
      switch (r) {
        case LocalizacaoOk(:final latitude, :final longitude):
          _lat = latitude;
          _lng = longitude;
        case LocalizacaoSemPermissao():
          _erro = 'Permissão de localização negada.';
        case LocalizacaoServicoDesligado():
          _erro = 'Ative o GPS do celular.';
        case LocalizacaoFalhou(:final motivo):
          _erro = 'Não deu pra pegar a localização: $motivo';
      }
    });
  }

  Future<void> _tirarFoto() async {
    final picker = ImagePicker();
    final arquivo = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (arquivo != null) {
      setState(() => _foto = File(arquivo.path));
    }
  }

  Future<void> _enviar() async {
    final erroValidacao = validarDescricao(_descricaoCtrl.text);
    if (erroValidacao != null) {
      setState(() => _erro = erroValidacao);
      return;
    }
    final usuario = _auth.usuarioAtual;
    if (usuario == null) {
      setState(() => _erro = 'Sessão expirada, entre novamente.');
      return;
    }

    setState(() {
      _enviando = true;
      _erro = null;
    });

    final coordOk = coordenadaValida(_lat, _lng);
    final ocorrencia = Ocorrencia(
      id: '',
      autorId: usuario.uid,
      descricao: _descricaoCtrl.text.trim(),
      criadaEm: DateTime.now(),
      latitude: coordOk ? _lat : null,
      longitude: coordOk ? _lng : null,
    );

    try {
      await _ocorrenciaService.criar(ocorrencia, foto: _foto);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = 'Falha ao enviar: $e';
        _enviando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova ocorrência')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _descricaoCtrl,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'O que está acontecendo?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _tirarFoto,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(_foto == null ? 'Anexar foto' : 'Trocar foto'),
            ),
            if (_foto != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_foto!, height: 180, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _lat != null ? Icons.location_on : Icons.location_off,
                  color: _lat != null ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_buscandoLocal
                      ? 'Buscando localização...'
                      : _lat != null
                          ? 'Localização: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'
                          : 'Sem localização'),
                ),
                if (!_buscandoLocal)
                  TextButton(
                    onPressed: _buscarLocalizacao,
                    child: const Text('Tentar de novo'),
                  ),
              ],
            ),
            if (_erro != null) ...[
              const SizedBox(height: 12),
              Text(_erro!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _enviando ? null : _enviar,
              child: _enviando
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Enviar ocorrência'),
            ),
          ],
        ),
      ),
    );
  }
}
