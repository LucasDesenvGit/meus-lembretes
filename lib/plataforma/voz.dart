import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Por que a voz parou sem a frase.
enum FalhaDaVoz {
  /// Não ouviu nada, ou não entendeu: dá para tentar de novo.
  naoOuviu,

  /// Sem a permissão do microfone.
  semPermissao,

  /// Sem internet, e o português não está baixado no celular.
  semInternet,

  /// Outro erro do reconhecimento do celular.
  outra,
}

/// O reconhecimento de voz do celular (#24, ADR 0009). A tela só conhece
/// esta interface; o teste troca por uma falsa.
abstract class Voz {
  /// Se o app já tem a permissão do microfone (não pede).
  Future<bool> temPermissao();

  /// Prepara o reconhecimento e pede a permissão do microfone, se faltar.
  /// `false`: sem permissão ou sem reconhecimento de voz no celular.
  Future<bool> preparar();

  /// Ouve uma frase. [aoOuvir] recebe o texto enquanto a pessoa fala e, por
  /// fim, com `terminou`; [aoFalhar], o motivo de ter parado sem frase.
  Future<void> ouvir({
    required void Function(String texto, bool terminou) aoOuvir,
    required void Function(FalhaDaVoz falha) aoFalhar,
  });

  /// Para de ouvir e entrega o que ouviu até aqui.
  Future<void> parar();

  /// Para de ouvir e descarta.
  Future<void> cancelar();
}

/// A voz pelo `speech_to_text`, que usa o reconhecimento do próprio Android
/// (na maioria dos celulares, o do Google). O app não pede `INTERNET` nem
/// Bluetooth: só o microfone.
class VozDoCelular implements Voz {
  final _stt = SpeechToText();
  void Function(String, bool)? _aoOuvir;
  void Function(FalhaDaVoz)? _aoFalhar;
  var _ouviuAlgo = false;

  @override
  Future<bool> temPermissao() => _stt.hasPermission;

  @override
  Future<bool> preparar() async {
    try {
      // O speech_to_text guarda os ouvintes da primeira vez: eles chamam os
      // de agora.
      return await _stt.initialize(
        onError: _erro,
        onStatus: _situacao,
        options: [SpeechToText.androidNoBluetooth],
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> ouvir({
    required void Function(String texto, bool terminou) aoOuvir,
    required void Function(FalhaDaVoz falha) aoFalhar,
  }) async {
    _aoOuvir = aoOuvir;
    _aoFalhar = aoFalhar;
    _ouviuAlgo = false;
    await _stt.listen(
      onResult: _resultado,
      listenOptions: SpeechListenOptions(
        localeId: 'pt_BR',
        cancelOnError: true,
        partialResults: true,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  void _resultado(SpeechRecognitionResult resultado) {
    final texto = resultado.recognizedWords;
    if (texto.trim().isNotEmpty) _ouviuAlgo = true;
    _aoOuvir?.call(texto, resultado.finalResult);
  }

  void _erro(SpeechRecognitionError erro) {
    final falha = switch (erro.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => FalhaDaVoz.naoOuviu,
      'error_permission' => FalhaDaVoz.semPermissao,
      'error_network' ||
      'error_network_timeout' ||
      'error_server' ||
      'error_server_disconnected' ||
      'error_language_unavailable' => FalhaDaVoz.semInternet,
      _ => FalhaDaVoz.outra,
    };
    _aoFalhar?.call(falha);
  }

  void _situacao(String situacao) {
    if (situacao == SpeechToText.doneStatus && !_ouviuAlgo) {
      _aoFalhar?.call(FalhaDaVoz.naoOuviu);
    }
  }

  @override
  Future<void> parar() => _stt.stop();

  @override
  Future<void> cancelar() => _stt.cancel();
}
