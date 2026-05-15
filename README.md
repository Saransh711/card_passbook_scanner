# Card & Passbook Scanner

A Flutter application that captures payment cards and bank passbook images, runs on-device text recognition with **Google ML Kit**, and extracts structured fields using **pure Dart parsers** (no third-party parsing libraries). The codebase follows **Clean Architecture** with **Domain–Data–Presentation** layers, **BLoC** for UI state, **GetIt** for dependency injection, and **Dartz** `Either<Failure, T>` for typed error handling.

---

## Architecture

Data flows inward: **Presentation** depends on **Domain** abstractions; **Data** implements those abstractions and calls platform/OCR APIs. The UI never talks to ML Kit or parsers directly.

### Layer flow (high level)

```mermaid
flowchart TB
  subgraph Presentation
    UI[Pages / Widgets]
    BLoC[BLoC]
    UI --> BLoC
  end
  subgraph Domain
    UC[UseCases]
    REPO_I[Repository interfaces]
    ENT[Entities]
    UC --> REPO_I
  end
  subgraph Data
    REPO_IMPL[Repository implementations]
    DS[OCR DataSources]
    PARSER[Parsers]
    REPO_IMPL --> DS
    REPO_IMPL --> PARSER
  end
  BLoC --> UC
  REPO_IMPL -.implements.-> REPO_I
  UC --> REPO_I
```

### Request path: BLoC → UseCase → Repository → DataSource

```mermaid
sequenceDiagram
  participant P as Presentation (BLoC)
  participant U as Domain (UseCase)
  participant R as Data (Repository)
  participant D as Data (OCR DataSource)
  participant M as ML Kit
  P->>U: call()
  U->>R: abstract repository method
  R->>D: extractText(imagePath)
  D->>M: processImage
  M-->>D: recognized text
  D-->>R: raw OCR string
  R->>R: Parser builds entity
  R-->>U: Either Failure or Entity
  U-->>P: Either Failure or Entity
```

---

## Tech stack

| Package | Version (pubspec) | Purpose |
|--------|-------------------|---------|
| `flutter` / `flutter_test` | SDK | UI framework and widget tests |
| Dart SDK | `>=3.3.0 <4.0.0` | Language runtime |
| `flutter_bloc` | `^9.1.1` | Presentation-layer state management |
| `equatable` | `^2.0.5` | Value equality for entities, events, and states |
| `dartz` | `^0.10.1` | `Either` / functional result types for repositories and use cases |
| `get_it` | `^9.2.1` | Service locator; wires data sources, parsers, repositories, use cases, and BLoCs |
| `google_mlkit_text_recognition` | `^0.15.1` | On-device OCR from image files |
| `image_picker` | `^1.0.7` | Pick images from gallery or device camera |
| `logger` | `^2.3.0` | Structured logging utility |
| `injectable` | `^3.0.0` | Declared for codegen-style DI; app uses manual GetIt registration |
| `permission_handler` | `^12.0.1` | Declared for future runtime permission flows |
| `camera` | `^0.12.0+1` | Declared; capture currently uses `image_picker` camera source |
| `cached_network_image` | `^3.3.1` | Declared; not referenced in current `lib/` tree |
| `mockito` | `^5.4.4` | Dev: test doubles (when tests are added) |
| `build_runner` | `^2.4.8` | Dev: code generation tooling |

---

## Getting started

### Prerequisites

- **Flutter 3.x** (stable channel recommended)
- **Dart 3.x** (project constraint: SDK `>=3.3.0`)
- **Android Studio** or **VS Code** with Flutter/Dart extensions
- **Android SDK** and an emulator or physical device for Android runs
- **Xcode** (optional) if you build for iOS locally

### Installation

1. Clone the repository and open the project root (`scanner`).
2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Ensure `configureDependencies()` runs before `runApp` (already wired in `lib/main.dart`).

### Run on Android

1. Connect a device or start an emulator.
2. From the project root:

   ```bash
   flutter run
   ```

3. Use the home screen to open **Card Scanner** or **Passbook Scanner**, then capture or pick an image. ML Kit requires a successful Gradle build and compatible `minSdk` for ML Kit on your `android/` configuration.

### Run tests

```bash
flutter test
```

The repository is structured for unit tests (for example under `test/features/...`). If no tests are present yet, the command may report no tests or pass zero tests until cases are added.

---

## Features

| Feature | Description |
|--------|-------------|
| **Card scanner with masking** | OCR extracts text; parser finds PAN, expiry, and name. The UI shows a **masked PAN** (e.g. last four digits visible); full PAN is kept in `CardDetails.rawNumber` and must not be displayed. |
| **Passbook scanner** | OCR over passbook images; parser extracts IFSC, account-related fields, and holder hints using regex and heuristics tuned for Indian passbook phrasing. |
| **Luhn validation** | Payment card numbers are validated with the **Luhn (mod 10)** algorithm before acceptance; passbook account digit strings can be checked where applicable. |
| **OCR with ML Kit** | `google_mlkit_text_recognition` processes `InputImage` from file paths; blocks are joined into lines for downstream parsing. |

---

## Libraries used (and why)

