import 'package:flutter/material.dart';

import 'models/app_screen.dart';
import 'screens/prototype_screens.dart';
import 'theme/tvoy_theme.dart';
import 'widgets/tvoy_components.dart';
import 'widgets/tvoy_logo.dart';

void main() {
  runApp(const TVOYApp());
}

class TVOYApp extends StatelessWidget {
  const TVOYApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TVOY: Night Letters',
      debugShowCheckedModeBanner: false,
      theme: buildTVOYTheme(),
      home: const PrototypeShell(),
    );
  }
}

class PrototypeShell extends StatefulWidget {
  const PrototypeShell({super.key});

  @override
  State<PrototypeShell> createState() => _PrototypeShellState();
}

class _PrototypeShellState extends State<PrototypeShell> {
  TVOYScreen _screen = TVOYScreen.home;
  PreviewMode _previewMode = PreviewMode.sample;
  final List<TVOYScreen> _history = [TVOYScreen.home];

  void _navigate(TVOYScreen screen) {
    setState(() {
      _previewMode = PreviewMode.sample;
      if (screen.isRoot) {
        _history
          ..clear()
          ..add(screen);
      } else if (screen != _screen) {
        _history.add(screen);
      }
      _screen = screen;
    });
  }

  void _goBack() {
    if (_history.length > 1) {
      setState(() {
        _history.removeLast();
        _screen = _history.last;
        _previewMode = PreviewMode.sample;
      });
    } else {
      _navigate(TVOYScreen.home);
    }
  }

  void _openScreenMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TVOYColors.pine,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Prototype screens',
                        style: TextStyle(fontFamily: 'serif', fontSize: 22),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: TVOYScreen.values.length,
                  itemBuilder: (context, index) {
                    final screen = TVOYScreen.values[index];
                    return ListTile(
                      leading: Icon(
                        _screenIcon(screen),
                        color: TVOYColors.gold,
                      ),
                      title: Text(screen.title),
                      trailing: _screen == screen
                          ? const Icon(Icons.check, color: TVOYColors.gold)
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        _navigate(screen);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _screenIcon(TVOYScreen screen) => switch (screen) {
    TVOYScreen.splash => Icons.nightlight_round,
    TVOYScreen.welcome => Icons.waving_hand_outlined,
    TVOYScreen.ageAndTerms => Icons.verified_user_outlined,
    TVOYScreen.profileSetup => Icons.person_outline,
    TVOYScreen.practice => Icons.auto_awesome_outlined,
    TVOYScreen.home => Icons.home_outlined,
    TVOYScreen.write => Icons.edit_outlined,
    TVOYScreen.sending => Icons.flight_takeoff_outlined,
    TVOYScreen.arrival => Icons.mark_email_unread_outlined,
    TVOYScreen.letters => Icons.mail_outline,
    TVOYScreen.chat => Icons.chat_bubble_outline,
    TVOYScreen.report => Icons.shield_outlined,
    TVOYScreen.ember => Icons.local_fire_department_outlined,
    TVOYScreen.me => Icons.face_outlined,
    TVOYScreen.settings => Icons.tune_rounded,
    TVOYScreen.styleGuide => Icons.palette_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final isRoot = _screen.isRoot;
    return Scaffold(
      appBar: AppBar(
        leading: isRoot
            ? null
            : IconButton(
                tooltip: 'Back',
                onPressed: _goBack,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        title: Row(
          children: [
            const TVOYLogoMark(concept: LogoConcept.mothLantern, size: 30),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _screen.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<PreviewMode>(
            tooltip: 'Preview screen state',
            icon: const Icon(Icons.tune_rounded),
            onSelected: (mode) => setState(() => _previewMode = mode),
            itemBuilder: (context) => PreviewMode.values
                .map(
                  (mode) => PopupMenuItem(
                    value: mode,
                    child: Row(
                      children: [
                        Icon(
                          mode == _previewMode
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: TVOYColors.gold,
                        ),
                        const SizedBox(width: 10),
                        Text('${mode.label} state'),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          IconButton(
            tooltip: 'Browse prototype screens',
            onPressed: _openScreenMenu,
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
      body: NightBackdrop(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _previewMode == PreviewMode.sample
                    ? PrototypeScreen(
                        key: ValueKey('screen-${_screen.name}'),
                        screen: _screen,
                        onNavigate: _navigate,
                      )
                    : StatePreview(
                        key: ValueKey(
                          'state-${_previewMode.name}-${_screen.name}',
                        ),
                        mode: _previewMode,
                        screenName: _screen.title.toLowerCase(),
                        onRetry: () =>
                            setState(() => _previewMode = PreviewMode.sample),
                      ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: isRoot
          ? NavigationBar(
              selectedIndex: _screen.navigationIndex!,
              onDestinationSelected: (index) => _navigate(switch (index) {
                0 => TVOYScreen.home,
                1 => TVOYScreen.letters,
                _ => TVOYScreen.me,
              }),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mail_outline_rounded),
                  selectedIcon: Icon(Icons.mark_email_read_rounded),
                  label: 'Letters',
                ),
                NavigationDestination(
                  icon: Icon(Icons.face_outlined),
                  selectedIcon: Icon(Icons.face_rounded),
                  label: 'Me',
                ),
              ],
            )
          : null,
    );
  }
}
