import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faz o papel do Android do outro lado do `flutter_local_notifications`
/// (#8): guarda cada chamada que o app faz e responde como o celular
/// responderia. O plugin fala com o Android por este canal, então o teste
/// confere o que seria agendado sem um celular e sem uma camada só para teste.
class AndroidFalso {
  static const canal = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );

  /// Se a pessoa já deixou o app mostrar notificações.
  bool ligadas = false;

  /// O que a pessoa responde ao pedido do Android.
  bool permitirAoPedir = true;

  /// Os ids das notificações que estão na barra.
  List<int> mostradas = [];

  final chamadas = <MethodCall>[];

  /// Liga o falso até o fim do teste. Nos testes do Flutter o
  /// `defaultTargetPlatform` já é Android; falta registrar o lado Dart.
  void instalar() {
    TestWidgetsFlutterBinding.ensureInitialized();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canal, (chamada) async {
      chamadas.add(chamada);
      switch (chamada.method) {
        case 'areNotificationsEnabled':
          return ligadas;
        case 'requestNotificationsPermission':
          ligadas = permitirAoPedir;
          return ligadas;
        case 'getActiveNotifications':
          return [
            for (final id in mostradas) {'id': id},
          ];
        case 'initialize':
          return true;
      }
      return null;
    });
    addTearDown(() => mensageiro.setMockMethodCallHandler(canal, null));
  }

  List<MethodCall> de(String metodo) =>
      chamadas.where((c) => c.method == metodo).toList();

  /// Os argumentos de cada `zonedSchedule`, na ordem.
  List<Map<Object?, Object?>> get agendados => [
    for (final c in de('zonedSchedule')) c.arguments as Map<Object?, Object?>,
  ];

  /// Os ids agendados pelo último reagendamento (depois do último
  /// `cancelAllPendingNotifications`).
  List<int> get agendadosAgora {
    final ultimo = chamadas.lastIndexWhere(
      (c) => c.method == 'cancelAllPendingNotifications',
    );
    return [
      for (final c in chamadas.skip(ultimo + 1))
        if (c.method == 'zonedSchedule')
          (c.arguments as Map<Object?, Object?>)['id']! as int,
    ];
  }
}
