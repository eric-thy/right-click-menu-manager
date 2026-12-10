import 'package:flutter/material.dart';

import 'app_state.dart';
import 'models.dart';
import 'pages/about_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/entries_page.dart';
import 'pages/settings_page.dart';
import 'theme.dart';
import 'widgets/sidebar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RightClickMenuManagerApp());
}

class RightClickMenuManagerApp extends StatelessWidget {
  const RightClickMenuManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '右键菜单管理器',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final AppState _state = AppState();
  int _lastToast = 0;

  @override
  void initState() {
    super.initState();
    _state.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        _flushToast();
        return Scaffold(
          body: Stack(
            children: [
              Row(
                children: [
                  AppSidebar(
                    state: _state,
                    onSelect: _state.selectSection,
                  ),
                  Expanded(
                    child: Container(
                      color: AppColors.background,
                      child: Column(
                        children: [
                          if (_state.refreshing)
                            const LinearProgressIndicator(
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
              if (_state.busyGlobal)
                Positioned.fill(
                  child: Container(
                    color: const Color(0x2B000000),
                    child: const Center(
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
    if (_state.isLoading) {
      return const _LoadingView();
    }
    if (_state.fatalError != null && _state.scan == null) {
      return _FatalView(message: _state.fatalError!, onRetry: _state.refresh);
    }
    final page = switch (_state.section) {
      NavSection.dashboard => DashboardPage(state: _state),
      NavSection.settings => SettingsPage(state: _state),
      NavSection.about => AboutPage(state: _state),
      _ => EntriesPage(state: _state),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(
        key: ValueKey(_state.section),
        child: page,
      ),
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
            backgroundColor: error ? const Color(0xFF8F3D3D) : null,
            content: Text(message),
            duration: Duration(seconds: error ? 5 : 3),
          ),
        );
    });
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(19),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Image.asset('assets/app.png', fit: BoxFit.contain),
          ),
          const SizedBox(height: 18),
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          const SizedBox(height: 12),
          const Text(
            '正在扫描右键菜单…',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FatalView extends StatelessWidget {
  const _FatalView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(24),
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
                  child: const Icon(
                    Icons.error_outline_rounded,
                    size: 19,
                    color: AppColors.red,
                  ),
                ),
                const SizedBox(width: 11),
                const Text(
                  '扫描组件没有启动',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SelectableText(
              message,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.55,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('重试'),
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
  const _BusyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: const Row(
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
