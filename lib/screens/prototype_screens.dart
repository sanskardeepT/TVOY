import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_screen.dart';
import '../theme/tvoy_theme.dart';
import '../widgets/tvoy_components.dart';
import '../widgets/tvoy_logo.dart';

typedef ScreenNavigation = void Function(TVOYScreen screen);

const _sampleIncomingLetters = [
  (sender: 'Mira', preview: 'A small kindness stayed with me today.'),
  (
    sender: 'PineEcho',
    preview: 'Do you ever feel more hopeful after a late walk?',
  ),
  (sender: 'River', preview: 'The rain made the whole city feel softer.'),
];

final _emailPattern = RegExp(
  r'\b[\w.!#$%&’*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+\b',
  caseSensitive: false,
);
final _contactUrlPattern = RegExp(
  r'\b(?:https?://|www\.)?\S*(?:instagram\.com|t\.me|wa\.me|snapchat\.com|discord\.gg|discord\.com/invite)\S*',
  caseSensitive: false,
);
final _socialHandlePattern = RegExp(
  r'\b(?:instagram|telegram|whatsapp|snapchat|discord|tiktok)\s*(?:id|username|handle)?\s*[:=@]\s*@?[\w.-]{3,}\b|(?<![\w.+-])@[A-Za-z0-9_.]{4,}',
  caseSensitive: false,
);
final _phonePattern = RegExp(r'(?<!\w)\+?\d[\d\s().-]{7,}\d(?!\w)');

bool _containsContactDetails(String text) {
  if (_emailPattern.hasMatch(text) ||
      _contactUrlPattern.hasMatch(text) ||
      _socialHandlePattern.hasMatch(text)) {
    return true;
  }

  return _phonePattern.allMatches(text).any((match) {
    final digits = match.group(0)!.replaceAll(RegExp(r'\D'), '').length;
    return digits >= 8 && digits <= 15;
  });
}

class PrototypeScreen extends StatelessWidget {
  const PrototypeScreen({
    required this.screen,
    required this.onNavigate,
    required this.freeLettersRemaining,
    required this.bonusLetters,
    required this.handle,
    required this.onSend,
    required this.onGrantBonusLetter,
    required this.onHandleSelected,
    super.key,
  });

  final TVOYScreen screen;
  final ScreenNavigation onNavigate;
  final int freeLettersRemaining;
  final int bonusLetters;
  final String handle;
  final VoidCallback onSend;
  final VoidCallback onGrantBonusLetter;
  final ValueChanged<String> onHandleSelected;

