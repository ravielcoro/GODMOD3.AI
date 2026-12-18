import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _emailCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  bool _carregando = false;
  String? _erro;
  bool _modoCadastro = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    final email = _emailCtrl.text.trim();
    final senha = _senhaCtrl.text;
    final erro = _modoCadastro
        ? await _auth.cadastrar(email, senha)
        : await _auth.entrar(email, senha);
    if (!mounted) return;
    setState(() {
      _carregando = false;
      _erro = erro;
    });
    // Navegação pós-login acontece pelo StreamBuilder em main.dart,
    // que escuta mudancasDeUsuario — não precisa navegar daqui.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.shield_outlined, size: 72),
                const SizedBox(height: 8),
                Text('Sentinela',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _senhaCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                ),
                if (_erro != null) ...[
                  const SizedBox(height: 12),
                  Text(_erro!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _carregando ? null : _enviar,
                  child: _carregando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_modoCadastro ? 'Criar conta' : 'Entrar'),
                ),
                TextButton(
                  onPressed: _carregando
                      ? null
                      : () => setState(() => _modoCadastro = !_modoCadastro),
                  child: Text(_modoCadastro
                      ? 'Já tenho conta'
                      : 'Criar conta nova'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
