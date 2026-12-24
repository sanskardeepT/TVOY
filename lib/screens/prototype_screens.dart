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
    sender: 'DuskReader',
    preview: 'Do you ever feel more hopeful after a late walk?',
  ),
  (sender: 'River', preview: 'The rain made the whole city feel softer.'),
];

class PrototypeScreen extends StatelessWidget {
  const PrototypeScreen({
    required this.screen,
    required this.onNavigate,
    super.key,
  });

  final TVOYScreen screen;
  final ScreenNavigation onNavigate;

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
      ),
      TVOYScreen.profileSetup => ProfileSetupScreen(
        onContinue: () => onNavigate(TVOYScreen.practice),
      ),
      TVOYScreen.practice => PracticeScreen(
        onContinue: () => onNavigate(TVOYScreen.home),
      ),
      TVOYScreen.home => HomeScreen(onNavigate: onNavigate),
      TVOYScreen.write => WriteScreen(
        onSend: () => onNavigate(TVOYScreen.sending),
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
      TVOYScreen.me => MeScreen(onNavigate: onNavigate),
      TVOYScreen.settings => SettingsScreen(onNavigate: onNavigate),
      TVOYScreen.styleGuide => StyleGuideScreen(),
    };
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      padding: const EdgeInsets.fromLTRB(24, 44, 24, 32),
      children: [
        const SizedBox(height: 42),
        const Center(
          child: TVOYLogoMark(
            concept: LogoConcept.firefly,
            size: 138,
            animated: true,
          ),
        ),
        const SizedBox(height: 20),
        const Center(child: TVOYWordmark(markSize: 1, fontSize: 33)),
        const SizedBox(height: 12),
        Text(
          'Yours, from somewhere in the night.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 48),
        const PreviewNotice(),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.nightlight_round),
          label: const Text('Step into the night'),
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
          title: 'Somewhere, someone may write back.',
          subtitle:
              'Send a thought into the night. If they answer, a private conversation can begin.',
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
                    'Controls, block, and report are part of the experience.',
              ),
              SizedBox(height: 20),
              IconCaption(
                icon: Icons.favorite_border_rounded,
                title: 'Friends or something more',
                subtitle: 'Choose the kind of connection you want to meet.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.account_circle_outlined),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 12),
        Text(
          'One sign-in. No public profile. Adults 18+.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class AgeAndTermsScreen extends StatefulWidget {
  const AgeAndTermsScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  State<AgeAndTermsScreen> createState() => _AgeAndTermsScreenState();
}

class _AgeAndTermsScreenState extends State<AgeAndTermsScreen> {
  DateTime? _birthDate;
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final birthDateLabel = _birthDate == null
        ? 'Choose your date of birth'
        : '${_birthDate!.day.toString().padLeft(2, '0')} / ${_birthDate!.month.toString().padLeft(2, '0')} / ${_birthDate!.year}';

    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Before the first letter',
          title: 'A space for adults.',
          subtitle:
              'We check your date of birth for eligibility, then keep only an adult flag and broad age band.',
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final selected = await showDatePicker(
              context: context,
              initialDate: DateTime(2000),
              firstDate: DateTime(1920),
              lastDate: DateTime.now(),
              helpText: 'Select your date of birth',
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: TVOYColors.gold,
                    onPrimary: TVOYColors.night,
                  ),
                ),
                child: child!,
              ),
            );
            if (selected != null) setState(() => _birthDate = selected);
          },
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(birthDateLabel),
        ),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: CheckboxListTile(
            value: _accepted,
            onChanged: (value) => setState(() => _accepted = value ?? false),
            activeColor: TVOYColors.gold,
            checkColor: TVOYColors.night,
            contentPadding: EdgeInsets.zero,
            title: const Text('I am 18 or older'),
            subtitle: const Text('I agree to the Terms and Privacy Policy.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ),
        const SizedBox(height: 12),
        const GlassCard(
          child: Text(
            'Be kind. Do not share contact details or ask for money. You can block or report someone at any time.',
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: _accepted ? widget.onContinue : null,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String _gender = 'Prefer not to say';
  String _targetAge = 'Any age';
  String _targetGender = 'Any gender';
  String _mode = 'Friends';
  int _nickname = 0;

  static const _nicknames = ['QuietComet', 'DuskReader', 'SilverGlow'];

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'A few gentle choices',
          title: 'Make this yours.',
          subtitle:
              'These controls shape who can find you. You can change them later.',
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
          choices: const ['Similar age', 'Any age'],
          selected: _targetAge,
          onSelected: (value) => setState(() => _targetAge = value),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Gender'),
        _ChoiceWrap(
          choices: const ['Similar gender', 'Different gender', 'Any gender'],
          selected: _targetGender,
          onSelected: (value) => setState(() => _targetGender = value),
        ),
        const SizedBox(height: 8),
        Text(
          'Your verified adult age band and these preferences guide incoming matches.',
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
                tooltip: 'Choose another nickname',
                onPressed: () => setState(() => _nickname++),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: widget.onContinue,
          child: const Text('Continue'),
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
        const SizedBox(height: 22),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onNavigate(TVOYScreen.ember),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: TVOYColors.paper.withValues(alpha: 0.12),
                  ),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.air_rounded, color: TVOYColors.gold, size: 20),
                  SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Need a moment?',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 14),
                ],
              ),
            ),
          ),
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
  const WriteScreen({required this.onSend, super.key});

  final VoidCallback onSend;

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  final _controller = TextEditingController();
  String _mood = 'Warm';
  String _ageRange = 'Any age';
  String _genderRange = 'Any gender';
  bool _broadenIfNoMatch = true;
  bool _easyRead = false;
  bool _showPrompt = true;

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
          title: 'What is on your mind?',
          subtitle:
              'A small honest thought is enough. Your letter can be up to 500 characters.',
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
                  fontFamily: _easyRead ? null : 'serif',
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
          choices: const ['Similar age', 'Any age'],
          selected: _ageRange,
          onSelected: (value) => setState(() => _ageRange = value),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Gender'),
        _ChoiceWrap(
          choices: const ['Similar gender', 'Different gender', 'Any gender'],
          selected: _genderRange,
          onSelected: (value) => setState(() => _genderRange = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _broadenIfNoMatch,
          onChanged: (value) => setState(() => _broadenIfNoMatch = value),
          title: const Text('Widen the pool if no one fits'),
          subtitle: const Text(
            'If no preferred recipient is available, try a wider pool. Their own inbox preferences still apply.',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _easyRead,
          onChanged: (value) => setState(() => _easyRead = value),
          title: const Text('Easy-read letter text'),
          subtitle: const Text('Use the clear UI typeface on paper.'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _controller.text.trim().isEmpty ? null : widget.onSend,
          icon: const Icon(Icons.local_activity_outlined),
          label: const Text('Send firefly'),
        ),
        const SizedBox(height: 10),
        Text(
          'Your words are checked for safety before delivery.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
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
          icon: const Icon(Icons.mark_email_read_outlined),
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
        for (final letter in _sampleIncomingLetters)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.mark_email_unread_outlined,
                        color: TVOYColors.gold,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          letter.sender,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        'UNOPENED',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: TVOYColors.gold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sample sender · not a real person',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 13),
                  Text(letter.preview),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => onNavigate(TVOYScreen.chat),
                    child: const Text('Open preview'),
                  ),
                ],
              ),
            ),
          ),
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
  bool _seen = true;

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
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  _seen ? 'Seen glow · preview' : 'Seen receipts hidden',
                  style: const TextStyle(fontSize: 11, color: TVOYColors.muted),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _seen,
                onChanged: (value) => setState(() => _seen = value),
                title: const Text(
                  'Show seen receipts',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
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
                  onPressed: () {
                    _controller.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Preview only — messages are not sent.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_upward_rounded),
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
          subtitle: 'Reports are private. Blocking stops future contact.',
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
          subtitle: const Text('They will not be matched with you again.'),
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
  const MeScreen({required this.onNavigate, super.key});

  final ScreenNavigation onNavigate;

  @override
  Widget build(BuildContext context) {
    return ScreenColumn(
      children: [
        const PreviewNotice(),
        const PageHeading(
          eyebrow: 'Just for you',
          title: 'Your night.',
          subtitle: 'A private place to make TVOY feel comfortable.',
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
                      'Your nickname',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'A name you choose',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Preview profile · not a real account',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit profile preview',
                onPressed: () => onNavigate(TVOYScreen.profileSetup),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Firefly streak · design preview'),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A gentle habit, never a debt.',
                style: TextStyle(fontFamily: 'serif', fontSize: 19),
              ),
              SizedBox(height: 15),
              _StreakThreshold(
                days: '3 nights',
                medal: 'Bronze',
                color: Color(0xFFCD8F63),
              ),
              _StreakThreshold(
                days: '7 nights',
                medal: 'Silver',
                color: Color(0xFFC8CCD7),
              ),
              _StreakThreshold(
                days: '30 nights',
                medal: 'Gold',
                color: TVOYColors.gold,
              ),
              SizedBox(height: 6),
              Text(
                'Missing a night never takes anything away.',
                style: TextStyle(color: TVOYColors.mist, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ActionTile(
          icon: Icons.tune_rounded,
          title: 'Settings',
          subtitle: 'Sound, comfort, privacy, and account controls.',
          onTap: () => onNavigate(TVOYScreen.settings),
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.palette_outlined,
          title: 'Visual identity',
          subtitle: 'Compare the three logo directions.',
          onTap: () => onNavigate(TVOYScreen.styleGuide),
        ),
      ],
    );
  }
}

class _StreakThreshold extends StatelessWidget {
  const _StreakThreshold({
    required this.days,
    required this.medal,
    required this.color,
  });

  final String days;
  final String medal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.local_fire_department_outlined, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(medal)),
          Text(days, style: const TextStyle(color: TVOYColors.mist)),
        ],
      ),
    );
  }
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
          subtitle: 'These controls are visual previews and are not saved yet.',
        ),
        const SectionLabel('Comfort'),
        const _PreviewSetting(
          icon: Icons.music_note_outlined,
          title: 'Night sounds',
          subtitle: 'Soft original audio, when enabled.',
          value: true,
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
        const _PreviewSetting(
          icon: Icons.done_all_outlined,
          title: 'Seen receipts',
          subtitle: 'Choose whether to show a seen glow.',
          value: true,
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
          subtitle: const Text('Gender and new-account preferences.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onNavigate(TVOYScreen.profileSetup),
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
            'Quietly remove ads · price not set in this preview',
          ),
          onTap: () {},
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
          leading: const Icon(Icons.delete_outline, color: TVOYColors.sand),
          title: const Text('Delete account'),
          subtitle: const Text(
            'A real deletion flow will be available in the app and on the web.',
          ),
          onTap: () {},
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