  @override
  Widget build(BuildContext context) {
    return switch (screen) {
      TVOYScreen.splash => SplashScreen(
        onContinue: () => onNavigate(TVOYScreen.welcome),
      ),
      TVOYScreen.welcome => WelcomeScreen(
        onContinue: () => onNavigate(TVOYScreen.ageAndTerms),
      ),
      TVOYScreen.ageAndTerms => AgeAndTermsScreen(
        onContinue: () => onNavigate(TVOYScreen.profileSetup),
        onOpenPolicies: () => onNavigate(TVOYScreen.policies),
      ),
      TVOYScreen.profileSetup => ProfileSetupScreen(
        initialHandle: handle,
        onHandleSelected: onHandleSelected,
        onContinue: () => onNavigate(TVOYScreen.practice),
      ),
      TVOYScreen.preferences => MatchingPreferencesScreen(),
      TVOYScreen.practice => PracticeScreen(
        onContinue: () => onNavigate(TVOYScreen.home),
      ),
      TVOYScreen.home => HomeScreen(onNavigate: onNavigate),
      TVOYScreen.write => WriteScreen(
        freeLettersRemaining: freeLettersRemaining,
        bonusLetters: bonusLetters,
        onSend: onSend,
        onGrantBonusLetter: onGrantBonusLetter,
        onOpenPlus: () => onNavigate(TVOYScreen.plus),
      ),
      TVOYScreen.sending => SendingScreen(
        onContinue: () => onNavigate(TVOYScreen.arrival),
      ),
      TVOYScreen.arrival => ArrivalScreen(
        onOpen: () => onNavigate(TVOYScreen.chat),
      ),
      TVOYScreen.letters => LettersScreen(onNavigate: onNavigate),
      TVOYScreen.chat => ChatScreen(onNavigate: onNavigate),
      TVOYScreen.report => ReportScreen(
        onDone: () => onNavigate(TVOYScreen.chat),
      ),
      TVOYScreen.ember => EmberScreen(onNavigate: onNavigate),
      TVOYScreen.me => MeScreen(handle: handle, onNavigate: onNavigate),
      TVOYScreen.settings => SettingsScreen(onNavigate: onNavigate),
      TVOYScreen.policies => PoliciesScreen(),
      TVOYScreen.plus => PlusScreen(),
      TVOYScreen.styleGuide => StyleGuideScreen(),
    };
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = !(TVOYMotion.maybeOf(context)?.enabled ?? false);
    final initialScale = reduceMotion ? 1.0 : 0.86;
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
      children: [
        const SizedBox(height: 18),
        ForestScene(
          height: 300,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: initialScale, end: 1),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 950),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: const TVOYLogoMark(
                concept: LogoConcept.firefly,
                size: 124,
                animated: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(child: TVOYWordmark(markSize: 0, fontSize: 35)),
        const SizedBox(height: 10),
        Text(
          'A quiet place to send a small truth.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        const PreviewNotice(),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.nightlight_round),
          label: const Text('Enter the night'),
        ),
      ],
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'A softer kind of hello',
          title: 'Write a letter. Leave room for a reply.',
          subtitle:
              'A private conversation begins only when both people choose.',
        ),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconCaption(
                icon: Icons.edit_note_rounded,
                title: 'Write without a profile photo',
                subtitle: 'Let your words arrive before anything else.',
              ),
              SizedBox(height: 20),
              IconCaption(
                icon: Icons.shield_moon_outlined,
                title: 'Your comfort comes first',
                subtitle:
                    'Safety tools are planned; they are not connected here.',
              ),
              SizedBox(height: 20),
              IconCaption(
                icon: Icons.favorite_border_rounded,
                title: 'Friendship or romance',
                subtitle: 'Choose a mode that feels right to you.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('See how it works'),
        ),
        const SizedBox(height: 12),
        Text(
          'No account or permission is needed for this preview.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class AgeAndTermsScreen extends StatefulWidget {
  const AgeAndTermsScreen({
    required this.onContinue,
    required this.onOpenPolicies,
    super.key,
  });

  final VoidCallback onContinue;
  final VoidCallback onOpenPolicies;

  @override
  State<AgeAndTermsScreen> createState() => _AgeAndTermsScreenState();
}

class _AgeAndTermsScreenState extends State<AgeAndTermsScreen> {
  bool _adultConfirmed = false;
  bool _acceptedPolicies = false;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Before the first letter',
          title: 'A space for adults.',
          subtitle: 'TVOY is intended for adults aged 18 and over.',
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  value: _adultConfirmed,
                  onChanged: (value) =>
                      setState(() => _adultConfirmed = value ?? false),
                  activeColor: TVOYColors.gold,
                  checkColor: TVOYColors.night,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('I am 18 or older'),
                  subtitle: const Text(
                    'Self-confirmation only; age verification is not connected.',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  value: _acceptedPolicies,
                  onChanged: (value) =>
                      setState(() => _acceptedPolicies = value ?? false),
                  activeColor: TVOYColors.gold,
                  checkColor: TVOYColors.night,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'I accept the preview rules and privacy note',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: widget.onOpenPolicies,
            child: const Text('Read terms, privacy, and safety notes'),
          ),
        ),
        const SizedBox(height: 12),
        const GlassCard(
          child: Text(
            'Keep it kind. No contact details, pressure, or money requests. Block or report when you need to.',
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: _adultConfirmed && _acceptedPolicies
              ? widget.onContinue
              : null,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    required this.initialHandle,
    required this.onHandleSelected,
    required this.onContinue,
    super.key,
  });

  final String initialHandle;
  final ValueChanged<String> onHandleSelected;
  final VoidCallback onContinue;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String _gender = 'Prefer not to say';
  String _targetAge = 'Any adult age';
  String _targetGender = 'Any gender';
  String _mode = 'Friends';
  late int _nickname;

  static const _nicknames = ['Fernlight', 'PineEcho', 'QuietComet'];

