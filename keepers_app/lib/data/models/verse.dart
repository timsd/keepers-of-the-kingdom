class Verse {
  const Verse({
    required this.id,
    required this.reference,
    required this.book,
    required this.chapter,
    required this.verseNumber,
    required this.text,
    required this.theme,
    required this.reflection,
  });

  final String id;
  final String reference;
  final String book;
  final int chapter;
  final int verseNumber;
  final String text;
  final String theme;
  final String reflection;

  List<String> get words =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
}
