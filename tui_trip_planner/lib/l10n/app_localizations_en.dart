// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TUI Trip Planner';

  @override
  String get hubTitle => 'Mobility Hub';

  @override
  String get appSubtitle => 'Trip Planner';

  @override
  String get logo => 'TUI logo';

  @override
  String get airplane => 'Airplane flying through clouds';

  @override
  String get planTrip => 'Plan your next trip';

  @override
  String get discoverRoute =>
      'Discover the most affordable route to your destination.';

  @override
  String get explore => 'Explore Destinations';

  @override
  String get seeAll => 'See all';

  @override
  String get noDestinations => 'No destinations available';

  @override
  String destinationCard(String city) {
    return 'Destination $city';
  }

  @override
  String selectedDestinationCard(String city) {
    return 'Destination $city, selected';
  }

  @override
  String get fromCity => 'From';

  @override
  String get toCity => 'To';

  @override
  String get swap => 'Swap departure and destination';

  @override
  String get findRoute => 'Find Cheapest Route';

  @override
  String get finding => 'Finding Route…';

  @override
  String get searching => 'Searching routes';

  @override
  String get loading => 'Loading';

  @override
  String get loadingCities => 'Loading destinations…';

  @override
  String get findingCities => 'Finding available flight destinations.';

  @override
  String get findingCheapest => 'Finding the cheapest route…';

  @override
  String get mayTakeSeconds => 'This may take a few seconds.';

  @override
  String get skyline => 'City skyline with a search icon';

  @override
  String get noCities => 'No cities available';

  @override
  String get noCitiesMessage =>
      'There are no flight destinations available right now.';

  @override
  String get retry => 'Retry';

  @override
  String get warning => 'Warning sign in front of clouds';

  @override
  String get routeError => 'Unable to calculate the route';

  @override
  String get routeErrorMessage =>
      'The route could not be calculated. Try searching again.';

  @override
  String get retrySearch => 'Retry Search';

  @override
  String get unexpectedError => 'Something went wrong';

  @override
  String get signpost => 'Direction signpost';

  @override
  String get noRoute => 'No route found';

  @override
  String get noRouteMessage =>
      'We couldn’t find a flight route between the selected cities.';

  @override
  String get anotherRoute => 'Try Another Route';

  @override
  String get networkError =>
      'Unable to connect. Please check your internet connection and try again.';

  @override
  String get timeoutError => 'The request took too long. Please try again.';

  @override
  String get serverError =>
      'Flight information is temporarily unavailable. Please try again.';

  @override
  String get unauthorizedError =>
      'Access to flight information was denied. Contact support if you need access.';

  @override
  String get responseError =>
      'We couldn’t retrieve flight information. Please try again.';

  @override
  String get dataError =>
      'The flight information is invalid. Please try again.';

  @override
  String get cancelledError => 'The request was cancelled. Please try again.';

  @override
  String get unknownError => 'Something unexpected happened. Please try again.';

  @override
  String get routeFound => 'Cheapest Route Found';

  @override
  String get itinerary => 'Flight Itinerary';

  @override
  String get noLegs => 'No flight legs are available for this route.';

  @override
  String get totalPrice => 'Total Price';

  @override
  String totalPriceSemantic(String price) {
    return 'Total price $price';
  }

  @override
  String get routeOnMap => 'Route on Map';

  @override
  String get expandMap => 'Expand route map';

  @override
  String get routeMap => 'Route Map';

  @override
  String get backToPlanner => 'Back to trip planner';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get showMapAttribution => 'Show map attribution';

  @override
  String get hideMapAttribution => 'Hide map attribution';

  @override
  String get coordinatesUnavailable => 'Route coordinates are unavailable.';

  @override
  String originMarker(String city) {
    return 'Origin: $city';
  }

  @override
  String destinationMarker(String city) {
    return 'Destination: $city';
  }

  @override
  String stopMarker(String city) {
    return 'Intermediate stop: $city';
  }

  @override
  String flightNumber(int index) {
    return 'Flight $index';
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
      other: '$count flight legs',
      one: '1 flight leg',
    );
    return '$_temp0';
  }

  @override
  String stopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
      zero: 'Direct',
    );
    return '$_temp0';
  }
}