  @override
  void initState() {
    super.initState();
    _nickname = _nicknames.indexOf(widget.initialHandle);
    if (_nickname < 0) _nickname = 0;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'A few gentle choices',
          title: 'Choose your kind of hello.',
          subtitle:
              'Set who may write to you. No preference is widened without your say.',
        ),
        const SectionLabel('Your gender'),
        _ChoiceWrap(
          choices: const ['Woman', 'Man', 'Non-binary', 'Prefer not to say'],
          selected: _gender,
          onSelected: (value) => setState(() => _gender = value),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Who can send letters to you?'),
        const SectionLabel('Age'),
        _ChoiceWrap(
          choices: const ['Same age group', 'Any adult age'],
          selected: _targetAge,
          onSelected: (value) => setState(() => _targetAge = value),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Gender'),
        _ChoiceWrap(
          choices: const ['Same gender', 'Any gender'],
          selected: _targetGender,
          onSelected: (value) => setState(() => _targetGender = value),
        ),
        const SizedBox(height: 8),
        Text(
          'Broad age groups only. Your exact birth date is not collected here.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        const SectionLabel('Choose a mode'),
        ...[
          (
            'Just listen',
            'A quiet space to let something out.',
            Icons.hearing_outlined,
          ),
          (
            'Friends',
            'Meet someone new, without pressure.',
            Icons.people_outline_rounded,
          ),
          (
            'Singles',
            'Open to a romantic connection.',
            Icons.favorite_border_rounded,
          ),
          (
            'Pair',
            'A private place for someone you invite.',
            Icons.key_outlined,
          ),
        ].map(
          (item) => _ModeOption(
            title: item.$1,
            subtitle: item.$2,
            icon: item.$3,
            selected: _mode == item.$1,
            onTap: () => setState(() => _mode = item.$1),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'A mode shares your intention. It never promises a match.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        GlassCard(
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: TVOYColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _nicknames[_nickname % _nicknames.length],
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Choose a different handle',
                onPressed: () {
                  setState(
                    () => _nickname = (_nickname + 1) % _nicknames.length,
                  );
                  widget.onHandleSelected(_nicknames[_nickname]);
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: widget.onContinue,
          child: const Text('Continue with this name'),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose your handle before account creation. Handles are original, not character names.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class MatchingPreferencesScreen extends StatefulWidget {
  const MatchingPreferencesScreen({super.key});

  @override
  State<MatchingPreferencesScreen> createState() =>
      _MatchingPreferencesScreenState();
}

class _MatchingPreferencesScreenState extends State<MatchingPreferencesScreen> {
  String _age = 'Any adult age';
  String _gender = 'Any gender';

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Your boundaries, first',
          title: 'Who may write to you?',
          subtitle:
              'Preferences are not relaxed in the background. These choices are not saved in this preview.',
        ),
        const SectionLabel('Age'),
        _ChoiceWrap(
          choices: const ['Same age group', 'Any adult age'],
          selected: _age,
          onSelected: (value) => setState(() => _age = value),
        ),
        const SizedBox(height: 22),
        const SectionLabel('Gender'),
        _ChoiceWrap(
          choices: const ['Same gender', 'Any gender'],
          selected: _gender,
          onSelected: (value) => setState(() => _gender = value),
        ),
      ],
    );
  }
}

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Clearly automated · practice only',
          title: 'A note from the night.',
          subtitle: 'This is a sample exchange to show how a letter can feel.',
        ),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A little light for your first night',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: TVOYColors.ink),
              ),
              const SizedBox(height: 14),
              const Text(
                'Somewhere between the last train and the first star, someone else is awake too. You do not need to have the perfect words. A small true thing is enough.',
                style: TextStyle(fontSize: 16, fontFamily: 'serif'),
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '— A quiet voice · automated practice',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const GlassCard(
          child: IconCaption(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'A reply is part of the practice',
            subtitle: 'No stranger is involved in this example.',
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: onContinue,
          child: const Text('Enter the night'),
        ),
        TextButton(onPressed: onContinue, child: const Text('Skip for now')),
      ],
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'A slower kind of connection',
          title: 'Write into the quiet.',
          subtitle: 'Start with one honest thought.',
        ),
        Material(
          color: Colors.transparent,
          child: ForestScene(
            height: 238,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_sampleIncomingLetters.length} unopened letters',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: TVOYColors.paper),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      for (
                        var index = 0;
                        index < _sampleIncomingLetters.length;
                        index++
                      )
                        Expanded(
                          child: _IncomingLetterFirefly(
                            sender: _sampleIncomingLetters[index].sender,
                            index: index,
                            onTap: () => onNavigate(TVOYScreen.letters),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tap a light to open your letters',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'One moving light for each unopened letter.',
          textAlign: TextAlign.center,
          style: TextStyle(color: TVOYColors.mist, height: 1.45),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => onNavigate(TVOYScreen.write),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Write a letter'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${_sampleIncomingLetters.length} sample letters · not live',
          textAlign: TextAlign.center,
          style: TextStyle(color: TVOYColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class _IncomingLetterFirefly extends StatelessWidget {
  const _IncomingLetterFirefly({
    required this.sender,
    required this.index,
    required this.onTap,
  });

  final String sender;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final motion = TVOYMotion.maybeOf(context);
    final animation = motion?.animation;

    Widget flight(double progress) {
      final phase = progress * math.pi * 2 + index * 2.1;
      final offset = motion?.enabled == true
          ? Offset(math.sin(phase) * 4, math.cos(phase * 0.8) * 6)
          : Offset.zero;
      final glow = motion?.enabled == true
          ? 0.9 + math.sin(phase * 2) * 0.1
          : 1.0;
      return Semantics(
        button: true,
        label: 'Unopened letter from $sender',
        onTap: onTap,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Transform.translate(
                  offset: offset,
                  child: Opacity(
                    opacity: glow,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const TVOYLogoMark(
                          concept: LogoConcept.firefly,
                          size: 42,
                          animated: true,
                        ),
                        const SizedBox(height: 7),
                        Text(
                          sender,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: TVOYColors.paper,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (animation == null) return flight(0);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) =>
          flight(motion?.enabled == true ? animation.value : 0),
    );
  }
}

class WriteScreen extends StatefulWidget {
  const WriteScreen({
    required this.freeLettersRemaining,
    required this.bonusLetters,
    required this.onSend,
    required this.onGrantBonusLetter,
    required this.onOpenPlus,
    super.key,
  });

  final int freeLettersRemaining;
  final int bonusLetters;
  final VoidCallback onSend;
  final VoidCallback onGrantBonusLetter;
  final VoidCallback onOpenPlus;

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  final _controller = TextEditingController();
  String _mood = 'Warm';
  String _ageRange = 'Any adult age';
  String _genderRange = 'Any gender';
  bool _showPrompt = true;

  bool get _hasContactDetails => _containsContactDetails(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'To: someone, somewhere',
          title: 'What would you like to share?',
          subtitle: 'A small, honest thought is enough. Up to 500 characters.',
        ),
        if (_showPrompt) ...[
          GlassCard(
            padding: const EdgeInsets.fromLTRB(15, 13, 9, 13),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: TVOYColors.gold,
                  size: 19,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('What is one tiny thing that made today softer?'),
                ),
                IconButton(
                  tooltip: 'Hide opening line',
                  onPressed: () => setState(() => _showPrompt = false),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        PaperCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                maxLength: 500,
                minLines: 8,
                maxLines: 12,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  color: TVOYColors.ink,
                  fontFamily: 'serif',
                  fontSize: 18,
                  height: 1.55,
                ),
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  hintText: 'Start anywhere…',
                  hintStyle: TextStyle(color: Color(0xFF8B8190)),
                  counterText: '',
                ),
              ),
              Row(
                children: [
                  const Spacer(),
                  Text(
                    '${_controller.text.characters.length}/500',
                    style: const TextStyle(color: TVOYColors.ink, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionLabel('Choose a mood glow'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            GlowChip(
              label: 'Warm',
              color: TVOYColors.gold,
              selected: _mood == 'Warm',
              onTap: () => setState(() => _mood = 'Warm'),
            ),
            GlowChip(
              label: 'Calm',
              color: TVOYColors.calm,
              selected: _mood == 'Calm',
              onTap: () => setState(() => _mood = 'Calm'),
            ),
            GlowChip(
              label: 'Deep',
              color: TVOYColors.deep,
              selected: _mood == 'Deep',
              onTap: () => setState(() => _mood = 'Deep'),
            ),
            GlowChip(
              label: 'Tender',
              color: TVOYColors.sand,
              selected: _mood == 'Tender',
              onTap: () => setState(() => _mood = 'Tender'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SectionLabel('Who should receive it?'),
        const SectionLabel('Age'),
        _ChoiceWrap(
          choices: const ['Same age group', 'Any adult age'],
          selected: _ageRange,
          onSelected: (value) => setState(() => _ageRange = value),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Gender'),
        _ChoiceWrap(
          choices: const ['Same gender', 'Any gender'],
          selected: _genderRange,
          onSelected: (value) => setState(() => _genderRange = value),
        ),
        const SizedBox(height: 10),
        Text(
          'Your recipient choices stay in place. The preview never widens them automatically.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_hasContactDetails) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: TVOYColors.ember.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: TVOYColors.ember.withValues(alpha: 0.55),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: TVOYColors.sand, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Please remove contact details before continuing. This preview only checks common patterns; it cannot guarantee safety.',
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed:
              _controller.text.trim().isEmpty ||
                  _hasContactDetails ||
                  (widget.freeLettersRemaining == 0 && widget.bonusLetters == 0)
              ? null
              : widget.onSend,
          icon: const Icon(Icons.local_activity_outlined),
          label: const Text('Send firefly'),
        ),
        const SizedBox(height: 12),
        if (widget.freeLettersRemaining > 0)
          Text(
            '${widget.freeLettersRemaining} of 5 free letters left today.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          )
        else ...[
          Text(
            widget.bonusLetters > 0
                ? 'Your five free letters are sent. ${widget.bonusLetters} preview bonus available.'
                : 'Your five free letters are sent for today.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (widget.bonusLetters == 0) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => _showRewardedAdPreview(context),
              child: const Text('Preview an optional rewarded ad'),
            ),
            TextButton(
              onPressed: widget.onOpenPlus,
              child: const Text('See TVOY Plus'),
            ),
          ],
        ],
        const SizedBox(height: 6),
        Text(
          'Daily limit and safety checks are previews. Restarting resets this counter.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _showRewardedAdPreview(BuildContext context) async {
    final grant = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('One more letter?'),
        content: const Text(
          'In the finished app, this would be an optional rewarded video. No ad plays in this preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Grant one preview send'),
          ),
        ],
      ),
    );
    if (grant == true) widget.onGrantBonusLetter();
  }
}

class SendingScreen extends StatelessWidget {
  const SendingScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 32),
      children: [
        const SizedBox(height: 38),
        const Center(
          child: TVOYLogoMark(
            concept: LogoConcept.firefly,
            size: 128,
            animated: true,
          ),
        ),
        const SizedBox(height: 30),
        const PageHeading(
          title: 'Your words are floating…',
          subtitle: 'This sending ceremony is a prototype preview.',
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1600),
          builder: (context, value, child) => LinearProgressIndicator(
            value: value,
            color: TVOYColors.gold,
            backgroundColor: const Color(0x332E2448),
            minHeight: 3,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: onContinue,
          child: const Text('Continue preview'),
        ),
      ],
    );
  }
}

class ArrivalScreen extends StatelessWidget {
  const ArrivalScreen({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
      children: [
        const PreviewNotice(),
        const Center(
          child: TVOYLogoMark(
            concept: LogoConcept.firefly,
            size: 105,
            animated: true,
          ),
        ),
        const SizedBox(height: 20),
        const PageHeading(
          eyebrow: 'Sample interaction · not a live letter',
          title: 'A firefly arrived.',
          subtitle:
              'In the real app, you would choose when to open an arriving letter.',
        ),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'A note for a quiet night',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '“I hope you found one small reason to be gentle with yourself today.”',
                style: TextStyle(fontFamily: 'serif', fontSize: 17),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.brightness_1,
                    size: 10,
                    color: TVOYColors.gold,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Warm glow · sample',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: TVOYColors.ink),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          label: const Text('Open sample conversation'),
        ),
      ],
    );
  }
}

class LettersScreen extends StatelessWidget {
  const LettersScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Your private space',
          title: 'Letters.',
          subtitle: 'Sample inbox · not live people or messages.',
        ),
        for (final letter in _sampleIncomingLetters) ...[
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 2),
            leading: const TVOYLogoMark(
              concept: LogoConcept.firefly,
              size: 34,
              animated: true,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    letter.sender,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const Icon(
                  Icons.circle,
                  color: TVOYColors.gold,
                  size: 9,
                  semanticLabel: 'Unopened',
                ),
                const SizedBox(width: 7),
                Text(
                  'New',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: TVOYColors.gold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    letter.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Sample sender · not a real person',
                    style: TextStyle(color: TVOYColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            isThreeLine: true,
            onTap: () => onNavigate(TVOYScreen.chat),
          ),
          Divider(height: 1, color: TVOYColors.paper.withValues(alpha: 0.12)),
        ],
        const SizedBox(height: 14),
        const GlassCard(
          child: IconCaption(
            icon: Icons.hourglass_bottom_rounded,
            title: 'Keepsake',
            subtitle:
                'Both people choose Keep to let a real conversation stay past its usual expiry.',
          ),
        ),
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: () => onNavigate(TVOYScreen.write),
          icon: const Icon(Icons.add),
          label: const Text('Write a new letter'),
        ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PreviewNotice(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0x332E2448),
                child: Icon(Icons.nightlight_round, color: TVOYColors.gold),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sample conversation',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Preview only · no live person',
                      style: TextStyle(color: TVOYColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Conversation safety',
                onSelected: (value) {
                  if (value == 'report') {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      backgroundColor: TVOYColors.night,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      builder: (sheetContext) => SizedBox(
                        height: MediaQuery.sizeOf(sheetContext).height * 0.82,
                        child: ReportScreen(
                          onDone: () => Navigator.pop(sheetContext),
                        ),
                      ),
                    );
                  } else {
                    widget.onNavigate(TVOYScreen.ember);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'report',
                    child: Text('Report or block'),
                  ),
                  PopupMenuItem(value: 'pause', child: Text('Take a pause')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 22),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'A sample exchange · not a real chat',
                    style: TextStyle(fontSize: 11, color: TVOYColors.mist),
                  ),
                ),
              ),
              const _ChatBubble(
                text: 'I like the way the city sounds after the rain.',
                theirs: true,
              ),
              const _ChatBubble(
                text: 'It feels like everything gets a second chance.',
                theirs: false,
              ),
              const _ChatBubble(
                text: 'That is a lovely way to put it.',
                theirs: true,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_containsContactDetails(_controller.text))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Remove contact details before sending. This demo check is limited and not live moderation.',
                      style: TextStyle(color: TVOYColors.sand, fontSize: 12),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 4,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Write a preview message…',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send preview message',
                      onPressed: _containsContactDetails(_controller.text)
                          ? null
                          : () {
                              _controller.clear();
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Preview only — messages are not sent.',
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.text, required this.theirs});

  final String text;
  final bool theirs;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: theirs ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: theirs
              ? Colors.white.withValues(alpha: 0.08)
              : TVOYColors.gold.withValues(alpha: 0.18),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(theirs ? 4 : 18),
            bottomRight: Radius.circular(theirs ? 18 : 4),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String? _reason;
  bool _block = true;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const reasons = [
      'Harassment or bullying',
      'Sexual content or solicitation',
      'Scam or money request',
      'Contact details or spam',
      'Something else',
    ];
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'You are in control',
          title: 'Keep the night kind.',
          subtitle: 'This preview does not submit reports or apply blocks.',
        ),
        RadioGroup<String>(
          groupValue: _reason,
          onChanged: (value) => setState(() => _reason = value),
          child: Column(
            children: reasons
                .map(
                  (reason) => RadioListTile<String>(
                    value: reason,
                    activeColor: TVOYColors.gold,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    title: Text(reason),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _note,
          maxLength: 240,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Optional note for the safety team',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _block,
          onChanged: (value) => setState(() => _block = value),
          title: const Text('Block this person too'),
          subtitle: const Text(
            'Would stop future matching in a connected service.',
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _reason == null
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Preview only — no report was submitted.'),
                    ),
                  );
                  widget.onDone();
                },
          child: const Text('Submit report preview'),
        ),
      ],
    );
  }
}

