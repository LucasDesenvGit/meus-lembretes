import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Guardar e escolher um arquivo pelo seletor do Android (SAF), com o
/// `file_picker` (#12, ADR 0008): a pessoa escolhe o lugar (Drive,
/// Downloads, e-mail), e o app não pede permissão de armazenamento.

/// Guarda [bytes] com o [nome] onde a pessoa escolher; `false` se ela desistiu.
typedef SalvarArquivo = Future<bool> Function(String nome, Uint8List bytes);

/// Os bytes do arquivo que a pessoa escolheu; `null` se ela desistiu.
typedef EscolherArquivo = Future<Uint8List?> Function();

Future<bool> salvarPeloSistema(String nome, Uint8List bytes) async =>
    await FilePicker.saveFile(
      fileName: nome,
      bytes: bytes,
      dialogTitle: 'Onde guardar a cópia',
    ) !=
    null;

Future<Uint8List?> escolherPeloSistema() async {
  final arquivo = await FilePicker.pickFile(dialogTitle: 'Escolha a cópia');
  return arquivo?.readAsBytes();
}
