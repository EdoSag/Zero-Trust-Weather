# Zero-Trust Weather

The forecast for the places you pick, with no location tracking and no
account. Part of the [Zero-Trust apps](https://zerotrust.bz). On the device
it is called **ZT Weather**; in stores and on release pages,
**Zero-Trust Weather**.

Most weather apps start by asking where you are, and then keep asking in the
background. This one can't: it has no location permission at all. You search
for a town by name, pick it, and get its weather now, the next 24 hours and
the next 7 days. English and Hebrew, Android 9 and later.

Get the latest signed APK from this repository's
[Releases](https://github.com/EdoSag/Zero-Trust-Weather/releases/latest).
Every Zero-Trust app is signed with the same key, and Android only installs
an update signed with it.

## What it shows

- **Now:** temperature, sky, "feels like", today's high and low.
- **Next 24 hours:** temperature, sky and the chance of rain, hour by hour,
  in the place's own time.
- **Today:** wind with direction and gusts, humidity, rain and snow with
  their chance, UV index, sunrise and sunset.
- **Next days:** sky, chance of rain, high and low for seven days.
- **Places:** up to 30, picked from a search. One is on the home screen.
- **Units:** °C or °F; km/h, m/s, mph or knots; millimetres or inches.

Without a connection it shows the last forecast it got for the place, and
says how old it is.

## What leaves the device

**The forecast.** When the app is opened or refreshed, it asks
[Open-Meteo](https://open-meteo.com) for the forecast of the place on screen.
The request carries the place's coordinates, rounded to two decimals (about
a kilometre), and a fixed list of what to send back. It carries no name and
no id of the place, the phone, the app or the user, no cookie, and none of
the app's settings: the answer is always asked for in metric units and
converted on the phone, so two people asking about the same town send the
same request. A forecast less than 30 minutes old is not asked for again.

**The place search.** While you search, the letters typed so far and the
app's language go to Open-Meteo's place search, after a short pause in the
typing and from two letters on.

**Your internet address.** Like every server, Open-Meteo sees the address a
request comes from, which can show roughly where the connection is.
Open-Meteo says it keeps its logs for 90 days and shares them with no one. A
VPN hides the address.

**The update check.** Like every Zero-Trust app installed from GitHub, the
app asks GitHub whether a newer release is out when Settings is opened.
"Check for updates" in Settings switches that off.

Nothing else, and nothing in the background: the app asks only while it is
open, never on a timer, and a request that fails is not repeated by itself.
The list of places, the units and the last forecast of each place stay in
the phone's protected storage. There is no account, no analytics, no ads and
no crash reporting. The same list is in the app, under Settings → "What ZT
Weather sends".

## The weather source

Open-Meteo needs no account and no key, its server is open source
(AGPL-3.0), and its data is under CC BY 4.0, which asks for a credit. The
app shows "Weather data by Open-Meteo.com" on the home screen.

Two things to know before a public release:

- Open-Meteo's free service is for **non-commercial** use, under 10,000
  requests a day. Its terms count an app as non-commercial when it has no
  subscription and no advertising. For commercial use there is a paid plan
  with a key, or the server can be self-hosted.
- The requests go straight from the phone to Open-Meteo. A relay under the
  suite's own name would hide the phone's address from Open-Meteo, and would
  see it instead.

The app talks to its source only through `WeatherSource`
(`lib/weather/weather_source.dart`). Moving to another source, a paid plan
or a server of the suite's own is one new class and one line in
`lib/app/providers.dart`.

## Not in this version

No "use my location", by design. No home-screen widget, no notifications or
weather alerts, no radar or maps, no air quality, and no Windows or Linux
build yet.

## Layout

| Path | What is there |
|---|---|
| `lib/weather/` | The forecast and place models, the source interface, the Open-Meteo source, weather codes and units. Plain Dart apart from the icons. |
| `lib/app/` | The app on the shared Zero-Trust core (look, languages, settings), and the providers: places, units, the kept forecasts, and the one place the source is asked from. |
| `lib/ui/` | The screens: home, places, settings, and what the app sends. |
| `lib/l10n/` | The words, English and Hebrew. |
| `test/` | Tests for all of the above. They use answers built in the shape Open-Meteo documents, and never the network. |

## Building

Flutter 3.47.9.

```
flutter pub get
flutter analyze
flutter test test/
flutter build apk --release --target-platform android-arm64
```

Every pull request builds the APK with a throwaway key and attaches it to
its checks page. A push to `main` publishes the signed APK as a GitHub
release, which needs the repository's `ANDROID_KEYSTORE_BASE64` and
`ANDROID_KEYSTORE_PASSWORD` secrets. The APK is checked for tracker code
(there must be none) and its permissions against a fixed list: the internet,
and nothing else.

The launcher icons are drawn from the suite's brand mark with
`flutter test tool/launcher_icon_test.dart`.

Work happens on the `Dev` branch. Licensed under the AGPL-3.0.
