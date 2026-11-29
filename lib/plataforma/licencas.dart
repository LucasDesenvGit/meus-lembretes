import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Põe a licença da Plus Jakarta Sans na tela de licenças do app, como a OFL
/// pede para quem distribui a fonte (ADR 0005).
void registrarLicencas() {
  LicenseRegistry.addLicense(() async* {
    final texto = await rootBundle.loadString('assets/fontes/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Plus Jakarta Sans'], texto);
  });
}
