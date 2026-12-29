# Capital Guide | Flutter Android demo

Run flutter pub get and flutter run from the directory containing pubspec.yaml. The Android build uses Gradle 9.6 and Android Studio's full JDK 25.

First use opens Create account. Choose a username with 3–24 letters, digits or underscores and a password with 8–128 characters. Register once and sign in. Use sample amounts in whole INR. A profile stores one goal per local account. Sign out and sign in to resume. Data stays in app preferences, without extra ledger encryption. Uninstalling or clearing storage removes accounts. There is no local password recovery.

The plan uses take-home income less non-EMI expenses and EMIs, subtracts existing savings from each target, and funds the emergency gap first. It assumes no investment growth or inflation. The risk commentary is educational. The offline finance chat uses predefined rules. Portfolio planning is an example. Stock prediction and the original sample recommendations are excluded from the active demo.

NSE market retrieves https://www.nseindia.com/api/allIndices on open and refresh. Check the exchange timestamp. This feed can be delayed, unavailable or changed. It is not streaming data.

## Investment comparison and AI

The rules prioritise monthly deficits, emergency reserves, already-funded goals and shortfalls before comparing deposit and index fund categories. Five years is a project heuristic. A 20% drop is a hypothetical stress scenario. No return is forecast. The NSE timestamp is displayed with the index. The daily move is used to illustrate variability, not to time a trade.

## Optional AI review for local accounts

1. Create a Supabase project, enable anonymous sign-ins and use the project URL and client anon key. Keep ENABLE_CLOUD off for local sign-in.
2. In Supabase Edge Function Secrets set OPENAI_API_KEY to a funded OpenAI project key. Never put it in Dart, a mobile build, Git or chat. Set OPENAI_MODEL only if overriding the default gpt-5-mini.
3. Deploy supabase/functions/explain-plan with the Supabase CLI using supabase functions deploy explain-plan --project-ref YOUR_PROJECT_REF. The function checks the signed-in user. Configure JWT verification to match the project signing keys. Enable abuse protection, spending limits and rate limits before exposing the service publicly.
4. Build with flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_CLIENT_ANON_KEY
5. Sign in locally, create a plan and choose Send and compare with AI. An anonymous Supabase session is created on demand. Numeric financial inputs, risk and the displayed NIFTY 50 snapshot are sent. No password, username or goal label is included. Snapshot data comes from the client and is not independently verified by the server. Without a quote the model must disclose that market data is unavailable.

Tests: flutter test test and flutter test integration_test/flow_test.dart on a disposable Android emulator with internet access. The hosted AI response requires separate verification after deployment.

References: https://investor.sebi.gov.in/understanding_Tracking_error.html and https://www.dicgc.org.in/FAQs
