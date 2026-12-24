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
  static const _dailySendLimit = 5;

  TVOYScreen _screen = TVOYScreen.splash;
  int _freeLettersUsed = 0;
  int _bonusLetters = 0;
  String _handle = 'Fernlight';
  final List<TVOYScreen> _history = [TVOYScreen.splash];

  void _navigate(TVOYScreen screen) {
    setState(() {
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
      });
    } else {
      _navigate(TVOYScreen.home);
    }
  }

  void _sendLetter() {
    if (_freeLettersUsed == _dailySendLimit && _bonusLetters == 0) return;

    if (_freeLettersUsed < _dailySendLimit) {
      _freeLettersUsed++;
    } else {
      _bonusLetters--;
    }
    _navigate(TVOYScreen.sending);
  }

  void _grantBonusLetter() {
    setState(() => _bonusLetters++);
  }

  void _setHandle(String handle) {
    setState(() => _handle = handle);
  }

  @override
  Widget build(BuildContext context) {
    final isRoot = _screen.isRoot;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      appBar: _screen == TVOYScreen.splash
          ? null
          : AppBar(
              leading: isRoot
                  ? null
                  : IconButton(
                      tooltip: 'Back',
                      onPressed: _goBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
              title: Row(
                children: [
                  const TVOYLogoMark(concept: LogoConcept.firefly, size: 30),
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
            ),
      body: NightBackdrop(
        child: SafeArea(
          top: _screen == TVOYScreen.splash,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: AnimatedSwitcher(
                duration: reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: PrototypeScreen(
                  key: ValueKey('screen-${_screen.name}'),
                  screen: _screen,
                  onNavigate: _navigate,
                  freeLettersRemaining: _dailySendLimit - _freeLettersUsed,
                  bonusLetters: _bonusLetters,
                  handle: _handle,
                  onSend: _sendLetter,
                  onGrantBonusLetter: _grantBonusLetter,
                  onHandleSelected: _setHandle,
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
                  selectedIcon: Icon(Icons.mail_rounded),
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
