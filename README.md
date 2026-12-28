# Capital Guide

A Kotlin Android project for tracking personal finances in Indian rupees. All core features work offline.

## Run

Open this directory in Android Studio. Use a full JDK 25 with jlink, Android SDK Platform 37 and an Android 7.0 (API 24) or newer phone or emulator. Sync Gradle, select app and press Run. On Windows you can also run `gradlew.bat assembleDebug`. The APK appears in `app/build/outputs/apk/debug/`.

If Gradle selects a bundled VS Code runtime without jlink, set JAVA_HOME to Android Studio's jbr directory and run in PowerShell

```powershell
.\gradlew.bat --no-daemon "-Porg.gradle.java.installations.auto-detect=false" "-Porg.gradle.java.installations.paths=$env:JAVA_HOME" assembleDebug
```

## Demo walkthrough

1. Choose **Explore demo** to see a sample salary, expenses and budget. This shared sample profile retains edits locally.
2. Add an expense under Home. Review the updated budget and the category bars under Reports. Change months with the arrows.
3. Tap a transaction under Activity and confirm deletion to remove it.
4. Compare SIP projections and monthly loan payments under Tools. Learn explains investment concepts and links to [SEBI](https://investor.sebi.gov.in/) for further reading.
5. Sign out and create a local account to start with an empty ledger. Use 3–24 letters, numbers or underscores and a password of 8–128 characters.

## Design and limits

MainActivity renders the screens and stores each profile's monthly entries and budget in app-private SharedPreferences. Amounts are stored as integer paise. Monthly balance equals that month's income less expenses, without prior balances. Finance.kt handles validation and calculations. Annual percentages are divided by 1200 for monthly rates. SIP assumes beginning-of-month deposits. EMI assumes end-of-month payments. Results are illustrations, with no taxes or fees.

This student prototype uses salted PBKDF2 password hashes. Ledger data has no additional application-level encryption. Use sample data for demonstrations. No cloud sync, password recovery, bank connection or Firebase setup is included. Clearing storage or uninstalling removes records.

## Tests

Use a disposable emulator for connected tests, which may uninstall the app. Run `gradlew.bat testDebugUnitTest connectedDebugAndroidTest lintDebug`. Unit tests cover money validation and calculators. Device tests cover the demo and the account workflow.
