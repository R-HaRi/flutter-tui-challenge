import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TUI Trip Planner'**
  String get appTitle;

  /// No description provided for @hubTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobility Hub'**
  String get hubTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Trip Planner'**
  String get appSubtitle;

  /// No description provided for @logo.
  ///
  /// In en, this message translates to:
  /// **'TUI logo'**
  String get logo;

  /// No description provided for @airplane.
  ///
  /// In en, this message translates to:
  /// **'Airplane flying through clouds'**
  String get airplane;

  /// No description provided for @planTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan your next trip'**
  String get planTrip;

  /// No description provided for @discoverRoute.
  ///
  /// In en, this message translates to:
  /// **'Discover the most affordable route to your destination.'**
  String get discoverRoute;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore Destinations'**
  String get explore;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noDestinations.
  ///
  /// In en, this message translates to:
  /// **'No destinations available'**
  String get noDestinations;

  /// No description provided for @destinationCard.
  ///
  /// In en, this message translates to:
  /// **'Destination {city}'**
  String destinationCard(String city);

  /// No description provided for @selectedDestinationCard.
  ///
  /// In en, this message translates to:
  /// **'Destination {city}, selected'**
  String selectedDestinationCard(String city);

  /// No description provided for @fromCity.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromCity;

  /// No description provided for @toCity.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toCity;

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap departure and destination'**
  String get swap;

  /// No description provided for @findRoute.
  ///
  /// In en, this message translates to:
  /// **'Find Cheapest Route'**
  String get findRoute;

  /// No description provided for @finding.
  ///
  /// In en, this message translates to:
  /// **'Finding Route…'**
  String get finding;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching routes'**
  String get searching;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadingCities.
  ///
  /// In en, this message translates to:
  /// **'Loading destinations…'**
  String get loadingCities;

  /// No description provided for @findingCities.
  ///
  /// In en, this message translates to:
  /// **'Finding available flight destinations.'**
  String get findingCities;

  /// No description provided for @findingCheapest.
  ///
  /// In en, this message translates to:
  /// **'Finding the cheapest route…'**
  String get findingCheapest;

  /// No description provided for @mayTakeSeconds.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds.'**
  String get mayTakeSeconds;

  /// No description provided for @skyline.
  ///
  /// In en, this message translates to:
  /// **'City skyline with a search icon'**
  String get skyline;

  /// No description provided for @noCities.
  ///
  /// In en, this message translates to:
  /// **'No cities available'**
  String get noCities;

  /// No description provided for @noCitiesMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no flight destinations available right now.'**
  String get noCitiesMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning sign in front of clouds'**
  String get warning;

  /// No description provided for @routeError.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate the route'**
  String get routeError;

  /// No description provided for @routeErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The route could not be calculated. Try searching again.'**
  String get routeErrorMessage;

  /// No description provided for @retrySearch.
  ///
  /// In en, this message translates to:
  /// **'Retry Search'**
  String get retrySearch;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get unexpectedError;

  /// No description provided for @signpost.
  ///
  /// In en, this message translates to:
  /// **'Direction signpost'**
  String get signpost;

  /// No description provided for @noRoute.
  ///
  /// In en, this message translates to:
  /// **'No route found'**
  String get noRoute;

  /// No description provided for @noRouteMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find a flight route between the selected cities.'**
  String get noRouteMessage;

  /// No description provided for @anotherRoute.
  ///
  /// In en, this message translates to:
  /// **'Try Another Route'**
  String get anotherRoute;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your internet connection and try again.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get timeoutError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Flight information is temporarily unavailable. Please try again.'**
  String get serverError;

  /// No description provided for @unauthorizedError.
  ///
  /// In en, this message translates to:
  /// **'Access to flight information was denied. Contact support if you need access.'**
  String get unauthorizedError;

  /// No description provided for @responseError.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t retrieve flight information. Please try again.'**
  String get responseError;

  /// No description provided for @dataError.
  ///
  /// In en, this message translates to:
  /// **'The flight information is invalid. Please try again.'**
  String get dataError;

  /// No description provided for @cancelledError.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled. Please try again.'**
  String get cancelledError;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get unknownError;

  /// No description provided for @routeFound.
  ///
  /// In en, this message translates to:
  /// **'Cheapest Route Found'**
  String get routeFound;

  /// No description provided for @itinerary.
  ///
  /// In en, this message translates to:
  /// **'Flight Itinerary'**
  String get itinerary;

  /// No description provided for @noLegs.
  ///
  /// In en, this message translates to:
  /// **'No flight legs are available for this route.'**
  String get noLegs;

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get totalPrice;

  /// No description provided for @totalPriceSemantic.
  ///
  /// In en, this message translates to:
  /// **'Total price {price}'**
  String totalPriceSemantic(String price);

  /// No description provided for @routeOnMap.
  ///
  /// In en, this message translates to:
  /// **'Route on Map'**
  String get routeOnMap;

  /// No description provided for @expandMap.
  ///
  /// In en, this message translates to:
  /// **'Expand route map'**
  String get expandMap;

  /// No description provided for @routeMap.
  ///
  /// In en, this message translates to:
  /// **'Route Map'**
  String get routeMap;

  /// No description provided for @backToPlanner.
  ///
  /// In en, this message translates to:
  /// **'Back to trip planner'**
  String get backToPlanner;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @showMapAttribution.
  ///
  /// In en, this message translates to:
  /// **'Show map attribution'**
  String get showMapAttribution;

  /// No description provided for @hideMapAttribution.
  ///
  /// In en, this message translates to:
  /// **'Hide map attribution'**
  String get hideMapAttribution;

  /// No description provided for @coordinatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Route coordinates are unavailable.'**
  String get coordinatesUnavailable;

  /// No description provided for @originMarker.
  ///
  /// In en, this message translates to:
  /// **'Origin: {city}'**
  String originMarker(String city);

  /// No description provided for @destinationMarker.
  ///
  /// In en, this message translates to:
  /// **'Destination: {city}'**
  String destinationMarker(String city);

  /// No description provided for @stopMarker.
  ///
  /// In en, this message translates to:
  /// **'Intermediate stop: {city}'**
  String stopMarker(String city);

  /// No description provided for @flightNumber.
  ///
  /// In en, this message translates to:
  /// **'Flight {index}'**
  String flightNumber(int index);

  /// No description provided for @routePair.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String routePair(String from, String to);

  /// No description provided for @routeDetails.
  ///
  /// In en, this message translates to:
  /// **'{legs} · {stops}'**
  String routeDetails(String legs, String stops);

  /// No description provided for @legCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 flight leg} other {{count} flight legs}}'**
  String legCount(int count);

  /// No description provided for @stopCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {Direct} one {1 stop} other {{count} stops}}'**
  String stopCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
