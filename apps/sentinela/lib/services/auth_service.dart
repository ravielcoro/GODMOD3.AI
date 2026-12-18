import 'package:firebase_auth/firebase_auth.dart';

/// Fina camada sobre o FirebaseAuth — mantém a tela sem lógica de auth.
class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get mudancasDeUsuario => _auth.authStateChanges();

  User? get usuarioAtual => _auth.currentUser;

  Future<String?> entrar(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: senha);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mensagemAmigavel(e.code);
    }
  }

  Future<String?> cadastrar(String email, String senha) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: senha);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mensagemAmigavel(e.code);
    }
  }

  Future<void> sair() => _auth.signOut();

  String _mensagemAmigavel(String code) {
    switch (code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Já existe conta com este e-mail.';
      case 'weak-password':
        return 'Senha muito fraca (mínimo 6 caracteres).';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Erro ao autenticar ($code).';
    }
  }
}
