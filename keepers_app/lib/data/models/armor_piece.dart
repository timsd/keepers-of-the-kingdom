enum ArmorPieceId {
  belt,
  breastplate,
  shoes,
  shield,
  helmet,
  sword,
}

class ArmorPiece {
  const ArmorPiece({
    required this.id,
    required this.name,
    required this.shortName,
    required this.reference,
    required this.summary,
    required this.gameIds,
  });

  final ArmorPieceId id;
  final String name;
  final String shortName;
  final String reference;
  final String summary;
  final List<String> gameIds;
}

const List<ArmorPiece> kArmorPieces = [
  ArmorPiece(
    id: ArmorPieceId.belt,
    name: 'Belt of Truth',
    shortName: 'Truth',
    reference: 'Eph 6:14',
    summary: 'Holds everything together in God\'s word.',
    gameIds: ['truth_test', 'watchword', 'gatehouse_crossword'],
  ),
  ArmorPiece(
    id: ArmorPieceId.breastplate,
    name: 'Breastplate of Righteousness',
    shortName: 'Righteousness',
    reference: 'Eph 6:14',
    summary: 'Guards the heart in Christ\'s grace.',
    gameIds: ['kingdom_links', 'hidden_treasure'],
  ),
  ArmorPiece(
    id: ArmorPieceId.shoes,
    name: 'Shoes of the Gospel of Peace',
    shortName: 'Peace',
    reference: 'Eph 6:15',
    summary: 'Steady footing to stand and walk in peace.',
    gameIds: ['exodus_run', 'ark_keeper'],
  ),
  ArmorPiece(
    id: ArmorPieceId.shield,
    name: 'Shield of Faith',
    shortName: 'Faith',
    reference: 'Eph 6:16',
    summary: 'Extinguishes every flaming arrow of doubt.',
    gameIds: ['giant_slayer', 'truth_striker'],
  ),
  ArmorPiece(
    id: ArmorPieceId.helmet,
    name: 'Helmet of Salvation',
    shortName: 'Salvation',
    reference: 'Eph 6:17',
    summary: 'Protects the mind with the hope of salvation.',
    gameIds: ['keyring', 'cornerstone'],
  ),
  ArmorPiece(
    id: ArmorPieceId.sword,
    name: 'Sword of the Spirit',
    shortName: 'Spirit',
    reference: 'Eph 6:17',
    summary: 'The living word of God.',
    gameIds: ['rebuild_the_wall', 'sowers_field'],
  ),
];
