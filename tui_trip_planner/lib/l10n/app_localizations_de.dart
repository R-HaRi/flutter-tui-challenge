// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'TUI Reiseplaner';

  @override
  String get hubTitle => 'Mobility Hub';

  @override
  String get appSubtitle => 'Reiseplaner';

  @override
  String get logo => 'TUI-Logo';

  @override
  String get airplane => 'Flugzeug fliegt durch Wolken';

  @override
  String get planTrip => 'Planen Sie Ihre nächste Reise';

  @override
  String get discoverRoute =>
      'Finden Sie die günstigste Route zu Ihrem Reiseziel.';

  @override
  String get explore => 'Reiseziele entdecken';

  @override
  String get seeAll => 'Alle anzeigen';

  @override
  String get noDestinations => 'Keine Reiseziele verfügbar';

  @override
  String destinationCard(String city) {
    return 'Reiseziel $city';
  }

  @override
  String selectedDestinationCard(String city) {
    return 'Reiseziel $city, ausgewählt';
  }

  @override
  String get fromCity => 'Von';

  @override
  String get toCity => 'Nach';

  @override
  String get swap => 'Abflugort und Ziel tauschen';

  @override
  String get findRoute => 'Günstigste Route finden';

  @override
  String get finding => 'Route wird gesucht …';

  @override
  String get searching => 'Routen werden gesucht';

  @override
  String get loading => 'Wird geladen';

  @override
  String get loadingCities => 'Reiseziele werden geladen …';

  @override
  String get findingCities => 'Verfügbare Flugziele werden gesucht.';

  @override
  String get findingCheapest => 'Die günstigste Route wird gesucht …';

  @override
  String get mayTakeSeconds => 'Dies kann einige Sekunden dauern.';

  @override
  String get skyline => 'Stadtsilhouette mit Suchsymbol';

  @override
  String get noCities => 'Keine Städte verfügbar';

  @override
  String get noCitiesMessage => 'Derzeit sind keine Flugziele verfügbar.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get warning => 'Warnschild vor Wolken';

  @override
  String get routeError => 'Route konnte nicht berechnet werden';

  @override
  String get routeErrorMessage =>
      'Die Route konnte nicht berechnet werden. Wiederholen Sie die Suche.';

  @override
  String get retrySearch => 'Suche wiederholen';

  @override
  String get unexpectedError => 'Ein Fehler ist aufgetreten';

  @override
  String get signpost => 'Wegweiser';

  @override
  String get noRoute => 'Keine Route gefunden';

  @override
  String get noRouteMessage =>
      'Zwischen den ausgewählten Städten wurde keine Flugroute gefunden.';

  @override
  String get anotherRoute => 'Andere Route suchen';

  @override
  String get networkError =>
      'Keine Verbindung. Prüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get timeoutError =>
      'Die Anfrage hat zu lange gedauert. Bitte versuchen Sie es erneut.';

  @override
  String get serverError =>
      'Fluginformationen sind vorübergehend nicht verfügbar. Bitte versuchen Sie es erneut.';

  @override
  String get unauthorizedError =>
      'Zugriff auf Fluginformationen verweigert. Wenden Sie sich bei Bedarf an den Support.';

  @override
  String get responseError =>
      'Fluginformationen konnten nicht abgerufen werden. Bitte versuchen Sie es erneut.';

  @override
  String get dataError =>
      'Die Fluginformationen sind ungültig. Bitte versuchen Sie es erneut.';

  @override
  String get cancelledError =>
      'Die Anfrage wurde abgebrochen. Bitte versuchen Sie es erneut.';

  @override
  String get unknownError =>
      'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get routeFound => 'Günstigste Route gefunden';

  @override
  String get itinerary => 'Flugplan';

  @override
  String get noLegs => 'Für diese Route sind keine Flugabschnitte verfügbar.';

  @override
  String get totalPrice => 'Gesamtpreis';

  @override
  String totalPriceSemantic(String price) {
    return 'Gesamtpreis $price';
  }

  @override
  String get routeOnMap => 'Route auf der Karte';

  @override
  String get expandMap => 'Routenkarte vergrößern';

  @override
  String get routeMap => 'Routenkarte';

  @override
  String get backToPlanner => 'Zurück zum Reiseplaner';

  @override
  String get zoomIn => 'Vergrößern';

  @override
  String get zoomOut => 'Verkleinern';

  @override
  String get showMapAttribution => 'Kartenquellen anzeigen';

  @override
  String get hideMapAttribution => 'Kartenquellen ausblenden';

  @override
  String get coordinatesUnavailable =>
      'Die Routenkoordinaten sind nicht verfügbar.';

  @override
  String originMarker(String city) {
    return 'Abflugort: $city';
  }

  @override
  String destinationMarker(String city) {
    return 'Ziel: $city';
  }

  @override
  String stopMarker(String city) {
    return 'Zwischenstopp: $city';
  }

  @override
  String flightNumber(int index) {
    return 'Flug $index';
  }

  @override
  String routePair(String from, String to) {
    return '$from → $to';
  }

  @override
  String routeDetails(String legs, String stops) {
    return '$legs · $stops';
  }

  @override
  String legCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Flugabschnitte',
      one: '1 Flugabschnitt',
    );
    return '$_temp0';
  }

  @override
  String stopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zwischenstopps',
      one: '1 Zwischenstopp',
      zero: 'Direkt',
    );
    return '$_temp0';
  }
}
