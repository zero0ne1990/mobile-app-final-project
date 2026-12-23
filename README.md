# Plant Shelf

A Flutter app that tells you which of your plants need water today.

## Features
- Shelf of plants in a grid, each marked WATER or WAIT
- Today's temperature for your location
- Plant details: last watered date and watering interval
- Add, water and delete plants; data stays after closing the app

## Database
Hive, a local NoSQL database, through the `hive_ce_flutter` package. One box,
`plants`; each record holds `name`, `type`, `lastWatered`. It works on web
(IndexedDB) and Android. Code: `lib/database/plant_database.dart`.

## API
[Open-Meteo](https://open-meteo.com/) forecast API (no API key). The app sends
latitude and longitude and reads today's maximum temperature from the JSON
response. If location is unavailable, Baghdad coordinates are used.
Code: `lib/services/weather_service.dart`.

## OOP
- Abstraction: `Plant` is an abstract class
- Inheritance: `Fern`, `Herb`, `Cactus` extend `Plant`
- Polymorphism: each type has its own `daysBetweenWatering`
- Encapsulation: `_lastWatered` is private and changes only through `water()`

The watering intervals are simple example rules, not gardening advice.

## Setup
1. Install Flutter and Android Studio.
2. Run `flutter pub get`.
3. Run in the browser: `flutter run -d edge` (the port is fixed in `web_dev_config.yaml`)
   (or `flutter run` with an Android emulator or phone).

Keep the same web port: the browser stores data per address.