class EmberScreen extends StatefulWidget {
  const EmberScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  State<EmberScreen> createState() => _EmberScreenState();
}

class _EmberScreenState extends State<EmberScreen> {
  bool _breathing = false;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'A gentle boundary',
          title: 'Take a little pause.',
          subtitle:
              'This is a calm preview of a temporary safety pause. It is not a punishment screen.',
        ),
        Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: TVOYColors.wine,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: TVOYColors.sand.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeInOut,
                width: _breathing ? 116 : 86,
                height: _breathing ? 116 : 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TVOYColors.ember,
                  boxShadow: [
                    BoxShadow(
                      color: TVOYColors.sand.withValues(
                        alpha: _breathing ? 0.38 : 0.18,
                      ),
                      blurRadius: _breathing ? 38 : 20,
                      spreadRadius: _breathing ? 6 : 0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: TVOYColors.sand,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Breathe in, softly.',
                style: TextStyle(fontFamily: 'serif', fontSize: 22),
              ),
              const SizedBox(height: 8),
              const Text('A sample timer · no account action is taking place.'),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => setState(() => _breathing = !_breathing),
                child: Text(_breathing ? 'Breathe out' : 'Begin breathing'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton(
          onPressed: () => widget.onNavigate(TVOYScreen.home),
          child: const Text('Return when you are ready'),
        ),
      ],
    );
  }
}

