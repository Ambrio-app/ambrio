import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bloqueio de captura de tela (feat 0061). No Android liga o `FLAG_SECURE` da janela: sem print, sem
/// gravação de tela e com a miniatura dos apps recentes em branco. Em outra plataforma, ou se o canal
/// não existir (testes), não faz nada.
abstract class ScreenCapture {
  Future<void> block(bool value);
}

class ChannelScreenCapture implements ScreenCapture {
  const ChannelScreenCapture();

  static const MethodChannel _channel = MethodChannel('ambrio/captura');

  @override
  Future<void> block(bool value) async {
    try {
      await _channel.invokeMethod<void>('block', value);
    } on MissingPluginException {
      // Sem a parte nativa (teste ou outra plataforma): nada a bloquear.
    } on PlatformException {
      // Não derruba o app por causa do bloqueio.
    }
  }
}

final screenCaptureProvider = Provider<ScreenCapture>((ref) => const ChannelScreenCapture());
