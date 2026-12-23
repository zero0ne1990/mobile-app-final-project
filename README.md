# mobile-app-final-project

This is my final mobile application project in the mobile application subject. I did my best. It wasn't much, but I didn't have enough time for it, so this is my final result. Hope you like it.

The idea, simply, is that instead of interrupting your time while watching reels and playing Subway Surfers on your phone to check your plants, you can just check your plants (if they need water) directly from your phone according to the weather around you. You can add and delete plants (Fern, Herb or Cactus), open one to see its details, and mark it as watered. Each plant shows a WATER or WAIT badge. Plants are saved in a local Hive database (hive_ce_flutter), and the day's highest temperature comes from the Open-Meteo forecast API, which needs no API key. If the device location isn't available, the app uses Baghdad's weather. To run it, install Flutter (Dart 3.13.5 or newer), clone the repository, open the project folder and run the commands below. An internet connection is needed for the weather.

flutter pub get flutter run -d edge

I don't hide that I used AI to help me build it, and I'm ashamed of that, but that's what I could do in the amount of time I had.