class MeScreen extends StatelessWidget {
  const MeScreen({required this.handle, required this.onNavigate, super.key});

  final String handle;
  final ScreenNavigation onNavigate;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Your quiet corner',
          title: 'A name, chosen by you.',
          subtitle: 'No streak to protect. Return when it feels right.',
        ),
        GlassCard(
          child: Row(
            children: [
              const TVOYLogoMark(concept: LogoConcept.nightSeal, size: 58),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your handle',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(handle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 3),
                    Text(
                      'Sample profile · no account is connected',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ActionTile(
          icon: Icons.tune_rounded,
          title: 'Settings',
          subtitle: 'Privacy, matching, and account controls.',
          onTap: () => onNavigate(TVOYScreen.settings),
        ),
        ActionTile(
          icon: Icons.people_outline_rounded,
          title: 'Who can write to you?',
          subtitle: 'Choose age and gender preferences.',
          onTap: () => onNavigate(TVOYScreen.preferences),
        ),
      ],
    );
  }
}

void _showSettingsInfo(
  BuildContext context, {
  required String title,
  required String message,
}) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Your space, your pace',
          title: 'Settings.',
          subtitle: 'Preview controls only; nothing is saved or connected.',
        ),
        const SectionLabel('Comfort'),
        const _PreviewSetting(
          icon: Icons.notifications_none_rounded,
          title: 'Firefly arrival chime',
          subtitle: 'No audio plays in this preview.',
          value: false,
        ),
        const _PreviewSetting(
          icon: Icons.mark_email_unread_outlined,
          title: 'New-letter alerts',
          subtitle: 'Notifications are not connected.',
          value: false,
        ),
        const _PreviewSetting(
          icon: Icons.vibration,
          title: 'Haptics',
          subtitle: 'Gentle touch feedback.',
          value: false,
        ),
        const _PreviewSetting(
          icon: Icons.motion_photos_off_outlined,
          title: 'Reduce motion',
          subtitle: 'Replace movement with calm fades.',
          value: false,
        ),
        const SizedBox(height: 16),
        const SectionLabel('Who can reach me'),
        const _PreviewSetting(
          icon: Icons.pause_circle_outline,
          title: 'Pause incoming letters',
          subtitle: 'Take a break from new arrivals.',
          value: false,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.people_outline, color: TVOYColors.gold),
          title: const Text('Who can reach me'),
          subtitle: const Text('Age group and gender preferences.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onNavigate(TVOYScreen.preferences),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Account and help'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.workspace_premium_outlined,
            color: TVOYColors.gold,
          ),
          title: const Text('TVOY Plus'),
          subtitle: const Text(
            'Unlimited sends preview · no live purchase or price',
          ),
          onTap: () => onNavigate(TVOYScreen.plus),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.switch_account_outlined,
            color: TVOYColors.gold,
          ),
          title: const Text('Switch Google account'),
          subtitle: const Text('Google sign-in is not connected.'),
          onTap: () => _showSettingsInfo(
            context,
            title: 'Account switching preview',
            message:
                'Google sign-in is not connected, so no account can be switched here.',
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.shield_outlined, color: TVOYColors.gold),
          title: const Text('Safety and help'),
          subtitle: const Text('Feedback, block list, and support.'),
          onTap: () => onNavigate(TVOYScreen.report),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.policy_outlined, color: TVOYColors.gold),
          title: const Text('Terms, privacy, and safety'),
          subtitle: const Text('Read the preview and launch requirements.'),
          onTap: () => onNavigate(TVOYScreen.policies),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.screenshot_monitor, color: TVOYColors.gold),
          title: const Text('Screenshot protection'),
          subtitle: const Text('Cannot be guaranteed on every device.'),
          onTap: () => _showSettingsInfo(
            context,
            title: 'A note about screenshots',
            message:
                'This preview does not block screenshots. Android can protect many app windows; iOS can detect some capture, but neither offers a universal guarantee.',
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.delete_outline, color: TVOYColors.ember),
          title: const Text('Delete account'),
          subtitle: const Text('No account exists in this preview.'),
          onTap: () => _showSettingsInfo(
            context,
            title: 'Account deletion preview',
            message:
                'No account or personal data is stored here, so nothing can be deleted. A release needs an in-app deletion flow and a public web deletion request.',
          ),
        ),
      ],
    );
  }
}

