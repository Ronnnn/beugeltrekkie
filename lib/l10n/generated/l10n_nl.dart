// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class L10nNl extends L10n {
  L10nNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'beugeltrekkie';

  @override
  String get mascotName => 'Knars';

  @override
  String get navToday => 'Vandaag';

  @override
  String get navScores => 'Scores';

  @override
  String get navPrizes => 'Prijzen';

  @override
  String get navSettings => 'Instellingen';

  @override
  String durationHm(int hours, String minutes) {
    return '${hours}u ${minutes}m';
  }

  @override
  String durationM(int minutes) {
    return '$minutes min';
  }

  @override
  String durationSpoken(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuten',
      one: '1 minuut',
    );
    return '$hours uur en $_temp0';
  }

  @override
  String get onboardingTitle => 'Welkom aan boord!';

  @override
  String get onboardingBody =>
      'Ik ben Knars, kies van beroep en ruimtereiziger in mijn vrije tijd. Druk op START als je beugel erin gaat en op STOP als hij eruit komt, dan tel ik de uren.';

  @override
  String get onboardingGoalQuestion => 'Hoeveel uur per dag moet je beugel in?';

  @override
  String get onboardingGoalHint =>
      'Weet je het niet zeker? Je orthodontist weet het wel.';

  @override
  String get onboardingNight =>
      'De nacht telt mee voor de volgende dag, hoe laat je ook naar bed gaat, dus je wordt wakker met uren op zak. Druk je na 17:00 op START, dan vraagt Knars of je gaat slapen.';

  @override
  String get onboardingButton => 'Aan de slag';

  @override
  String get homeStart => 'START';

  @override
  String get homeStop => 'STOP';

  @override
  String get homeStartHint => 'beugel in';

  @override
  String get homeStopHint => 'beugel uit';

  @override
  String get homeDayToday => 'Telt voor vandaag';

  @override
  String homeDayTomorrow(String weekday) {
    return 'Telt al voor $weekday';
  }

  @override
  String get homeWorn => 'gedragen';

  @override
  String homeRemaining(String time) {
    return 'Nog $time te gaan';
  }

  @override
  String get homeGoalReached => 'Doel gehaald';

  @override
  String homeExtra(String time) {
    return '$time extra';
  }

  @override
  String homeGoal(String time) {
    return 'Doel: $time';
  }

  @override
  String homeFinishAt(String time) {
    return 'Om $time haal je je doel';
  }

  @override
  String homeFinishTomorrowAt(String time) {
    return 'Morgen om $time haal je je doel';
  }

  @override
  String homeLatestStart(String time) {
    return 'Beugel in vóór $time, dan haal je het';
  }

  @override
  String get homeUnreachable =>
      'Je doel wordt vandaag waarschijnlijk krap. Bijna telt ook. Vannacht telt al voor morgen.';

  @override
  String get homeWarmup =>
      'Oefendag vandaag, lekker inkomen. Vannacht begint je eerste echte beugeldag.';

  @override
  String get homeNightHint =>
      'Blijft je beugel de hele nacht in? Dan telt dit stuk alsnog voor morgen.';

  @override
  String get bedtimeQuestion => 'Ga je al naar bed?';

  @override
  String get bedtimeExplain => 'Dan telt deze nacht helemaal mee voor morgen.';

  @override
  String get bedtimeYes => 'Ja, naar bed';

  @override
  String get bedtimeNo => 'Nee, nog niet';

  @override
  String homeInSince(String time) {
    return 'Beugel in sinds $time';
  }

  @override
  String homeOutSince(String time) {
    return 'Beugel uit sinds $time';
  }

  @override
  String get homeStillIn =>
      'Beugel nog in? Of STOP vergeten? Pas de tijd aan in het logboek bij Scores.';

  @override
  String get homeNeverWorn => 'Beugel in? Druk dan op START.';

  @override
  String get homeJokeHint => 'Tik voor de clou';

  @override
  String get homeReplayParty => 'Feestje opnieuw';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen op rij',
      one: '1 dag op rij',
      zero: 'Nog geen reeks',
    );
    return '$_temp0';
  }

  @override
  String pointsAmount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String homeRingSemantics(int percent) {
    return '$percent procent van je doel gehaald';
  }

  @override
  String get scoresTitle => 'Jouw scores';

  @override
  String get scoresWeek => 'Laatste 7 dagen';

  @override
  String get scoresMonth => 'Laatste 30 dagen';

  @override
  String get scoresNone =>
      'Nog geen score. Na je eerste volle beugeldag staat hij hier.';

  @override
  String get chartWornTitle => 'Uren en punten per dag';

  @override
  String get chartHours => 'Uren';

  @override
  String get chartPoints => 'Punten';

  @override
  String get chartWeek => '7 dagen';

  @override
  String get chartMonth => '30 dagen';

  @override
  String get chartGoalLine => 'doel';

  @override
  String get chartRhythmTitle => 'Wanneer zat je beugel in?';

  @override
  String get chartRhythmHint =>
      'Elke balk is één dag, met de nacht ervoor erbij. Gekleurd betekent: beugel in.';

  @override
  String get chartCalendarTitle => 'Tandenkalender';

  @override
  String get legendReached => 'Gehaald';

  @override
  String get legendNear => 'Bijna';

  @override
  String get legendLow => 'Onder 80%';

  @override
  String get legendNone => 'Geen uren';

  @override
  String get factsTitle => 'Jouw records';

  @override
  String get factLongest => 'Langst achter elkaar';

  @override
  String get factTotal => 'Totaal gedragen';

  @override
  String get factAverage => 'Gemiddeld per dag';

  @override
  String get factStreak => 'Langste reeks';

  @override
  String get historyTitle => 'Logboek';

  @override
  String get historyEmpty =>
      'Dit logboek is leger dan de ruimte. Doe je beugel in en druk op START.';

  @override
  String get historyToday => 'Vandaag';

  @override
  String get historyTomorrow => 'Morgen';

  @override
  String get historyYesterday => 'Gisteren';

  @override
  String get historyMore => 'Meer dagen tonen';

  @override
  String get dayWarmup => 'Oefendag';

  @override
  String dayDetailWorn(String worn, String goal) {
    return '$worn van $goal gedragen';
  }

  @override
  String get dayDetailEmpty => 'Geen beugeltijd op deze dag.';

  @override
  String get dayDetailHint =>
      'Vergeten te drukken? Tik op een tijd om hem aan te passen.';

  @override
  String get sessionNow => 'nu';

  @override
  String get sessionAdd => 'Draagtijd toevoegen';

  @override
  String get sessionEditTitle => 'Draagtijd aanpassen';

  @override
  String get sessionAddTitle => 'Draagtijd toevoegen';

  @override
  String get sessionIn => 'Beugel in om';

  @override
  String get sessionOut => 'Beugel uit om';

  @override
  String get sessionStillIn => 'Zit er nog in';

  @override
  String get sessionNight => 'Hoort bij de nacht';

  @override
  String sessionNightHint(String weekday) {
    return 'Telt dan mee voor $weekday';
  }

  @override
  String get sessionSave => 'Opslaan';

  @override
  String get sessionDelete => 'Verwijderen';

  @override
  String get sessionDeleted => 'Draagtijd verwijderd';

  @override
  String get undo => 'Terugzetten';

  @override
  String get cancel => 'Annuleren';

  @override
  String get close => 'Sluiten';

  @override
  String get errorEndBeforeStart =>
      'Kies een eindtijd die later is dan de begintijd.';

  @override
  String get errorFuture =>
      'Die tijd moet nog komen. Kies een tijd die al voorbij is.';

  @override
  String get errorOverlap =>
      'Deze tijd overlapt een andere draagtijd. Pas de tijden aan.';

  @override
  String get prizesTitle => 'Prijzenkast';

  @override
  String rankLabel(int number) {
    return 'Rang $number';
  }

  @override
  String rankNext(String points, String rank) {
    return 'Nog $points punten tot $rank';
  }

  @override
  String get rankMax => 'Hoogste rang bereikt. Hoger kan alleen per raket.';

  @override
  String get streakTitle => 'Jouw reeks';

  @override
  String get streakNone =>
      'Nog geen reeks. Haal vandaag je doel en dag 1 staat op de teller.';

  @override
  String streakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return 'Beste reeks: $_temp0';
  }

  @override
  String get outfitsTitle => 'Kleedkamer van Knars';

  @override
  String outfitLocked(String rank) {
    return 'Vanaf rang $rank';
  }

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgesCount(int earned, int total) {
    return '$earned van $total verdiend';
  }

  @override
  String get howTitle => 'Zo verdien je punten';

  @override
  String get howReached => 'Doel gehaald';

  @override
  String get howNear => 'Bijna gehaald (80% of meer)';

  @override
  String get howExtra => 'Elk extra half uur (max. 5 keer)';

  @override
  String get howStreak => 'Extra reeksdag (max. 5 keer)';

  @override
  String celebrationPoints(int points) {
    return '+$points punten';
  }

  @override
  String celebrationStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen op rij. Niet te stoppen!',
      one: 'Dag 1 van je reeks. Het begin is er!',
    );
    return '$_temp0';
  }

  @override
  String celebrationNewRank(String rank) {
    return 'Nieuwe rang: $rank';
  }

  @override
  String celebrationNewBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe badges verdiend',
      one: 'Nieuwe badge verdiend',
    );
    return '$_temp0';
  }

  @override
  String get celebrationButton => 'Verder';

  @override
  String get settingsGoalTitle => 'Uren per dag';

  @override
  String get settingsGoalHint =>
      'Een nieuw doel geldt vanaf vandaag. Eerdere dagen houden hun oude doel.';

  @override
  String get settingsLess => '15 minuten minder';

  @override
  String get settingsMore => '15 minuten meer';

  @override
  String get settingsNightTitle => 'Zo tellen de nachten';

  @override
  String get settingsNightBody =>
      'De nacht telt voor de volgende dag. Om 20:00 naar bed en om 07:00 beugel uit? Dan heb je al 11 uur binnen. Na 17:00 vraagt de app bij START of je naar bed gaat. Nee? Dan telt het voor vandaag. Blijft je beugel toch in tot na middernacht, dan telt het alsnog als nacht.';

  @override
  String get settingsWipe => 'Alles wissen';

  @override
  String get settingsWipeTitle => 'Echt alles wissen?';

  @override
  String get settingsWipeBody =>
      'Al je tijden, punten en badges zijn dan voorgoed weg. Twijfel je? Vraag het eerst aan een ouder of verzorger.';

  @override
  String get settingsWipeConfirm => 'Alles wissen';

  @override
  String get settingsPrivacy =>
      'Alles blijft op deze telefoon. Geen account, geen internet.';

  @override
  String get settingsLicenses => 'Opensourcelicenties';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get loadError =>
      'Er ging iets mis bij het openen van je gegevens. Sluit de app en open hem opnieuw.';
}
