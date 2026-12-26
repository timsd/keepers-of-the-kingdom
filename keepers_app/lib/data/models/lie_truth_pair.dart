class LieTruthPair {
  const LieTruthPair({
    required this.lie,
    required this.truth,
    required this.reference,
  });

  factory LieTruthPair.fromJson(Map<String, dynamic> json) => LieTruthPair(
        lie: json['lie'] as String,
        truth: json['truth'] as String,
        reference: json['reference'] as String,
      );

  final String lie;
  final String truth;
  final String reference;
}

const List<LieTruthPair> kDefaultLieTruthTrio = [
  LieTruthPair(
    lie: 'You are not enough.',
    truth: 'Made in God\'s image.',
    reference: 'Gen 1:27',
  ),
  LieTruthPair(
    lie: 'Nobody made you.',
    truth: 'I have called you by name.',
    reference: 'Isa 43:1',
  ),
  LieTruthPair(
    lie: 'Earn your way.',
    truth: 'Saved by grace through faith.',
    reference: 'Eph 2:8',
  ),
];
