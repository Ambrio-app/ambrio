import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/platform/screen_capture.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/entries/presentation/recurrence_sync.dart';
import 'features/settings/domain/appearance.dart';
import 'features/settings/presentation/settings_providers.dart';

/// Raiz do app: tema, localização e roteamento.
class AmbrioApp extends ConsumerStatefulWidget {
  const AmbrioApp({super.key});

  @override
  ConsumerState<AmbrioApp> createState() => _AmbrioAppState();
}

class _AmbrioAppState extends ConsumerState<AmbrioApp> {
  // O router guarda o histórico de navegação, então precisa sobreviver aos
  // rebuilds — daí o State em vez de criá-lo dentro do build.
  // A pergunta dos recorrentes atrasados abre um diálogo acima de todas as telas.
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router = createAppRouter(navigatorKey: _navigatorKey);

  // O aviso dos recorrentes lançados sai por aqui (a sincronização mora acima das telas).
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  // Celular (menor lado abaixo de 600 dp): só em pé; o teclado cobria quase tudo com o aparelho deitado
  // (júri da 1.3.0). Tablet fica livre, e a acessibilidade de quem usa o aparelho num suporte também.
  bool? _phone;
  void _lockPhoneToPortrait(double shortestSide) {
    final phone = shortestSide < 600;
    if (phone == _phone) return;
    _phone = phone;
    SystemChrome.setPreferredOrientations(
      phone ? const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown] : DeviceOrientation.values,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Enquanto o banco não responde, vale o padrão (segue o sistema).
    final appearance = ref.watch(appearanceProvider).value ?? const Appearance();
    // Bloqueio de captura (feat 0061): vale já na abertura e a cada vez que a pessoa muda a opção.
    ref.listen(blockCaptureProvider, (_, next) => next.whenData(ref.read(screenCaptureProvider).block));
    return MaterialApp.router(
      title: 'Ambrio',
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: appearance.highContrast),
      darkTheme: AppTheme.dark(highContrast: appearance.highContrast),
      themeMode: appearance.themeMode.flutter,
      // O tamanho escolhido multiplica o do sistema, não o substitui.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        _lockPhoneToPortrait(media.size.shortestSide);
        return RecurrenceSync(
          messengerKey: _messengerKey,
          navigatorKey: _navigatorKey,
          child: MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(1.0) * appearance.textScale,
              ),
            ),
            child: child!,
          ),
        );
      },
      routerConfig: _router,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
