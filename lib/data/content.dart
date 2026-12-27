import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/badges.dart';
import '../domain/celebration_plan.dart';

/// Situations in which the mascot has something to say. The names double as
/// keys in `assets/content/bubbles.json`.
enum BubbleMood { welcome, reached, out, hurry, unreachable, night, evening }

typedef Joke = ({String setup, String punchline});
typedef RankText = ({String name, String outfit, String line});
typedef BadgeText = ({String title, String earned, String hint});
typedef PartyText = ({List<String> titles, List<String> lines});

/// The jokes and other playful texts from `assets/content`. Texts of the
/// interface itself live in `lib/l10n/app_nl.arb`.
class Content {
  const Content._({
    required this.jokes,
    required this.launchLines,
    required this.ranks,
    required this._bubbles,
    required this._verdicts,
    required this._badges,
    required this._parties,
  });

  static Future<Content> load(AssetBundle bundle) async {
    Future<Object?> read(String name) async =>
        jsonDecode(await bundle.loadString('assets/content/$name.json'));

    final [
      jokes,
      launch,
      ranks,
      bubbles,
      verdicts,
      badges,
      parties,
    ] = await Future.wait([
      read('jokes'),
      read('launch'),
      read('ranks'),
      read('bubbles'),
      read('verdicts'),
      read('badges'),
      read('celebrations'),
    ]);

    return Content._(
      jokes: [
        for (final joke in _maps(jokes))
          (setup: _text(joke, 'setup'), punchline: _text(joke, 'punchline')),
      ],
      launchLines: _texts(launch),
      ranks: [
        for (final rank in _maps(ranks))
          (
            name: _text(rank, 'name'),
            outfit: _text(rank, 'outfit'),
            line: _text(rank, 'line'),
          ),
      ],
      bubbles: {
        for (final mood in BubbleMood.values)
          mood: _texts(_map(bubbles)[mood.name]),
      },
      verdicts: {
        for (final MapEntry(:key, :value) in _map(verdicts).entries)
          key: _texts(value),
      },
      badges: {
        for (final badge in Badge.values)
          badge: _badge(_map(_map(badges)[badge.name])),
      },
      parties: {
        for (final party in Party.values)
          party: _party(_map(_map(parties)[party.name])),
      },
    );
  }

  final List<Joke> jokes;
  final List<String> launchLines;
  final List<RankText> ranks;
  final Map<BubbleMood, List<String>> _bubbles;
  final Map<String, List<String>> _verdicts;
  final Map<Badge, BadgeText> _badges;
  final Map<Party, PartyText> _parties;

  List<String> bubbles(BubbleMood mood) => _bubbles[mood]!;
  BadgeText badge(Badge badge) => _badges[badge]!;
  PartyText party(Party party) => _parties[party]!;

  List<String> verdicts(int score) =>
      _verdicts[switch (score) {
        >= 95 => 'top',
        >= 80 => 'good',
        >= 60 => 'okay',
        _ => 'low',
      }]!;

  static Map<String, Object?> _map(Object? json) =>
      (json! as Map<String, Object?>);

  static Iterable<Map<String, Object?>> _maps(Object? json) =>
      (json! as List<Object?>).map(_map);

  static List<String> _texts(Object? json) =>
      (json! as List<Object?>).cast<String>();

  static String _text(Map<String, Object?> json, String key) =>
      json[key]! as String;

  static BadgeText _badge(Map<String, Object?> json) => (
    title: _text(json, 'title'),
    earned: _text(json, 'earned'),
    hint: _text(json, 'hint'),
  );

  static PartyText _party(Map<String, Object?> json) =>
      (titles: _texts(json['titles']), lines: _texts(json['lines']));
}
