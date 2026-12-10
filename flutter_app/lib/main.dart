import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'widgets/localized_text.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:window_manager/legacy.dart';

import 'app_state.dart';
import 'models.dart';
import 'pages/about_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/entries_page.dart';
import 'pages/settings_page.dart';
import 'theme.dart';
import 'widgets/motion.dart';
import 'widgets/sidebar.dart';
import 'widgets/title_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) {
    try {
      await windowManager.ensureInitialized();
      final options = WindowOptions(
        size: Size(1280, 820),
        minimumSize: Size(1080, 700),
        center: true,
        backgroundColor: Color(0xFFF2F3F5),
        titleBarStyle: TitleBarStyle.hidden,
        title: '右键菜单管理器',
      );
      unawaited(
        windowManager.waitUntilReadyToShow(options, () async {
          await windowManager.show();
          await windowManager.focus();
        }),
      );
    } catch (_) {}
  }
  runApp(RightClickMenuManagerApp());
}

class RightClickMenuManagerApp extends StatefulWidget {
  RightClickMenuManagerApp({super.key});

  @override
  State<RightClickMenuManagerApp> createState() =>
      _RightClickMenuManagerAppState();
}

class _RightClickMenuManagerAppState extends State<RightClickMenuManagerApp>
    with WidgetsBindingObserver {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (_state.settings.themeMode == 'system') setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        final settings = _state.settings;
        final platformDark =
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark;
        final dark = settings.themeMode == 'dark' ||
            (settings.themeMode == 'system' && platformDark);
        final locale = switch (settings.language) {
          'zh' => const Locale('zh', 'CN'),
          'en' => const Locale('en'),
          _ => null,
        };
        return MaterialApp(
          title: '右键菜单管理器',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(
            dark: dark,
            accent: Color(settings.accentColor),
            fontFamily: settings.fontFamily,
          ),
          locale: locale,
          supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          localeResolutionCallback: (locale, supportedLocales) {
            if (locale?.languageCode == 'zh') return const Locale('zh', 'CN');
            return const Locale('en');
          },
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AppShell(state: _state),
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  AppShell({super.key, required this.state});

  final AppState state;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppState get _state => widget.state;
  int _lastToast = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        _flushToast();
        return Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  AppTitleBar(),
                  Expanded(
                    child: Row(
                      children: [
                        AppSidebar(
                          state: _state,
                          onSelect: _state.selectSection,
                          collapsed: _state.settings.sidebarCollapsed,
                          onToggle: () => _state.setSidebarCollapsed(
                            !_state.settings.sidebarCollapsed,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: AppColors.background,
                            child: Column(
                              children: [
                                if (_state.refreshing)
                                  LinearProgressIndicator(
                                    minHeight: 2,
                                    backgroundColor: Colors.transparent,
                                  ),
                                Expanded(child: _content()),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_state.busyGlobal)
                Positioned.fill(
                  child: Container(
                    color: Color(0x2B000000),
                    child: Center(
                      child: _BusyCard(),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _content() {
    late final Widget view;
    late final String key;
    if (_state.isLoading) {
      view = _LoadingView();
      key = 'loading';
    } else if (_state.fatalError != null && _state.scan == null) {
      view = _FatalView(message: _state.fatalError!, onRetry: _state.refresh);
      key = 'fatal';
    } else {
      view = switch (_state.section) {
        NavSection.dashboard => DashboardPage(state: _state),
        NavSection.settings => SettingsPage(state: _state),
        NavSection.about => AboutPage(state: _state),
        _ => EntriesPage(state: _state),
      };
      key = _state.section.name;
    }
    return SmoothSwitcher(
      child: KeyedSubtree(key: ValueKey(key), child: view),
    );
  }

  void _flushToast() {
    if (_state.toastSerial == _lastToast) return;
    _lastToast = _state.toastSerial;
    final message = _state.toastMessage;
    if (message == null || message.isEmpty) return;
    final error = _state.toastError;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: error ? Color(0xFF8F3D3D) : null,
            content: Text(message),
            duration: Duration(seconds: error ? 5 : 3),
          ),
        );
    });
  }
}

class _LoadingView extends StatelessWidget {
  _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            padding: EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(19),
              boxShadow: [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Image.asset('assets/app.png', fit: BoxFit.contain),
          ),
          SizedBox(height: 18),
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          SizedBox(height: 12),
          Text(
            '正在扫描右键菜单…',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FatalView extends StatelessWidget {
  _FatalView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 520,
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.redSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 19,
                    color: AppColors.red,
                  ),
                ),
                SizedBox(width: 11),
                Text(
                  '扫描组件没有启动',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            SelectableText(
              message,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.55,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 18),
            Row(
              children: [
                FilledButton(
                  onPressed: onRetry,
                  child: Text('重试'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BusyCard extends StatelessWidget {
  _BusyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 17,
            height: 17,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 11),
          Text(
            '正在处理…',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
