// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ZT Weather';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get placesTooltip => 'Places';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get welcomeTitle => 'Weather without your location';

  @override
  String get welcomeBody =>
      'ZT Weather never asks where you are. Pick a town by name and it shows the forecast for it.';

  @override
  String get welcomeSends =>
      'Only the place you pick, rounded to about a kilometre, goes to the weather service. No account, no ads, and nothing runs in the background.';

  @override
  String get addPlace => 'Add a place';

  @override
  String get loading => 'Getting the forecast…';

  @override
  String get failedUnreachable =>
      'Couldn\'t reach the weather service. Check the connection and try again.';

  @override
  String get failedBusy =>
      'The weather service is taking no more requests from this network for now. Try again in a while.';

  @override
  String get failedBadAnswer =>
      'The weather service sent an answer ZT Weather couldn\'t read. Try again later.';

  @override
  String get tryAgain => 'Try again';

  @override
  String keptUnreachable(String when) {
    return 'No connection to the weather service. This forecast is from $when.';
  }

  @override
  String keptBusy(String when) {
    return 'The weather service is taking no more requests for now. This forecast is from $when.';
  }

  @override
  String keptBadAnswer(String when) {
    return 'Couldn\'t read the newest forecast. This one is from $when.';
  }

  @override
  String updatedAt(String when) {
    return 'Updated $when';
  }

  @override
  String dayAndTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String get nowGone =>
      'The forecast kept on this phone has no hour for right now. Refresh when you have a connection.';

  @override
  String feelsLike(String temperature) {
    return 'Feels like $temperature';
  }

  @override
  String highLow(String high, String low) {
    return 'High $high · Low $low';
  }

  @override
  String skyAndChance(String sky, String percent) {
    return '$sky · $percent';
  }

  @override
  String get sectionHours => 'Next 24 hours';

  @override
  String get sectionDetails => 'Today';

  @override
  String get sectionDays => 'Next days';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get now => 'Now';

  @override
  String get wind => 'Wind';

  @override
  String gusts(String speed) {
    return 'Gusts up to $speed';
  }

  @override
  String get humidity => 'Humidity';

  @override
  String get precipitation => 'Rain and snow';

  @override
  String chanceOf(String percent) {
    return '$percent chance';
  }

  @override
  String get uvIndex => 'UV index';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sunset => 'Sunset';

  @override
  String valueWithUnit(String value, String unit) {
    return '$value $unit';
  }

  @override
  String get unitKmh => 'km/h';

  @override
  String get unitMs => 'm/s';

  @override
  String get unitMph => 'mph';

  @override
  String get unitKnots => 'kn';

  @override
  String get unitMm => 'mm';

  @override
  String get unitInch => 'in';

  @override
  String get windFromN => 'From the north';

  @override
  String get windFromNE => 'From the north-east';

  @override
  String get windFromE => 'From the east';

  @override
  String get windFromSE => 'From the south-east';

  @override
  String get windFromS => 'From the south';

  @override
  String get windFromSW => 'From the south-west';

  @override
  String get windFromW => 'From the west';

  @override
  String get windFromNW => 'From the north-west';

  @override
  String dataBy(String source) {
    return 'Weather data by $source';
  }

  @override
  String get skyClear => 'Clear sky';

  @override
  String get skyMainlyClear => 'Mainly clear';

  @override
  String get skyPartlyCloudy => 'Partly cloudy';

  @override
  String get skyOvercast => 'Overcast';

  @override
  String get skyFog => 'Fog';

  @override
  String get skyRimeFog => 'Freezing fog';

  @override
  String get skyDrizzleLight => 'Light drizzle';

  @override
  String get skyDrizzle => 'Drizzle';

  @override
  String get skyDrizzleDense => 'Heavy drizzle';

  @override
  String get skyFreezingDrizzleLight => 'Light freezing drizzle';

  @override
  String get skyFreezingDrizzleDense => 'Heavy freezing drizzle';

  @override
  String get skyRainLight => 'Light rain';

  @override
  String get skyRain => 'Rain';

  @override
  String get skyRainHeavy => 'Heavy rain';

  @override
  String get skyFreezingRainLight => 'Light freezing rain';

  @override
  String get skyFreezingRainHeavy => 'Heavy freezing rain';

  @override
  String get skySnowLight => 'Light snow';

  @override
  String get skySnow => 'Snow';

  @override
  String get skySnowHeavy => 'Heavy snow';

  @override
  String get skySnowGrains => 'Snow grains';

  @override
  String get skyShowersLight => 'Light showers';

  @override
  String get skyShowers => 'Showers';

  @override
  String get skyShowersViolent => 'Violent showers';

  @override
  String get skySnowShowersLight => 'Light snow showers';

  @override
  String get skySnowShowersHeavy => 'Heavy snow showers';

  @override
  String get skyThunderstorm => 'Thunderstorm';

  @override
  String get skyThunderstormHail => 'Thunderstorm with hail';

  @override
  String get skyThunderstormHeavyHail => 'Thunderstorm with heavy hail';

  @override
  String get skyUnknown => 'No description';

  @override
  String get placesTitle => 'Places';

  @override
  String get searchHint => 'Search for a town';

  @override
  String get searchClear => 'Clear the search';

  @override
  String get searchNote =>
      'What you type goes to the weather service, to find the place. Your location is never used.';

  @override
  String get searchMin => 'Type at least two letters.';

  @override
  String get searchNone => 'No place by that name.';

  @override
  String get searchResults => 'Search results';

  @override
  String get yourPlaces => 'Your places';

  @override
  String get noPlaces => 'No places yet. Search for a town to add it.';

  @override
  String removePlace(String name) {
    return 'Remove $name';
  }

  @override
  String placeRemoved(String name) {
    return '$name was removed';
  }

  @override
  String get undo => 'Undo';

  @override
  String get placeShown => 'On the home screen';

  @override
  String get unitTemperature => 'Temperature';

  @override
  String get unitWind => 'Wind speed';

  @override
  String get unitPrecipitation => 'Rain and snow';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get windKmh => 'Kilometres per hour';

  @override
  String get windMs => 'Metres per second';

  @override
  String get windMph => 'Miles per hour';

  @override
  String get windKnots => 'Knots';

  @override
  String get precipitationMm => 'Millimetres';

  @override
  String get precipitationInch => 'Inches';

  @override
  String get whatSends => 'What ZT Weather sends';

  @override
  String get whatSendsHint =>
      'Everything that leaves this phone, and what stays on it';

  @override
  String get sendsIntro =>
      'ZT Weather has no account, shows no ads and never asks for your location. It uses the internet only while it is open, and only for what is listed here.';

  @override
  String get sendsForecastTitle => 'The forecast';

  @override
  String sendsForecast(String source) {
    return 'When you open the app or refresh, it asks $source for the forecast of the place on screen. The request carries that place, rounded to about a kilometre, and nothing about you or this phone. Your units are not sent either: every request asks for the same thing. A forecast less than 30 minutes old is not asked for again.';
  }

  @override
  String get sendsSearchTitle => 'The place search';

  @override
  String sendsSearch(String source) {
    return 'While you search for a place, the letters you typed and the language of the app go to $source, which answers with the places that match.';
  }

  @override
  String get sendsAddressTitle => 'Your internet address';

  @override
  String sendsAddress(String source) {
    return 'Like every server, $source sees the internet address a request comes from, and that can show roughly where your connection is. $source says it deletes its logs after 90 days and shares them with no one. A VPN hides the address, if you use one.';
  }

  @override
  String get sendsStaysTitle => 'What stays on this phone';

  @override
  String get sendsStays =>
      'Your list of places, your units and the last forecast of each place. They are kept in the protected storage of this phone, and the app sends them nowhere.';

  @override
  String get sendsUpdates =>
      'Apart from the weather: when Settings is opened, the app asks GitHub whether a newer version of ZT Weather is out. \"Check for updates\" in Settings switches that off.';

  @override
  String sendsCredit(String source) {
    return 'Weather data by $source, under the CC BY 4.0 licence. The place search uses GeoNames.';
  }
}
