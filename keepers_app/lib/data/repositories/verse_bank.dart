import 'dart:math' as math;
import '../models/verse.dart';

class VerseBank {
  const VerseBank._();

  static const List<Verse> all = [
    Verse(
      id: 'eph_6_11',
      reference: 'Ephesians 6:11',
      book: 'Ephesians',
      chapter: 6,
      verseNumber: 11,
      text:
          'Put on the full armor of God, so that you can take your stand against the devil schemes.',
      theme: 'Armor',
      reflection: 'God supplies every piece of armor you need to stand firm today.',
    ),
    Verse(
      id: 'eph_2_8',
      reference: 'Ephesians 2:8',
      book: 'Ephesians',
      chapter: 2,
      verseNumber: 8,
      text:
          'For it is by grace you have been saved, through faith, and this is not from yourselves, it is the gift of God.',
      theme: 'Grace',
      reflection: 'Salvation and worth are gifts of grace, never earned by points.',
    ),
    Verse(
      id: 'gen_1_27',
      reference: 'Genesis 1:27',
      book: 'Genesis',
      chapter: 1,
      verseNumber: 27,
      text: 'So God created mankind in his own image, in the image of God he created them.',
      theme: 'Identity',
      reflection: 'You carry the Creator image and dignity wherever you go.',
    ),
    Verse(
      id: 'isa_43_1',
      reference: 'Isaiah 43:1',
      book: 'Isaiah',
      chapter: 43,
      verseNumber: 1,
      text: 'Do not fear, for I have redeemed you; I have summoned you by name; you are mine.',
      theme: 'Identity',
      reflection: 'The King knows your name and calls you His own.',
    ),
    Verse(
      id: 'ps_119_105',
      reference: 'Psalm 119:105',
      book: 'Psalms',
      chapter: 119,
      verseNumber: 105,
      text: 'Your word is a lamp for my feet, a light on my path.',
      theme: 'Truth',
      reflection: 'Scripture lights the very next step when the road feels dark.',
    ),
    Verse(
      id: 'josh_1_9',
      reference: 'Joshua 1:9',
      book: 'Joshua',
      chapter: 1,
      verseNumber: 9,
      text:
          'Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go.',
      theme: 'Courage',
      reflection: 'Courage grows from knowing who walks beside you.',
    ),
    Verse(
      id: 'prov_3_5',
      reference: 'Proverbs 3:5',
      book: 'Proverbs',
      chapter: 3,
      verseNumber: 5,
      text: 'Trust in the Lord with all your heart and lean not on your own understanding.',
      theme: 'Faith',
      reflection: 'Trusting God steadies your footing when answers are unclear.',
    ),
    Verse(
      id: 'phil_4_13',
      reference: 'Philippians 4:13',
      book: 'Philippians',
      chapter: 4,
      verseNumber: 13,
      text: 'I can do all this through him who gives me strength.',
      theme: 'Strength',
      reflection: 'True strength flows from Christ, not from our own effort.',
    ),
    Verse(
      id: '2tim_1_7',
      reference: '2 Timothy 1:7',
      book: '2 Timothy',
      chapter: 1,
      verseNumber: 7,
      text:
          'For the Spirit God gave us does not make us timid, but gives us power, love and self-discipline.',
      theme: 'Courage',
      reflection: 'Fear is answered by God Spirit of power, love, and peace.',
    ),
    Verse(
      id: 'john_1_5',
      reference: 'John 1:5',
      book: 'John',
      chapter: 1,
      verseNumber: 5,
      text: 'The light shines in the darkness, and the darkness has not overcome it.',
      theme: 'Light',
      reflection: 'Light always outshines shadow.',
    ),
    Verse(
      id: 'matt_28_20',
      reference: 'Matthew 28:20',
      book: 'Matthew',
      chapter: 28,
      verseNumber: 20,
      text: 'And surely I am with you always, to the very end of the age.',
      theme: 'Peace',
      reflection: 'You never walk a single trial alone.',
    ),
    Verse(
      id: 'rom_8_31',
      reference: 'Romans 8:31',
      book: 'Romans',
      chapter: 8,
      verseNumber: 31,
      text: 'If God is for us, who can be against us?',
      theme: 'Victory',
      reflection: 'We stand from a victory already won in Christ.',
    ),
    Verse(
      id: 'eph_6_14',
      reference: 'Ephesians 6:14',
      book: 'Ephesians',
      chapter: 6,
      verseNumber: 14,
      text:
          'Stand firm then, with the belt of truth buckled around your waist, with the breastplate of righteousness in place.',
      theme: 'Armor',
      reflection: 'Truth holds your whole stance together while Christ guards your heart.',
    ),
    Verse(
      id: 'eph_6_16',
      reference: 'Ephesians 6:16',
      book: 'Ephesians',
      chapter: 6,
      verseNumber: 16,
      text:
          'In addition to all this, take up the shield of faith, with which you can extinguish all the flaming arrows of the evil one.',
      theme: 'Faith',
      reflection: 'Faith quenches every fiery lie aimed at your mind.',
    ),
    Verse(
      id: 'eph_6_17',
      reference: 'Ephesians 6:17',
      book: 'Ephesians',
      chapter: 6,
      verseNumber: 17,
      text:
          'Take the helmet of salvation and the sword of the Spirit, which is the word of God.',
      theme: 'Armor',
      reflection: 'Salvation protects your thoughts and Scripture answers every lie.',
    ),
    Verse(
      id: 'john_8_32',
      reference: 'John 8:32',
      book: 'John',
      chapter: 8,
      verseNumber: 32,
      text: 'Then you will know the truth, and the truth will set you free.',
      theme: 'Truth',
      reflection: 'Knowing God truth breaks the grip of confusion and fear.',
    ),
    Verse(
      id: 'john_14_6',
      reference: 'John 14:6',
      book: 'John',
      chapter: 14,
      verseNumber: 6,
      text:
          'Jesus answered, I am the way and the truth and the life. No one comes to the Father except through me.',
      theme: 'Salvation',
      reflection: 'Salvation is found in Jesus alone, the Living Truth.',
    ),
    Verse(
      id: 'acts_4_12',
      reference: 'Acts 4:12',
      book: 'Acts',
      chapter: 4,
      verseNumber: 12,
      text:
          'Salvation is found in no one else, for there is no other name under heaven given to mankind by which we must be saved.',
      theme: 'Salvation',
      reflection: 'Christ is our only sure refuge and King.',
    ),
    Verse(
      id: 'john_1_16',
      reference: 'John 1:16',
      book: 'John',
      chapter: 1,
      verseNumber: 16,
      text: 'Out of his fullness we have all received grace in place of grace already given.',
      theme: 'Grace',
      reflection: 'God pours out grace upon grace for every battle.',
    ),
    Verse(
      id: 'ps_139_14',
      reference: 'Psalm 139:14',
      book: 'Psalms',
      chapter: 139,
      verseNumber: 14,
      text: 'I praise you because I am fearfully and wonderfully made; your works are wonderful, I know that full well.',
      theme: 'Identity',
      reflection: 'You are crafted with purpose by the Creator of heaven and earth.',
    ),
    Verse(
      id: 'ps_119_11',
      reference: 'Psalm 119:11',
      book: 'Psalms',
      chapter: 119,
      verseNumber: 11,
      text: 'I have hidden your word in my heart that I might not sin against you.',
      theme: 'Truth',
      reflection: 'Hiding Scripture in your heart equips you before the battle begins.',
    ),
    Verse(
      id: 'phil_4_7',
      reference: 'Philippians 4:7',
      book: 'Philippians',
      chapter: 4,
      verseNumber: 7,
      text:
          'And the peace of God, which transcends all understanding, will guard your hearts and your minds in Christ Jesus.',
      theme: 'Peace',
      reflection: 'God peace stands sentry over your heart and thoughts.',
    ),
    Verse(
      id: 'isa_41_10',
      reference: 'Isaiah 41:10',
      book: 'Isaiah',
      chapter: 41,
      verseNumber: 10,
      text: 'So do not fear, for I am with you; do not be dismayed, for I am your God.',
      theme: 'Courage',
      reflection: 'You stand strong because the Lord upholds you.',
    ),
    Verse(
      id: '1cor_16_13',
      reference: '1 Corinthians 16:13',
      book: '1 Corinthians',
      chapter: 16,
      verseNumber: 13,
      text: 'Be on your guard; stand firm in the faith; be courageous; be strong.',
      theme: 'Strength',
      reflection: 'Keepers stay watchful, anchored in faith, and courageous.',
    ),
  ];

  static Verse dailyVerse([DateTime? now]) {
    final d = now ?? DateTime.now();
    final seed = d.year * 10000 + d.month * 100 + d.day;
    return all[seed % all.length];
  }

  static Verse randomVerse([math.Random? rng]) {
    final r = rng ?? math.Random();
    return all[r.nextInt(all.length)];
  }
}