class PoliciesScreen extends StatelessWidget {
  const PoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Clear words, before anything else',
          title: 'Terms and privacy.',
          subtitle: 'This is a product preview, not a legal policy.',
        ),
        const SectionLabel('Community'),
        const Text(
          'TVOY is planned for adults 18+. Treat people with care. Do not share contact details, solicit money, harass, threaten, or send sexual content without consent. People should be able to report and block others in the app.',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Privacy in this preview'),
        const Text(
          'This prototype has no sign-in, server, analytics, advertising SDK, or billing. Sample letters are fictional and labeled. Do not enter personal information.',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Before launch'),
        const Text(
          'TVOY still needs published Terms and a privacy policy, accurate store Data Safety disclosures, adult age assurance, server-side moderation and report/block handling, and both in-app and web account deletion.',
        ),
        const SizedBox(height: 18),
        const SectionLabel('Choices and limits'),
        const Text(
          'Any rewarded video must be opt-in. Subscription price, renewal period, cancellation, and restore details must be clear before purchase. Screenshot blocking cannot be promised on every device.',
        ),
        const SizedBox(height: 18),
        const GlassCard(
          child: Text(
            'No hidden bots. Any automated practice conversation must be clearly labeled. No unrestricted adult mode is included in this Play Store prototype.',
          ),
        ),
      ],
    );
  }
}

