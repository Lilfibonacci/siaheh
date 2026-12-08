<div align="center">
  <img src="assets/icons/app_logo.png" alt="Siaheh" width="128" />
  <h1>Siaheh | سیاهه</h1>
  <p>
    <strong>100% offline smart personal finance, monthly budgets &amp; bank account tracker powered by Iranian bank SMS parsing</strong>
  </p>
  <p>
    <em>Modern Liquid Glass UI • Full Jalali (Shamsi) calendar support • Zero internet permission, zero servers</em>
  </p>
  <p>
    <a href="README.md">فارسی</a> | <strong>English</strong>
  </p>
</div>

---

## Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center"><strong>Home (Dark Mode)</strong></td>
      <td align="center"><strong>Home (Light Mode)</strong></td>
      <td align="center"><strong>Monthly Budgets &amp; 80% Alerts</strong></td>
    </tr>
    <tr>
      <td><img src="docs/screenshots/home_dark.png" alt="Home screen - Dark mode" width="230" /></td>
      <td><img src="docs/screenshots/home_light.png" alt="Home screen - Light mode" width="230" /></td>
      <td><img src="docs/screenshots/budget_dark.png" alt="Monthly budget bar chart with 80% alerts" width="230" /></td>
    </tr>
    <tr>
      <td align="center"><strong>Transactions &amp; Manual Entry</strong></td>
      <td align="center"><strong>Settings, Privacy &amp; Security</strong></td>
      <td align="center"><strong>Bank SMS Inbox</strong></td>
    </tr>
    <tr>
      <td><img src="docs/screenshots/transactions_dark.png" alt="Transactions screen" width="230" /></td>
      <td><img src="docs/screenshots/settings_dark.png" alt="Settings &amp; Privacy screen" width="230" /></td>
      <td><img src="docs/screenshots/messages_dark.png" alt="Bank SMS messages screen" width="230" /></td>
    </tr>
  </table>
</div>

---

## Key Features

- **100% Offline & Zero Internet Permission:** All SMS parsing, balance tracking, categorization, budgeting, and local storage run exclusively on-device. The Android manifest declares zero `INTERNET` permission and strips unneeded plugin permissions (such as coarse location).
- **Automatic Iranian Bank & Account Detection:** Recognizes major Iranian banks and neo-banks (Melli, Mellat, BluBank, Saman, Pasargad, Tejarat, Saderat, Refah, Shahr, Sepah, Keshavarzi, Maskan, etc.) while accurately filtering out ads and telecom operators, displayed as aligned dual-column Liquid Glass account cards.
- **Monthly Category & Overall Budgets with 80% / 100% Alerts:**
  - Set recurring Jalali monthly limits per category (including creating custom categories directly from the budget sheet) plus an optional **overall monthly spending cap**.
  - Track usage on a **percentage `BarChart` (`fl_chart`)** with a dashed 80% warning threshold, color-coded bars (emerald `< 80%`, amber `80–99%`, crimson `≥ 100%`), Liquid Glass warning banners, and one-tap drill-down into matching transactions.
- **Manual Expense & Income Entry:** Record cash (`نقدی / دستی`) or account-linked expenses and income directly from the Transactions tab—without altering SMS bank balances—using Today, Yesterday, or an inline Jalali calendar date picker.
- **Biometric / Device-PIN App Lock & Global Privacy Mode:**
  - Lock access automatically with fingerprint, face unlock, or device PIN (`local_auth`) on launch and when returning from the background.
  - Persistent **Privacy Mode** masks all balances, card amounts, charts, and transaction totals app-wide (`••••`) with one tap.
- **Smart Expense Categorization + OTP Correlation:**
  - Automatically identifies Iranian merchants and services (Snapp, Tapsi, Digikala, Irancell, MCI, cafés, etc.) from transaction SMS text or correlated dynamic password (`رمز پویا` / OTP) messages within a matching time window.
  - Create custom categories with custom icons/colors across every picker, edit transactions in a bounded Liquid Glass sheet, and learn merchant rules for future similar transactions.
- **Automatic Internal Transfer Detection:** Pairs debits and credits across the user's own accounts (including Shaparak transfer fees) so internal transfers do not inflate monthly income or expense totals.
- **Interactive Donut Chart & Unified Jalali Filtering:** Explore spending breakdowns across any Jalali month or year alongside bounded Liquid Glass filter sheets (Jalali periods, transaction type, bank/cash source, and category).
- **Installments, Cheques & Safe-to-Spend:**
  - Record single or multi-month Jalali installment schedules (with automatic month-length clamping for Esfand) and cheques with payee and cheque numbers.
  - Schedule 100% offline local reminders via Android `AlarmManager` (auto-rescheduled on reboot), auto-match payments against bank SMS transactions, and compute **Safe-to-Spend (`پول آزاد قابل خرج`)** plus daily allowance in the home balance card.
