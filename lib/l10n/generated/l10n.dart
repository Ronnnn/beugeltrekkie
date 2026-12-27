import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'l10n_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('nl')];

  /// App name. FIXED VALUE: beugeltrekkie
  ///
  /// In nl, this message translates to:
  /// **'beugeltrekkie'**
  String get appTitle;

  /// Name of the mascot: a cheeky molar-shaped space explorer wearing the brace. Invent a good short name (max 10 chars), no existing brand/film character.
  ///
  /// In nl, this message translates to:
  /// **'Knars'**
  String get mascotName;

  /// Bottom tab: today's timer. max 9 chars
  ///
  /// In nl, this message translates to:
  /// **'Vandaag'**
  String get navToday;

  /// Bottom tab: scores, charts, history. max 9 chars
  ///
  /// In nl, this message translates to:
  /// **'Scores'**
  String get navScores;

  /// Bottom tab: points, ranks, badges, outfits. max 9 chars
  ///
  /// In nl, this message translates to:
  /// **'Prijzen'**
  String get navPrizes;

  /// Tooltip/title of the settings screen
  ///
  /// In nl, this message translates to:
  /// **'Instellingen'**
  String get navSettings;

  /// Short duration. FIXED VALUE: {hours}u {minutes}m
  ///
  /// In nl, this message translates to:
  /// **'{hours}u {minutes}m'**
  String durationHm(int hours, String minutes);

  /// Short duration under an hour. FIXED VALUE: {minutes} min
  ///
  /// In nl, this message translates to:
  /// **'{minutes} min'**
  String durationM(int minutes);

  /// Screen reader version of a duration in full words
  ///
  /// In nl, this message translates to:
  /// **'{hours} uur en {minutes, plural, one{1 minuut} other{{minutes} minuten}}'**
  String durationSpoken(int hours, int minutes);

  /// First-run headline, mascot says hi. max 32 chars
  ///
  /// In nl, this message translates to:
  /// **'Welkom aan boord!'**
  String get onboardingTitle;

  /// 2 short sentences: mascot introduces itself (use the mascot name literally) and what the app does: press START when brace goes in, STOP when it comes out.
  ///
  /// In nl, this message translates to:
  /// **'Ik ben Knars, kies van beroep en ruimtereiziger in mijn vrije tijd. Druk op START als je beugel erin gaat en op STOP als hij eruit komt, dan tel ik de uren.'**
  String get onboardingBody;

  /// Question: how many hours a day must your brace be in? max 48 chars
  ///
  /// In nl, this message translates to:
  /// **'Hoeveel uur per dag moet je beugel in?'**
  String get onboardingGoalQuestion;

  /// Hint: unsure? your orthodontist knows. max 60 chars
  ///
  /// In nl, this message translates to:
  /// **'Weet je het niet zeker? Je orthodontist weet het wel.'**
  String get onboardingGoalHint;

  /// 2 short sentences: the night counts for the next day, however early or late you go to bed, so you wake up with hours already in the pocket. If you press START after 17:00, Knars asks whether you are going to bed. max 170 chars
  ///
  /// In nl, this message translates to:
  /// **'De nacht telt mee voor de volgende dag, hoe laat je ook naar bed gaat, dus je wordt wakker met uren op zak. Druk je na 17:00 op START, dan vraagt Knars of je gaat slapen.'**
  String get onboardingNight;

  /// Button that finishes onboarding. max 18 chars
  ///
  /// In nl, this message translates to:
  /// **'Aan de slag'**
  String get onboardingButton;

  /// FIXED VALUE: START
  ///
  /// In nl, this message translates to:
  /// **'START'**
  String get homeStart;

  /// FIXED VALUE: STOP
  ///
  /// In nl, this message translates to:
  /// **'STOP'**
  String get homeStop;

  /// Tiny caption under START on the button: brace goes in. max 20 chars
  ///
  /// In nl, this message translates to:
  /// **'beugel in'**
  String get homeStartHint;

  /// Tiny caption under STOP on the button: brace comes out. max 20 chars
  ///
  /// In nl, this message translates to:
  /// **'beugel uit'**
  String get homeStopHint;

  /// Label above the timer: counting for today. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Telt voor vandaag'**
  String get homeDayToday;

  /// Label above the timer once the night has begun: this already counts for tomorrow. max 26 chars
  ///
  /// In nl, this message translates to:
  /// **'Telt al voor {weekday}'**
  String homeDayTomorrow(String weekday);

  /// Label under the big worn-time number. max 18 chars, no placeholder
  ///
  /// In nl, this message translates to:
  /// **'gedragen'**
  String get homeWorn;

  /// Time still to wear today. max 14 chars + time
  ///
  /// In nl, this message translates to:
  /// **'Nog {time} te gaan'**
  String homeRemaining(String time);

  /// Shown instead of remaining when goal is reached. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Doel gehaald'**
  String get homeGoalReached;

  /// Time worn beyond the goal
  ///
  /// In nl, this message translates to:
  /// **'{time} extra'**
  String homeExtra(String time);

  /// Today's goal
  ///
  /// In nl, this message translates to:
  /// **'Doel: {time}'**
  String homeGoal(String time);

  /// While wearing: clock time at which the goal will be reached if brace stays in. max 24 chars + time
  ///
  /// In nl, this message translates to:
  /// **'Om {time} haal je je doel'**
  String homeFinishAt(String time);

  /// Same, but that moment is tomorrow
  ///
  /// In nl, this message translates to:
  /// **'Morgen om {time} haal je je doel'**
  String homeFinishTomorrowAt(String time);

  /// Not wearing: latest clock time the brace must go back in to still make the goal before bedtime. Friendly, urgent, not scary. max 34 chars + time
  ///
  /// In nl, this message translates to:
  /// **'Beugel in vóór {time}, dan haal je het'**
  String homeLatestStart(String time);

  /// Goal can probably not be made any more before bedtime (bedtime is an estimate, so do not sound absolute). Kind and motivating: nearly also counts, and the coming night already counts for tomorrow. max 90 chars
  ///
  /// In nl, this message translates to:
  /// **'Je doel wordt vandaag waarschijnlijk krap. Bijna telt ook. Vannacht telt al voor morgen.'**
  String get homeUnreachable;

  /// Replaces homeUnreachable on the very first day, when the app was installed too late in the day to still make the goal. Cheerful: today is a practice day (use the word Oefendag), the first real brace day starts with the coming night. max 80 chars
  ///
  /// In nl, this message translates to:
  /// **'Oefendag vandaag, lekker inkomen. Vannacht begint je eerste echte beugeldag.'**
  String get homeWarmup;

  /// Shown in small text in the evening while the brace is in and the child said it is not going to bed yet: if the brace stays in all night, this whole stretch will count for tomorrow. max 75 chars
  ///
  /// In nl, this message translates to:
  /// **'Blijft je beugel de hele nacht in? Dan telt dit stuk alsnog voor morgen.'**
  String get homeNightHint;

  /// Question right after START was pressed after 17:00: are you going to bed (already)? The brace is already in. max 26 chars
  ///
  /// In nl, this message translates to:
  /// **'Ga je al naar bed?'**
  String get bedtimeQuestion;

  /// One short sentence under the question that says why it matters: then the night counts for tomorrow. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Dan telt deze nacht helemaal mee voor morgen.'**
  String get bedtimeExplain;

  /// Big button: yes, I am going to bed. max 14 chars
  ///
  /// In nl, this message translates to:
  /// **'Ja, naar bed'**
  String get bedtimeYes;

  /// Big button: no, not yet. max 14 chars
  ///
  /// In nl, this message translates to:
  /// **'Nee, nog niet'**
  String get bedtimeNo;

  /// Brace has been in since clock time
  ///
  /// In nl, this message translates to:
  /// **'Beugel in sinds {time}'**
  String homeInSince(String time);

  /// Brace has been out since clock time
  ///
  /// In nl, this message translates to:
  /// **'Beugel uit sinds {time}'**
  String homeOutSince(String time);

  /// Shown when the brace has been in for more than 16 hours without a break: maybe STOP was forgotten. Friendly question that also says you can fix the time in the logbook on the Scores tab. max 80 chars
  ///
  /// In nl, this message translates to:
  /// **'Beugel nog in? Of STOP vergeten? Pas de tijd aan in het logboek bij Scores.'**
  String get homeStillIn;

  /// Status before the very first START ever. max 40 chars
  ///
  /// In nl, this message translates to:
  /// **'Beugel in? Druk dan op START.'**
  String get homeNeverWorn;

  /// Hint on the speech bubble: tap to reveal the punchline. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Tik voor de clou'**
  String get homeJokeHint;

  /// Button to replay the celebration after goal reached. max 20 chars
  ///
  /// In nl, this message translates to:
  /// **'Feestje opnieuw'**
  String get homeReplayParty;

  /// Streak length in days in a row (plural, count)
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, =0{Nog geen reeks} one{1 dag op rij} other{{count} dagen op rij}}'**
  String streakDays(int count);

  /// Amount of points (plural, count)
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, one{1 punt} other{{count} punten}}'**
  String pointsAmount(int count);

  /// Screen reader text for the progress ring
  ///
  /// In nl, this message translates to:
  /// **'{percent} procent van je doel gehaald'**
  String homeRingSemantics(int percent);

  /// Scores screen title. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Jouw scores'**
  String get scoresTitle;

  /// Last 7 days score label. max 16 chars
  ///
  /// In nl, this message translates to:
  /// **'Laatste 7 dagen'**
  String get scoresWeek;

  /// Last 30 days score label. max 16 chars
  ///
  /// In nl, this message translates to:
  /// **'Laatste 30 dagen'**
  String get scoresMonth;

  /// Shown when there is no score yet (after the first full day it appears). max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Nog geen score. Na je eerste volle beugeldag staat hij hier.'**
  String get scoresNone;

  /// Bar chart title: per day hours worn / points. max 26 chars
  ///
  /// In nl, this message translates to:
  /// **'Uren en punten per dag'**
  String get chartWornTitle;

  /// Toggle: hours
  ///
  /// In nl, this message translates to:
  /// **'Uren'**
  String get chartHours;

  /// Toggle: points
  ///
  /// In nl, this message translates to:
  /// **'Punten'**
  String get chartPoints;

  /// Toggle: 7 days. max 8 chars
  ///
  /// In nl, this message translates to:
  /// **'7 dagen'**
  String get chartWeek;

  /// Toggle: 30 days. max 8 chars
  ///
  /// In nl, this message translates to:
  /// **'30 dagen'**
  String get chartMonth;

  /// Label at the goal line in the chart. max 6 chars
  ///
  /// In nl, this message translates to:
  /// **'doel'**
  String get chartGoalLine;

  /// Title of the timeline chart showing at which hours of the day the brace was in. max 30 chars
  ///
  /// In nl, this message translates to:
  /// **'Wanneer zat je beugel in?'**
  String get chartRhythmTitle;

  /// One sentence explaining the timeline chart: every bar shows one day, starting with the night before it (from 18:00 the evening before until midnight); coloured = brace in. max 90 chars
  ///
  /// In nl, this message translates to:
  /// **'Elke balk is één dag, met de nacht ervoor erbij. Gekleurd betekent: beugel in.'**
  String get chartRhythmHint;

  /// Title of the 5-week calendar where every day is a tooth that shines or not. max 26 chars
  ///
  /// In nl, this message translates to:
  /// **'Tandenkalender'**
  String get chartCalendarTitle;

  /// Legend: goal reached. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Gehaald'**
  String get legendReached;

  /// Legend: nearly (80% or more). max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Bijna'**
  String get legendNear;

  /// Legend: less than 80%. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Onder 80%'**
  String get legendLow;

  /// Legend: not worn. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Geen uren'**
  String get legendNone;

  /// Title above a few personal records. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Jouw records'**
  String get factsTitle;

  /// Label: longest time in one go. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Langst achter elkaar'**
  String get factLongest;

  /// Label: total time worn ever. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Totaal gedragen'**
  String get factTotal;

  /// Label: average per day over last 30 days. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Gemiddeld per dag'**
  String get factAverage;

  /// Label: longest streak ever. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Langste reeks'**
  String get factStreak;

  /// Title of the list with all days. max 20 chars
  ///
  /// In nl, this message translates to:
  /// **'Logboek'**
  String get historyTitle;

  /// Empty state, no days yet: funny nudge to press START. max 90 chars
  ///
  /// In nl, this message translates to:
  /// **'Dit logboek is leger dan de ruimte. Doe je beugel in en druk op START.'**
  String get historyEmpty;

  /// List label for the running day. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Vandaag'**
  String get historyToday;

  /// List label for tomorrow, shown once the night has begun. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Morgen'**
  String get historyTomorrow;

  /// List label for yesterday. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Gisteren'**
  String get historyYesterday;

  /// Button to show more days. max 18 chars
  ///
  /// In nl, this message translates to:
  /// **'Meer dagen tonen'**
  String get historyMore;

  /// Label on the very first (partial) day: a practice day that does not count in the score. max 16 chars
  ///
  /// In nl, this message translates to:
  /// **'Oefendag'**
  String get dayWarmup;

  /// Worn versus goal in the day detail
  ///
  /// In nl, this message translates to:
  /// **'{worn} van {goal} gedragen'**
  String dayDetailWorn(String worn, String goal);

  /// No sessions on this day. max 60 chars
  ///
  /// In nl, this message translates to:
  /// **'Geen beugeltijd op deze dag.'**
  String get dayDetailEmpty;

  /// Explains: forgot to press? tap a time to fix it. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Vergeten te drukken? Tik op een tijd om hem aan te passen.'**
  String get dayDetailHint;

  /// End of a session that is still running. max 6 chars
  ///
  /// In nl, this message translates to:
  /// **'nu'**
  String get sessionNow;

  /// Button: add a forgotten session. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Draagtijd toevoegen'**
  String get sessionAdd;

  /// Title when editing a session. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Draagtijd aanpassen'**
  String get sessionEditTitle;

  /// Title when adding a session. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Draagtijd toevoegen'**
  String get sessionAddTitle;

  /// Field label: brace went in at. max 14 chars
  ///
  /// In nl, this message translates to:
  /// **'Beugel in om'**
  String get sessionIn;

  /// Field label: brace came out at. max 14 chars
  ///
  /// In nl, this message translates to:
  /// **'Beugel uit om'**
  String get sessionOut;

  /// Value for the out-field when still wearing. max 18 chars
  ///
  /// In nl, this message translates to:
  /// **'Zit er nog in'**
  String get sessionStillIn;

  /// Label of an on/off switch in the time editor: this stretch belongs to the night. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Hoort bij de nacht'**
  String get sessionNight;

  /// Small text under that switch: it then counts for the given day
  ///
  /// In nl, this message translates to:
  /// **'Telt dan mee voor {weekday}'**
  String sessionNightHint(String weekday);

  /// Save button. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Opslaan'**
  String get sessionSave;

  /// Delete button. max 14 chars
  ///
  /// In nl, this message translates to:
  /// **'Verwijderen'**
  String get sessionDelete;

  /// Snackbar after deleting. max 40 chars
  ///
  /// In nl, this message translates to:
  /// **'Draagtijd verwijderd'**
  String get sessionDeleted;

  /// Undo action. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Terugzetten'**
  String get undo;

  /// Cancel button. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Annuleren'**
  String get cancel;

  /// Close button. max 12 chars
  ///
  /// In nl, this message translates to:
  /// **'Sluiten'**
  String get close;

  /// Validation: out-time must be after in-time. Say what to do. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Kies een eindtijd die later is dan de begintijd.'**
  String get errorEndBeforeStart;

  /// Validation: time is in the future. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Die tijd moet nog komen. Kies een tijd die al voorbij is.'**
  String get errorFuture;

  /// Validation: overlaps another session. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Deze tijd overlapt een andere draagtijd. Pas de tijden aan.'**
  String get errorOverlap;

  /// Prizes screen title. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Prijzenkast'**
  String get prizesTitle;

  /// Rank number label
  ///
  /// In nl, this message translates to:
  /// **'Rang {number}'**
  String rankLabel(int number);

  /// Points to go until the next rank (points is a formatted number)
  ///
  /// In nl, this message translates to:
  /// **'Nog {points} punten tot {rank}'**
  String rankNext(String points, String rank);

  /// Highest rank reached. max 50 chars
  ///
  /// In nl, this message translates to:
  /// **'Hoogste rang bereikt. Hoger kan alleen per raket.'**
  String get rankMax;

  /// Streak card title. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Jouw reeks'**
  String get streakTitle;

  /// No streak currently: how to start one. max 70 chars
  ///
  /// In nl, this message translates to:
  /// **'Nog geen reeks. Haal vandaag je doel en dag 1 staat op de teller.'**
  String get streakNone;

  /// Best streak ever (plural, count days)
  ///
  /// In nl, this message translates to:
  /// **'Beste reeks: {count, plural, one{1 dag} other{{count} dagen}}'**
  String streakBest(int count);

  /// Title of the dressing room where the mascot's outfit is chosen. max 24 chars
  ///
  /// In nl, this message translates to:
  /// **'Kleedkamer van Knars'**
  String get outfitsTitle;

  /// Outfit is unlocked at a rank
  ///
  /// In nl, this message translates to:
  /// **'Vanaf rang {rank}'**
  String outfitLocked(String rank);

  /// Badges section title. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// How many badges earned
  ///
  /// In nl, this message translates to:
  /// **'{earned} van {total} verdiend'**
  String badgesCount(int earned, int total);

  /// Title of the points explanation. max 26 chars
  ///
  /// In nl, this message translates to:
  /// **'Zo verdien je punten'**
  String get howTitle;

  /// Row: goal reached (points shown separately). max 34 chars
  ///
  /// In nl, this message translates to:
  /// **'Doel gehaald'**
  String get howReached;

  /// Row: nearly reached, 80% or more. max 34 chars
  ///
  /// In nl, this message translates to:
  /// **'Bijna gehaald (80% of meer)'**
  String get howNear;

  /// Row: every extra half hour (max 5 times). max 34 chars
  ///
  /// In nl, this message translates to:
  /// **'Elk extra half uur (max. 5 keer)'**
  String get howExtra;

  /// Row: every streak day after the first, up to 5. max 38 chars
  ///
  /// In nl, this message translates to:
  /// **'Extra reeksdag (max. 5 keer)'**
  String get howStreak;

  /// Points earned today, big
  ///
  /// In nl, this message translates to:
  /// **'+{points} punten'**
  String celebrationPoints(int points);

  /// Streak line (plural, count) with a cheer
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, one{Dag 1 van je reeks. Het begin is er!} other{{count} dagen op rij. Niet te stoppen!}}'**
  String celebrationStreak(int count);

  /// New rank unlocked
  ///
  /// In nl, this message translates to:
  /// **'Nieuwe rang: {rank}'**
  String celebrationNewRank(String rank);

  /// New badge(s) earned (plural, count)
  ///
  /// In nl, this message translates to:
  /// **'{count, plural, one{Nieuwe badge verdiend} other{{count} nieuwe badges verdiend}}'**
  String celebrationNewBadge(int count);

  /// Button to close the party. max 16 chars
  ///
  /// In nl, this message translates to:
  /// **'Verder'**
  String get celebrationButton;

  /// Setting: hours per day. max 30 chars
  ///
  /// In nl, this message translates to:
  /// **'Uren per dag'**
  String get settingsGoalTitle;

  /// A new goal counts from today on; earlier days keep their old goal. max 90 chars
  ///
  /// In nl, this message translates to:
  /// **'Een nieuw doel geldt vanaf vandaag. Eerdere dagen houden hun oude doel.'**
  String get settingsGoalHint;

  /// Accessibility label: 15 minutes less
  ///
  /// In nl, this message translates to:
  /// **'15 minuten minder'**
  String get settingsLess;

  /// Accessibility label: 15 minutes more
  ///
  /// In nl, this message translates to:
  /// **'15 minuten meer'**
  String get settingsMore;

  /// Title of the info card about how nights are counted. max 34 chars
  ///
  /// In nl, this message translates to:
  /// **'Zo tellen de nachten'**
  String get settingsNightTitle;

  /// Explains the rule with an example: to bed at 20:00 and brace out at 07:00 = 11 hours for the new day. After 17:00 the app asks at START whether you are going to bed. No? Then it counts for today. But if the brace then stays in past midnight, the app counts it as the night after all. max 280 chars
  ///
  /// In nl, this message translates to:
  /// **'De nacht telt voor de volgende dag. Om 20:00 naar bed en om 07:00 beugel uit? Dan heb je al 11 uur binnen. Na 17:00 vraagt de app bij START of je naar bed gaat. Nee? Dan telt het voor vandaag. Blijft je beugel toch in tot na middernacht, dan telt het alsnog als nacht.'**
  String get settingsNightBody;

  /// Button: erase everything. max 22 chars
  ///
  /// In nl, this message translates to:
  /// **'Alles wissen'**
  String get settingsWipe;

  /// Confirm dialog title. max 34 chars
  ///
  /// In nl, this message translates to:
  /// **'Echt alles wissen?'**
  String get settingsWipeTitle;

  /// Confirm dialog body: all times, points and badges are gone for good; ask a parent if unsure. max 130 chars
  ///
  /// In nl, this message translates to:
  /// **'Al je tijden, punten en badges zijn dan voorgoed weg. Twijfel je? Vraag het eerst aan een ouder of verzorger.'**
  String get settingsWipeBody;

  /// Confirm button of the dialog, names the action. max 18 chars
  ///
  /// In nl, this message translates to:
  /// **'Alles wissen'**
  String get settingsWipeConfirm;

  /// Reassurance: everything stays on this phone, no account, no internet. max 90 chars
  ///
  /// In nl, this message translates to:
  /// **'Alles blijft op deze telefoon. Geen account, geen internet.'**
  String get settingsPrivacy;

  /// Row opening the open-source licences. max 30 chars
  ///
  /// In nl, this message translates to:
  /// **'Opensourcelicenties'**
  String get settingsLicenses;

  /// Version label
  ///
  /// In nl, this message translates to:
  /// **'Versie {version}'**
  String settingsVersion(String version);

  /// Something went wrong opening the data; try closing and reopening the app. max 100 chars
  ///
  /// In nl, this message translates to:
  /// **'Er ging iets mis bij het openen van je gegevens. Sluit de app en open hem opnieuw.'**
  String get loadError;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'nl':
      return L10nNl();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
