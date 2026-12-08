import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthService {
  static const String _salt = 'metal_nobre_taguatinga_2026';

  /// Gera hash SHA-256 com salt para validação local do PIN operacional (RNF01)
  String gerarHashPin(String pin) {
    final bytes = utf8.encode('$_salt:$pin');
    return sha256.convert(bytes).toString();
  }

  bool validarPinOperacional(String pinDigitado, String hashArmazenado) {
    if (pinDigitado.trim().length != 6) return false;
    return gerarHashPin(pinDigitado.trim()) == hashArmazenado;
  }
}