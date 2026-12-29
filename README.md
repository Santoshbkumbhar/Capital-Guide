# Capital Guide

Can I afford my goal by the date I have in mind, and what happens if I need some of that money for an emergency?

I built Capital Guide for my B.Tech project to explore that question. It’s a Flutter app for Android that turns a monthly budget into a savings plan in Indian rupees. You can change the deadline, savings or expenses and see how the plan changes.

## Try it with an example

Suppose you want to save ₹2,50,000 for your education in a year. You take home ₹45,000 a month and spend ₹18,000, with no loan payments. You already have ₹20,000 saved for the course and ₹30,000 set aside for emergencies.

With a three-month emergency reserve, the numbers work out like this.

| Calculation | Amount |
| --- | ---: |
| Monthly surplus | ₹27,000 |
| Emergency reserve still needed | ₹24,000 |
| Education savings still needed | ₹2,30,000 |
| Monthly savings for both targets, rounded up | ₹21,167 |
| Monthly surplus left over | ₹5,833 |

Try changing the deadline to five months. The same goal now needs ₹50,800 a month. The app shows the shortfall and how much longer you would need at your current pace.

## How the recommendations work

The app checks cash flow and emergency savings before comparing bank deposits and broad equity index funds. It considers the time available and how much risk you’re comfortable with. The five-year cutoff is a rule I chose for this demo. The calculations assume steady income, no inflation and no investment growth.

The market screen shows the latest available NSE index snapshot with its exchange timestamp. The plan uses NIFTY 50 to illustrate what a daily move would mean for ₹10,000. Quotes may be delayed. A separate 20% decline scenario shows how a loss close to the deadline could affect the goal.

The comparison works without an AI key. An optional AI review can explain the figures after you choose to share them. The [setup notes](DEMO.md) cover the Supabase function, server secrets and data sent. The hosted review still needs verification against a deployed backend.

## Run on Android

Use Flutter 3.47 or newer with Dart 3.14 or newer, Android Studio and an emulator or Android phone. The project was tested with Android Studio’s JDK 25.

```sh
git clone https://github.com/Santoshbkumbhar/Capital-Guide.git
cd Capital-Guide
flutter pub get
flutter run
```

Register once on the device, then sign in with your username and password. Enter your monthly expenses excluding EMIs so the app counts each payment once. Keep emergency savings separate from money already saved for the goal.

This is a student demo. Use sample figures. Each local account stores one goal in app preferences without additional encryption. Clearing app storage removes the accounts and plans. There’s no password recovery or cross-device sync.

## Tests

```sh
flutter test test
flutter test integration_test/flow_test.dart
```

The first command checks the calculations and investment selection rules. The second creates a test account on a connected emulator, saves a plan, signs in again and checks the NSE feed. Use a disposable emulator with internet access.

## Where to start reading

- [Account flow](lib/access.dart)
- [Profile form and savings calculations](lib/planner.dart)
- [Investment comparison](lib/explanation.dart)
- [NSE snapshot](lib/quotes.dart)
- [Optional AI function](supabase/functions/explain-plan/index.ts)
