### Funcionalidades
- **O celular avisa na hora do lembrete** (#8). A notificação chega na hora marcada, mesmo com o app fechado e depois de reiniciar o celular, com os botões Concluir e Adiar 10 min. O lembrete do dia todo avisa às 9h. Ao salvar o primeiro lembrete com aviso, o app explica para que servem as notificações antes de pedir; em Ajustes dá para ver se estão ligadas.
  - Técnico: flutter_local_notifications com alarme exato (USE_EXACT_ALARM), coluna Lembrete.AdiadoPara e compileSdk 37 (ADR 0007).
