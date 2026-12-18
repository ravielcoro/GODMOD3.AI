import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ocorrencia.dart';
import '../services/auth_service.dart';
import '../services/ocorrencia_service.dart';
import 'nova_ocorrencia_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final _ocorrenciaService = OcorrenciaService();
  final _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ocorrências'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: _auth.sair,
          ),
        ],
      ),
      body: StreamBuilder<List<Ocorrencia>>(
        stream: _ocorrenciaService.streamOcorrencias(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final lista = snapshot.data!;
          if (lista.isEmpty) {
            return const Center(
                child: Text('Nenhuma ocorrência registrada ainda.'));
          }
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final o = lista[i];
              return ListTile(
                leading: _iconeStatus(o.status),
                title: Text(o.descricao),
                subtitle: Text(
                  '${statusLabel(o.status)} · ${DateFormat('dd/MM HH:mm').format(o.criadaEm)}',
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NovaOcorrenciaScreen()),
        ),
        icon: const Icon(Icons.add_alert),
        label: const Text('Nova ocorrência'),
      ),
    );
  }

  Widget _iconeStatus(StatusOcorrencia s) {
    switch (s) {
      case StatusOcorrencia.aberta:
        return const Icon(Icons.error_outline, color: Colors.red);
      case StatusOcorrencia.atendida:
        return const Icon(Icons.pending_outlined, color: Colors.orange);
      case StatusOcorrencia.fechada:
        return const Icon(Icons.check_circle_outline, color: Colors.green);
    }
  }
}