class PlusScreen extends StatelessWidget {
  const PlusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Optional, never urgent',
          title: 'More room to write.',
          subtitle:
              'A subscription concept only. There is no price, purchase, or renewal in this preview.',
        ),
        const SectionLabel('The free experience'),
        const Text(
          'Five letters each day. Read and receive freely, with conversation outside the sending limit. After the daily limit, an optional rewarded video could add one more letter.',
        ),
        const SizedBox(height: 22),
        const SectionLabel('TVOY Plus · planned'),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Unlimited letter sends',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 10),
              Text('No ads. Safety checks still apply.'),
              SizedBox(height: 10),
              Text(
                'Price, billing period, renewal, cancellation, and restore options must be shown before a real purchase.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const FilledButton(
          onPressed: null,
          child: Text('Purchases are not connected'),
        ),
      ],
    );
  }
}

class _PreviewSetting extends StatefulWidget {
  const _PreviewSetting({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;

  @override
  State<_PreviewSetting> createState() => _PreviewSettingState();
}

class _PreviewSettingState extends State<_PreviewSetting> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(widget.icon, color: TVOYColors.gold),
      title: Text(widget.title),
      subtitle: Text(widget.subtitle),
      value: _value,
      onChanged: (value) => setState(() => _value = value),
    );
  }
}