- **Month-over-Month Comparison & 6/12-Month Trends:** Compare any two Jalali months side by side, explore 6- or 12-month income vs. expense `BarChart` trends, inspect per-category deltas with drill-down, and read deterministic offline insights.
- **Android Home Screen Widget & Quick-Add Overlay:** Theme- and Privacy-Mode-synchronized Android `AppWidgetProvider` displaying balance, monthly expenses, and Safe-to-Spend, paired with a translucent Quick-Add cash expense overlay without opening the main app.
- **Streamlined 3-Tab Liquid Glass UI:** Clean bottom navigation (**Home**, **Transactions**, **Settings**) with lag-free 3-way Theme selection (**System / Light / Dark**) and sub-pages for **Installments & Cheques**, **Monthly Comparison**, **Bank SMS Messages**, and **SMS Senders** inside Settings.

---

## Download & Install

Download the APK matching your device ABI from [**Releases**](https://github.com/Lilfibonacci/siaheh/releases):

| File | Target Devices | Approx. Size |
| --- | --- | --- |
| `app-arm64-v8a-release.apk` | Most modern 64-bit Android phones | ~21 MB |
| `app-armeabi-v7a-release.apk` | Older 32-bit Android phones | ~19 MB |
| `app-x86_64-release.apk` | Emulators and x86_64 devices | ~23 MB |

---

## Architecture & Tech Stack

The project strictly enforces **Clean Architecture** boundaries across every layer:

```text
lib/
├── core/            # Dependency injection (di), failures (error), routing (router), themes, and shared utilities
├── domain/          # Pure Dart with zero Flutter or Data dependencies:
│   ├── entities/    # Immutable domain entities (transactions, bank SMS, senders, budgets, obligations, widget snapshot, Jalali filter, categories)
│   ├── repositories/# Abstract repository contracts (SMS, Budget, Obligation, HomeWidget, Security, Theme)
│   └── usecases/    # Base UseCase contracts (usecase.dart) + finance, budget, obligation, widget, security & theme use cases
├── data/            # Data layer:
│   ├── datasources/ # Local (Hive), Android SMS inbox, reminder scheduler, home widget bridge & biometric datasource interfaces & impls
│   ├── dtos/        # Persistence & platform Data Transfer Objects
│   ├── mappers/     # DTO <-> Entity mappers
│   ├── parsers/     # SMS normalization, bank detection, generic/specific parsers, OTP correlation
│   └── repositories/# Repository implementations
└── presentation/    # Presentation layer:
    ├── bloc/        # Standard event-driven BLoCs (FinanceBloc, BudgetBloc, ObligationBloc, HomeWidgetBloc, SecurityBloc, ThemeBloc)
    ├── screens/     # Core 3-tab dashboard (Home, Transactions, Settings) + Obligations, Comparison, Senders & Messages sub-pages
    └── widgets/     # Reusable Liquid Glass widgets, charts & bounded bottom sheets
```

- **Flutter & Dart** (`sdk: ^3.13.5`)
- **State Management:** `flutter_bloc` (standard `Bloc<Event, State>`) + `equatable`
- **Local Storage:** `hive_ce` / `hive_ce_flutter` (`transactions`, `bank_messages`, `senders`, `custom_categories`, `category_rules`, `category_budgets`, `financial_obligations`, `sync_meta`)
- **Local Security:** `local_auth` (biometric & device credentials)
- **UI & Charts:** `liquid_glass_widgets`, `fl_chart`, `lottie`
- **Calendar, Routing & DI:** `shamsi_date`, `go_router`, `get_it`
- **High-Performance Android SMS Sync:** Background-threaded Kotlin `MethodChannel` + batch parsing inside Dart `Isolate`s

---

## Build & Run

```bash
# Install dependencies
flutter pub get

# Run static analysis and full unit/widget test suite
flutter analyze && flutter test

# Regenerate README screenshots using golden_screenshot
flutter test --update-goldens test/screenshots_test.dart

# Build compact split-per-ABI release APKs
flutter build apk --release --split-per-abi
```

---

## Contributing

Contributions are welcome—especially new Iranian bank SMS patterns, merchant keywords, and UI improvements:

1. **Fork** the repository and create a new branch (`git checkout -b feat/your-feature`).
2. Add unit/widget tests under `test/` whenever introducing or modifying a parser, budget rule, or bank pattern.
3. Ensure `flutter analyze` and `flutter test` pass cleanly before opening a PR.
4. Submit a **Pull Request** with a clear summary of your changes.

---

## Credits

- Iranian bank and brand SVG logos are sourced from [**persianlabs/icons**](https://github.com/persianlabs/icons) (MIT License — see [LICENSE-persianlabs-icons.txt](assets/icons/banks/LICENSE-persianlabs-icons.txt)).
- Liquid Glass UI components are built with [`liquid_glass_widgets`](https://pub.dev/packages/liquid_glass_widgets).

---

## License

This project is licensed under the **MIT License**. See [LICENSE](LICENSE) for details.