| Library | Reason |
|--------|--------|
| **flutter_bloc** | Keeps widgets dumb and centralizes async scan/parse transitions (loading, success, error). |
| **equatable** | Stable `props` for BLoC states/events and domain entities. |
| **dartz** | Explicit `Either<Failure, T>` at repository and use case boundaries instead of exceptions leaking upward. |
| **get_it** | Single place (`injection_container.dart`) to register singletons (repos, OCR, parsers) and factories (BLoCs). |
| **google_mlkit_text_recognition** | Reliable on-device OCR without shipping models in app code beyond the plugin. |
| **image_picker** | Fast path to camera/gallery without maintaining a full `camera` preview pipeline for this assignment scope. |
| **logger** | Consistent logging instead of `print()` in shared utilities. |

---

## Assumptions made

- **Indian banking context** for passbooks: IFSC pattern `AAAA0XXXXXX`, common bank code → name map, and English/Hindi-ish label cues for account lines.
- **OCR noise** is corrected with character substitutions (for example `O`→`0`, `I`/`l`→`1`) in parsers; passbook normalisation deliberately avoids some substitutions that would break letter codes (for example not mapping `B`→`8` where IFSC letters matter).
- **Card networks** are inferred from IIN/BIN prefix rules in `CardType.fromNumber` (Visa, Mastercard, Amex, RuPay subset, unknown).
- **Expiry** must not be in the past when parsed (validation lives in parser / domain rules as implemented).
- **Single-user device** usage; no cloud sync or multi-tenant concerns.

---

## What was skipped and why

| Item | Rationale |
|------|-----------|
| **iOS not tested (Android mandatory)** | Reduces platform certification surface for the assignment; ML Kit and permissions differ per platform—Android was the primary target. |
| **No backend** | Per specification: all parsing and OCR are on-device; no API keys or PII transmission. |
| **No external parsing libraries** | Card and passbook extraction use **RegExp and hand-tuned heuristics** so behaviour is auditable and interview-friendly. |
| **Some pubspec packages unused in `lib/`** | `camera`, `permission_handler`, `cached_network_image`, and codegen-only `injectable` usage are optional or reserved; current capture uses `image_picker`. |

---

## Algorithm notes

### Card parser design (`card_parser.dart`)

1. **Normalise OCR**: fix common misreads, strip noise while keeping separators useful for PAN/expiry patterns.
2. **Find PAN candidates**: loose regex for 13–19 digit groups with optional spaces/hyphens.
3. **Select best PAN**: prefer **Luhn-valid** candidates; length heuristics (for example favouring 16-digit valid numbers when multiple matches exist).
4. **Expiry**: multiple patterns (slash, dash, compact `MMYY`) with boundaries to reduce confusion with PAN fragments.
5. **Cardholder name**: line-based heuristics excluding issuer/marketing tokens (`VALID`, `VISA`, etc.).
6. **Output**: `CardDetails` with `maskedNumber` for UI and optional `rawNumber` for non-display use only.

### Passbook parser design (`passbook_parser.dart`)

1. **IFSC**: strict RBI-style regex and optional bank name from the first four letters via a static map.
2. **Account number**: context keywords (`A/C`, `ACCOUNT`, Devanagari hints) plus digit runs; **Luhn** from `luhn_validator.dart` can help score digit-only account candidates where appropriate.
3. **Account holder**: introducer patterns (`NAME`, `ACCOUNT HOLDER`, …) with exclusion lists for institution names and boilerplate.
4. **Normalisation**: aligned with card OCR fixes where safe; **skips** `B`→`8` so four-letter bank codes stay intact.

### Luhn implementation (`luhn_validator.dart`)

- Strip non-digits, enforce **13–19** digit length (ISO/IEC 7812 PAN range for this app).
- Walk digits **right to left**; double every second digit from the right (implementation uses explicit position parity), sum digit roots (subtract 9 when doubled value exceeds 9).
- Valid when **sum % 10 == 0**.

> **Note:** `card_parser.dart` also contains a `isValidCard` helper used during PAN candidate scoring; `passbook_parser.dart` imports the shared `luhn_validator.dart` for account-related checks. Keeping one canonical Luhn in `luhn_validator.dart` is a reasonable follow-up refactor.

---

## Interview discussion points

1. **Why Clean Architecture + BLoC?** Separation makes OCR and parsing **testable without widgets**, and failures map cleanly to UI via `Either` and sealed-style failures.
2. **Security / PCI mindset** | Full PAN is not rendered; masking is a first-class field. Discuss what you would add for production (Keychain, no logging of PAN, screenshot blocking, etc.).
3. **OCR vs parsing** | ML Kit gives **unstructured text**; the product value is in **deterministic parsers**, tunable per locale/bank, without black-box NLP dependencies.
4. **Either over try/catch in UI** | Repositories catch I/O/OCR exceptions and map to domain failures; BLoC **folds** results once.
5. **Trade-offs** | `image_picker` vs `camera` plugin (control vs speed), duplicate Luhn paths (consolidation), and expanding **RuPay / IFSC** maps with real data sources.
6. **Testing strategy** | Golden tests for parser inputs (synthetic OCR dumps), widget tests for BLoC states, and integration tests with fixture images.

---

## Project structure (summary)

- `lib/core/` — DI, errors, theme, strings, logger, base use case.
- `lib/features/card_scanner/` — domain → data → presentation for cards.
- `lib/features/passbook_scanner/` — same for passbooks.
- `lib/shared/widgets/` — reusable buttons, loader, error display, scaffold.

---

*Generated for the **scanner** Flutter module. Update versions from `pubspec.yaml` / `pubspec.lock` when dependencies change.*
