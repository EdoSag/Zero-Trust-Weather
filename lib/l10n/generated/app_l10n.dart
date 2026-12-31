import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_l10n_en.dart';
import 'app_l10n_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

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
    Locale('he'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ZT Weather'**
  String get appTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @placesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get placesTooltip;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather without your location'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'ZT Weather never asks where you are. Pick a town by name and it shows the forecast for it.'**
  String get welcomeBody;

  /// No description provided for @welcomeSends.
  ///
  /// In en, this message translates to:
  /// **'Only the place you pick, rounded to about a kilometre, goes to the weather service. No account, no ads, and nothing runs in the background.'**
  String get welcomeSends;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get addPlace;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Getting the forecast…'**
  String get loading;

  /// No description provided for @failedUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the weather service. Check the connection and try again.'**
  String get failedUnreachable;

  /// No description provided for @failedBusy.
  ///
  /// In en, this message translates to:
  /// **'The weather service is taking no more requests from this network for now. Try again in a while.'**
  String get failedBusy;

  /// No description provided for @failedBadAnswer.
  ///
  /// In en, this message translates to:
  /// **'The weather service sent an answer ZT Weather couldn\'t read. Try again later.'**
  String get failedBadAnswer;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @keptUnreachable.
  ///
  /// In en, this message translates to:
  /// **'No connection to the weather service. This forecast is from {when}.'**
  String keptUnreachable(String when);

  /// No description provided for @keptBusy.
  ///
  /// In en, this message translates to:
  /// **'The weather service is taking no more requests for now. This forecast is from {when}.'**
  String keptBusy(String when);

  /// No description provided for @keptBadAnswer.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the newest forecast. This one is from {when}.'**
  String keptBadAnswer(String when);

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {when}'**
  String updatedAt(String when);

  /// No description provided for @dayAndTime.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String dayAndTime(String day, String time);

  /// No description provided for @nowGone.
  ///
  /// In en, this message translates to:
  /// **'The forecast kept on this phone has no hour for right now. Refresh when you have a connection.'**
  String get nowGone;

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature}'**
  String feelsLike(String temperature);

  /// No description provided for @highLow.
  ///
  /// In en, this message translates to:
  /// **'High {high} · Low {low}'**
  String highLow(String high, String low);

  /// A day's sky and its chance of rain, on one line
  ///
  /// In en, this message translates to:
  /// **'{sky} · {percent}'**
  String skyAndChance(String sky, String percent);

  /// No description provided for @sectionHours.
  ///
  /// In en, this message translates to:
  /// **'Next 24 hours'**
  String get sectionHours;

  /// No description provided for @sectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get sectionDetails;

  /// No description provided for @sectionDays.
  ///
  /// In en, this message translates to:
  /// **'Next days'**
  String get sectionDays;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @gusts.
  ///
  /// In en, this message translates to:
  /// **'Gusts up to {speed}'**
  String gusts(String speed);

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @precipitation.
  ///
  /// In en, this message translates to:
  /// **'Rain and snow'**
  String get precipitation;

  /// No description provided for @chanceOf.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance'**
  String chanceOf(String percent);

  /// No description provided for @uvIndex.
  ///
  /// In en, this message translates to:
  /// **'UV index'**
  String get uvIndex;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @valueWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{value} {unit}'**
  String valueWithUnit(String value, String unit);

  /// No description provided for @unitKmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get unitKmh;

  /// No description provided for @unitMs.
  ///
  /// In en, this message translates to:
  /// **'m/s'**
  String get unitMs;

  /// No description provided for @unitMph.
  ///
  /// In en, this message translates to:
  /// **'mph'**
  String get unitMph;

  /// No description provided for @unitKnots.
  ///
  /// In en, this message translates to:
  /// **'kn'**
  String get unitKnots;

  /// No description provided for @unitMm.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get unitMm;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInch;

  /// No description provided for @windFromN.
  ///
  /// In en, this message translates to:
  /// **'From the north'**
  String get windFromN;

  /// No description provided for @windFromNE.
  ///
  /// In en, this message translates to:
  /// **'From the north-east'**
  String get windFromNE;

  /// No description provided for @windFromE.
  ///
  /// In en, this message translates to:
  /// **'From the east'**
  String get windFromE;

  /// No description provided for @windFromSE.
  ///
  /// In en, this message translates to:
  /// **'From the south-east'**
  String get windFromSE;

  /// No description provided for @windFromS.
  ///
  /// In en, this message translates to:
  /// **'From the south'**
  String get windFromS;

  /// No description provided for @windFromSW.
  ///
  /// In en, this message translates to:
  /// **'From the south-west'**
  String get windFromSW;

  /// No description provided for @windFromW.
  ///
  /// In en, this message translates to:
  /// **'From the west'**
  String get windFromW;

  /// No description provided for @windFromNW.
  ///
  /// In en, this message translates to:
  /// **'From the north-west'**
  String get windFromNW;

  /// No description provided for @dataBy.
  ///
  /// In en, this message translates to:
  /// **'Weather data by {source}'**
  String dataBy(String source);

  /// No description provided for @skyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get skyClear;

  /// No description provided for @skyMainlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mainly clear'**
  String get skyMainlyClear;

  /// No description provided for @skyPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get skyPartlyCloudy;

  /// No description provided for @skyOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get skyOvercast;

  /// No description provided for @skyFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get skyFog;

  /// No description provided for @skyRimeFog.
  ///
  /// In en, this message translates to:
  /// **'Freezing fog'**
  String get skyRimeFog;

  /// No description provided for @skyDrizzleLight.
  ///
  /// In en, this message translates to:
  /// **'Light drizzle'**
  String get skyDrizzleLight;

  /// No description provided for @skyDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get skyDrizzle;

  /// No description provided for @skyDrizzleDense.
  ///
  /// In en, this message translates to:
  /// **'Heavy drizzle'**
  String get skyDrizzleDense;

  /// No description provided for @skyFreezingDrizzleLight.
  ///
  /// In en, this message translates to:
  /// **'Light freezing drizzle'**
  String get skyFreezingDrizzleLight;

  /// No description provided for @skyFreezingDrizzleDense.
  ///
  /// In en, this message translates to:
  /// **'Heavy freezing drizzle'**
  String get skyFreezingDrizzleDense;

  /// No description provided for @skyRainLight.
  ///
  /// In en, this message translates to:
  /// **'Light rain'**
  String get skyRainLight;

  /// No description provided for @skyRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get skyRain;

  /// No description provided for @skyRainHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get skyRainHeavy;

  /// No description provided for @skyFreezingRainLight.
  ///
  /// In en, this message translates to:
  /// **'Light freezing rain'**
  String get skyFreezingRainLight;

  /// No description provided for @skyFreezingRainHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy freezing rain'**
  String get skyFreezingRainHeavy;

  /// No description provided for @skySnowLight.
  ///
  /// In en, this message translates to:
  /// **'Light snow'**
  String get skySnowLight;

  /// No description provided for @skySnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get skySnow;

  /// No description provided for @skySnowHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow'**
  String get skySnowHeavy;

  /// No description provided for @skySnowGrains.
  ///
  /// In en, this message translates to:
  /// **'Snow grains'**
  String get skySnowGrains;

  /// No description provided for @skyShowersLight.
  ///
  /// In en, this message translates to:
  /// **'Light showers'**
  String get skyShowersLight;

  /// No description provided for @skyShowers.
  ///
  /// In en, this message translates to:
  /// **'Showers'**
  String get skyShowers;

  /// No description provided for @skyShowersViolent.
  ///
  /// In en, this message translates to:
  /// **'Violent showers'**
  String get skyShowersViolent;

  /// No description provided for @skySnowShowersLight.
  ///
  /// In en, this message translates to:
  /// **'Light snow showers'**
  String get skySnowShowersLight;

  /// No description provided for @skySnowShowersHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow showers'**
  String get skySnowShowersHeavy;

  /// No description provided for @skyThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get skyThunderstorm;

  /// No description provided for @skyThunderstormHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with hail'**
  String get skyThunderstormHail;

  /// No description provided for @skyThunderstormHeavyHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with heavy hail'**
  String get skyThunderstormHeavyHail;

  /// No description provided for @skyUnknown.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get skyUnknown;

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get placesTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a town'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get searchClear;

  /// No description provided for @searchNote.
  ///
  /// In en, this message translates to:
  /// **'What you type goes to the weather service, to find the place. Your location is never used.'**
  String get searchNote;

  /// No description provided for @searchMin.
  ///
  /// In en, this message translates to:
  /// **'Type at least two letters.'**
  String get searchMin;

  /// No description provided for @searchNone.
  ///
  /// In en, this message translates to:
  /// **'No place by that name.'**
  String get searchNone;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get searchResults;

  /// No description provided for @yourPlaces.
  ///
  /// In en, this message translates to:
  /// **'Your places'**
  String get yourPlaces;

  /// No description provided for @noPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places yet. Search for a town to add it.'**
  String get noPlaces;

  /// No description provided for @removePlace.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePlace(String name);

  /// No description provided for @placeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} was removed'**
  String placeRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @placeShown.
  ///
  /// In en, this message translates to:
  /// **'On the home screen'**
  String get placeShown;

  /// No description provided for @unitTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get unitTemperature;

  /// No description provided for @unitWind.
  ///
  /// In en, this message translates to:
  /// **'Wind speed'**
  String get unitWind;

  /// No description provided for @unitPrecipitation.
  ///
  /// In en, this message translates to:
  /// **'Rain and snow'**
  String get unitPrecipitation;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get fahrenheit;

  /// No description provided for @windKmh.
  ///
  /// In en, this message translates to:
  /// **'Kilometres per hour'**
  String get windKmh;

  /// No description provided for @windMs.
  ///
  /// In en, this message translates to:
  /// **'Metres per second'**
  String get windMs;

  /// No description provided for @windMph.
  ///
  /// In en, this message translates to:
  /// **'Miles per hour'**
  String get windMph;

  /// No description provided for @windKnots.
  ///
  /// In en, this message translates to:
  /// **'Knots'**
  String get windKnots;

  /// No description provided for @precipitationMm.
  ///
  /// In en, this message translates to:
  /// **'Millimetres'**
  String get precipitationMm;

  /// No description provided for @precipitationInch.
  ///
  /// In en, this message translates to:
  /// **'Inches'**
  String get precipitationInch;

  /// No description provided for @whatSends.
  ///
  /// In en, this message translates to:
  /// **'What ZT Weather sends'**
  String get whatSends;

  /// No description provided for @whatSendsHint.
  ///
  /// In en, this message translates to:
  /// **'Everything that leaves this phone, and what stays on it'**
  String get whatSendsHint;

  /// No description provided for @sendsIntro.
  ///
  /// In en, this message translates to:
  /// **'ZT Weather has no account, shows no ads and never asks for your location. It uses the internet only while it is open, and only for what is listed here.'**
  String get sendsIntro;

  /// No description provided for @sendsForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'The forecast'**
  String get sendsForecastTitle;

  /// No description provided for @sendsForecast.
  ///
  /// In en, this message translates to:
  /// **'When you open the app or refresh, it asks {source} for the forecast of the place on screen. The request carries that place, rounded to about a kilometre, and nothing about you or this phone. Your units are not sent either: every request asks for the same thing. A forecast less than 30 minutes old is not asked for again.'**
  String sendsForecast(String source);

  /// No description provided for @sendsSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'The place search'**
  String get sendsSearchTitle;

  /// No description provided for @sendsSearch.
  ///
  /// In en, this message translates to:
  /// **'While you search for a place, the letters you typed and the language of the app go to {source}, which answers with the places that match.'**
  String sendsSearch(String source);

  /// No description provided for @sendsAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your internet address'**
  String get sendsAddressTitle;

  /// No description provided for @sendsAddress.
  ///
  /// In en, this message translates to:
  /// **'Like every server, {source} sees the internet address a request comes from, and that can show roughly where your connection is. {source} says it deletes its logs after 90 days and shares them with no one. A VPN hides the address, if you use one.'**
  String sendsAddress(String source);

  /// No description provided for @sendsStaysTitle.
  ///
  /// In en, this message translates to:
  /// **'What stays on this phone'**
  String get sendsStaysTitle;

  /// No description provided for @sendsStays.
  ///
  /// In en, this message translates to:
  /// **'Your list of places, your units and the last forecast of each place. They are kept in the protected storage of this phone, and the app sends them nowhere.'**
  String get sendsStays;

  /// No description provided for @sendsUpdates.
  ///
  /// In en, this message translates to:
  /// **'Apart from the weather: when Settings is opened, the app asks GitHub whether a newer version of ZT Weather is out. \"Check for updates\" in Settings switches that off.'**
  String get sendsUpdates;

  /// No description provided for @sendsCredit.
  ///
  /// In en, this message translates to:
  /// **'Weather data by {source}, under the CC BY 4.0 licence. The place search uses GeoNames.'**
  String sendsCredit(String source);
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'he':
      return AppL10nHe();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
