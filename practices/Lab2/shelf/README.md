# Shelf - a reading tracker with insights

A KBTU student searches Open Library for a book and keeps a personal shelf of what they want to read, are reading, and have read. The final feature turns that shelf into one reading-progress dashboard.

| ![catalogue](docs/screenshot_catalogue.png) | ![shelf](docs/screenshot_shelf.png) |
|---|---|
| Open Library search with a stale-cache banner | The CRUD shelf with status, pages and target date |
| ![insights](docs/screenshot_insights.png) | ![about](docs/screenshot_about_release.png) |
| Reading insights joined with cached catalogue books | Release About screen: version, mode, environment and hosts |

## Run it

```bash
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json
```

Release history: [v1.1.0](https://github.com/Dauserr/flutter-2026-serikbayev-daulet/releases/tag/v1.1.0), [v1.0.0](https://github.com/Dauserr/flutter-2026-serikbayev-daulet/releases/tag/v1.0.0).

Demo recording: [`docs/demo.mp4`](docs/demo.mp4). API examples: [`docs/api.md`](docs/api.md).

## Architecture (five lines)

- `features/<name>/` - screen, ChangeNotifier, repository and feature widgets.
- `core/api/` - one `ApiClient` per host, `Uri.https`, 10 s timeout, sealed `ApiException`, debug-only request log.
- Repositories behind interfaces; `FakeBookRepository`, `FakeShelfRepository` and `FakeInsightsRepository` run the whole app with `USE_FAKES=true`.
- Storage: secure token, `shared_preferences` settings and the shelf's server-ID index, `books.json` catalogue cache and `avatar.jpg` in Documents.
- `ReadingInsights` joins shelf entries with cached catalogue books; a 401 clears the token and returns to login.

## Features and screens

| Feature | Screens | What it does |
|---|---|---|
| Catalogue | Catalogue, Book detail | Open Library search, cache, links, add to shelf |
| Shelf | My shelf, Shelf form | CRUD, filter, delete confirmation, dirty-form guard |
| Insights | Reading insights | Totals, progress, average rating, joined book cards |
| Auth and settings | Login, Settings, Profile photo, About | Token gate, dark mode, avatar, licences |

## Tests

`flutter test` runs **45 tests** offline and in under 15 seconds: models, API mappings, repositories, cache fallback, the insights join, auth, the auth gate and widget tests for every list.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Catalogue | Daulet Serikbayev | self-review |
| Shelf | Daulet Serikbayev | self-review |
| Insights | Daulet Serikbayev | self-review |
| Auth, settings, profile, about | Daulet Serikbayev | self-review |
| Core, tests, release | Daulet Serikbayev | self-review |

The submission is solo; the pair workflow is not simulated. See [TEAM.md](TEAM.md) and [PROPOSAL.md](PROPOSAL.md).

## Decisions

See [docs/decisions.md](docs/decisions.md) for 15 decisions with the owner and the rejected alternative.

## Final-project checklist

- [x] Three full features (catalogue, shelf, insights) plus supporting auth/settings screens.
- [x] Nine reachable screens and a sensible first-launch login path.
- [x] Auth gate: token in secure storage, auto sign-in, sign out, 401 returns to login.
- [x] Search-as-you-type against Open Library with a 450 ms debounce.
- [x] Insights joins the shelf with cached catalogue books in a model with tests.
- [x] Catalogue grid and insights cards change layout at 600 px; dark mode; large-font widget tests.
- [x] Destructive actions ask; in-flight buttons are disabled; both lists show four states; forms validate.
- [x] Real Open Library API and real CRUD on `api.restful-api.dev`; base URLs in `TEAM.md`.
- [x] Catalogue cache with stale banner; honest shelf offline view with Retry.
- [x] Exhaustive `ApiException` messages; 401 goes to login; 404, 5xx, no connection and bad response are distinct.
- [x] `USE_FAKES=true` runs the whole app with deterministic fakes.
- [x] 45 tests, including widget tests per feature and the auth gate.
- [x] `flutter analyze` 0, `dart format .` clean, layer check empty, no `print()`, no non-null assertions, no `build()` over 60 lines.
- [x] `docs/decisions.md` with 15 decisions.
- [x] Two GitHub Releases, `v1.0.0` and `v1.1.0`, each with the signed arm64 APK.
- [x] Own applicationId, icon, splash and name; signed release with obfuscation and archived symbols.

## Fourteen-box pre-release checklist

1. [x] `applicationId` is `kz.serikbayev.shelf`.
2. [x] Version is `1.1.0+3` and the version was bumped after `v1.0.0`.
3. [x] Release APK is signed with the upload key.
4. [x] Release is built with `--split-per-abi`.
5. [x] Release is built with `--obfuscate --split-debug-info`; symbols are archived in `releases/1.1.0+3/`.
6. [x] `key.properties` and `*.jks` are ignored and absent from history.
7. [x] `USE_FAKES=true` demo build works without network.
8. [x] Real API build works against Open Library and `api.restful-api.dev`.
9. [x] `flutter analyze`, `dart format .`, `flutter test` and `tool/check_layers.sh` pass.
10. [x] Catalogue cache and stale banner verified offline.
11. [x] Auth gate, secure token and sign out verified.
12. [x] Shelf create, edit and delete verified with confirmation.
13. [x] About shows version `1.1.0 (3)`, release mode, `prod`, both hosts.
14. [x] GitHub Releases `v1.0.0` and `v1.1.0` carry the signed APK.

The release was installed from the APK on the Android emulator and smoke-tested over the network. A physical-phone install remains an external check because no phone was attached to this machine.

## Quality checklist

```text
$ flutter analyze
No issues found!

$ dart format .
(no diff)

$ flutter test
45 tests passed

$ bash tool/check_layers.sh
(no output)
```
