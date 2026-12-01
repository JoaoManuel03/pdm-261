import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/cep.dart';

class CepException implements Exception {
  final String mensagem;
  CepException(this.mensagem);

  @override
  String toString() => mensagem;
}

class CepService {
  static const _base = 'https://viacep.com.br/ws';
  static const _timeout = Duration(seconds: 10);

  Future<Cep> buscar(String cep) async {
    final limpo = cep.replaceAll(RegExp(r'\D'), '');
    if (limpo.length != 8) {
      throw CepException('O CEP deve ter 8 dígitos.');
    }

    final uri = Uri.parse('$_base/$limpo/json/');

    try {
      final resposta = await http.get(uri).timeout(_timeout);

      if (resposta.statusCode != 200) {
        throw CepException(
            'Serviço indisponível no momento (código ${resposta.statusCode}).');
      }

      final dados =
          jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;

      // A ViaCEP responde {"erro": true} para CEPs inexistentes.
      if (dados['erro'] == true) {
        throw CepException('CEP não encontrado.');
      }

      return Cep.fromJson(dados);
    } on TimeoutException {
      throw CepException('A conexão demorou demais. Tente novamente.');
    } on SocketException {
      throw CepException('Sem conexão com a internet.');
    } on http.ClientException {
      throw CepException('Não foi possível conectar ao servidor.');
    } on FormatException {
      throw CepException('O servidor enviou uma resposta inválida.');
    }
  }
}