class StyleGuideScreen extends StatefulWidget {
  const StyleGuideScreen({super.key});

  @override
  State<StyleGuideScreen> createState() => _StyleGuideScreenState();
}

class _StyleGuideScreenState extends State<StyleGuideScreen> {
  LogoConcept _selected = LogoConcept.firefly;

  @override
  Widget build(BuildContext context) {
    const concepts = [
      (
        LogoConcept.firefly,
        'Firefly',
        'A luminous insect mark, kept quiet and unmascot-like.',
      ),
      (
        LogoConcept.nightSeal,
        'Night Seal',
        'A keepsake seal with the firefly at its center.',
      ),
      (
        LogoConcept.orbitingFirefly,
        'Orbiting Firefly',
        'A small light traveling through a spare night-sky orbit.',
      ),
    ];

    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'One mark, three compositions',
          title: 'A light in motion.',
          subtitle:
              'A firefly, drawn without a face or mascot styling, anchors TVOY’s visual language.',
        ),
        ...concepts.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selected = item.$1),
              borderRadius: BorderRadius.circular(22),
              child: GlassCard(
                borderColor: _selected == item.$1 ? TVOYColors.gold : null,
                child: Column(
                  children: [
                    TVOYLogoMark(concept: item.$1, size: 96),
                    const SizedBox(height: 12),
                    TVOYWordmark(concept: item.$1, markSize: 32, fontSize: 21),
                    const SizedBox(height: 12),
                    Text(
                      item.$2,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 5),
                    Text(item.$3, textAlign: TextAlign.center),
                    const SizedBox(height: 9),
                    if (_selected == item.$1)
                      const Text(
                        'SELECTED FOR PREVIEW',
                        style: TextStyle(
                          color: TVOYColors.gold,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const GlassCard(
          child: Text(
            'App icon direction · a single luminous firefly against a deep forest night.',
          ),
        ),
      ],
    );
  }
}

class _ChoiceWrap extends StatelessWidget {
  const _ChoiceWrap({
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final List<String> choices;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: choices
          .map(
            (choice) => ChoiceChip(
              label: Text(choice),
              selected: selected == choice,
              onSelected: (_) => onSelected(choice),
              selectedColor: TVOYColors.gold.withValues(alpha: 0.18),
              labelStyle: TextStyle(
                color: selected == choice ? TVOYColors.gold : TVOYColors.mist,
              ),
              side: BorderSide(
                color: selected == choice
                    ? TVOYColors.gold.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.15),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? TVOYColors.gold.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? TVOYColors.gold
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: selected ? TVOYColors.gold : TVOYColors.mist),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? TVOYColors.gold : TVOYColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
