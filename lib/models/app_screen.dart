enum TVOYScreen {
  splash,
  welcome,
  ageAndTerms,
  profileSetup,
  practice,
  home,
  write,
  sending,
  arrival,
  letters,
  chat,
  report,
  ember,
  me,
  settings,
  styleGuide,
}

extension TVOYScreenInfo on TVOYScreen {
  String get title => switch (this) {
    TVOYScreen.splash => 'A little night magic',
    TVOYScreen.welcome => 'Welcome to TVOY',
    TVOYScreen.ageAndTerms => 'A space for adults',
    TVOYScreen.profileSetup => 'Make this yours',
    TVOYScreen.practice => 'A note from a firefly',
    TVOYScreen.home => 'Home',
    TVOYScreen.write => 'Write a letter',
    TVOYScreen.sending => 'Your words are floating',
    TVOYScreen.arrival => 'A firefly arrived',
    TVOYScreen.letters => 'Letters',
    TVOYScreen.chat => 'A quiet conversation',
    TVOYScreen.report => 'Keep the night kind',
    TVOYScreen.ember => 'Take a little pause',
    TVOYScreen.me => 'Your night',
    TVOYScreen.settings => 'Settings',
    TVOYScreen.styleGuide => 'TVOY identity',
  };

  bool get isRoot =>
      this == TVOYScreen.home ||
      this == TVOYScreen.letters ||
      this == TVOYScreen.me;

  int? get navigationIndex => switch (this) {
    TVOYScreen.home => 0,
    TVOYScreen.letters => 1,
    TVOYScreen.me => 2,
    _ => null,
  };
}
