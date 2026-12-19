# Shelf - a reading tracker

A KBTU student searches Open Library for a book and keeps a personal shelf of what they want to read, are reading, and have read.

| ![catalogue](docs/screenshot_catalogue.png) | ![shelf](docs/screenshot_shelf.png) |
|---|---|
| Open Library search with a stale-cache banner | The CRUD shelf with status, pages and target date |
| ![detail](docs/screenshot_detail.png) | ![about](docs/screenshot_about_release.png) |
| Book details from the selected catalogue result | Release About screen: version, mode, environment and hosts |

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

Release history: [v1.1.1](https://github.com/Dauserr/flutter-2026-serikbayev-daulet/releases/tag/v1.1.1), [v1.1.0](https://github.com/Dauserr/flutter-2026-serikbayev-daulet/releases/tag/v1.1.0), [v1.0.0](https://github.com/Dauserr/flutter-2026-serikbayev-daulet/releases/tag/v1.0.0).

API examples: [`docs/api.md`](docs/api.md).

## Architecture (five lines)

- `features/<name>/` - screen, ChangeNotifier, repository and feature widgets.
- `core/api/` - one `ApiClient` per host, `Uri.https`, 10 s timeout, sealed `ApiException`, debug-only request log.
- Repositories behind interfaces; `FakeBookRepository` and `FakeShelfRepository` run the whole app with `USE_FAKES=true`.
- Storage: secure token, `shared_preferences` settings and the shelf's server-ID index, `books.json` catalogue cache and `avatar.jpg` in Documents.
- A 401 clears the token and returns to login; `HttpShelfRepository` fetches each saved ID through `GET /objects/{id}` and drops 404 IDs from the local index.

## Features and screens

| Feature | Screens | What it does |
|---|---|---|
| Catalogue | Catalogue, Book detail | Open Library search, cache, links, add to shelf |
| Shelf | My shelf, Shelf form | CRUD, filter, delete confirmation, dirty-form guard |
| Auth and settings | Login, Settings, Profile photo, About | Token gate, dark mode, avatar, licences |

## Tests

`flutter test` runs **32 tests** offline: models, API mappings, repositories, cache fallback, auth, the auth gate and widget tests for the catalogue and shelf lists.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Catalogue | Daulet Serikbayev | self-review |
| Shelf | Daulet Serikbayev | self-review |
| Auth, settings, profile, about | Daulet Serikbayev | self-review |
| Core, tests, release | Daulet Serikbayev | self-review |

The submission is solo; the pair workflow is not simulated. See [TEAM.md](TEAM.md) and [PROPOSAL.md](PROPOSAL.md).

## Decisions

See [docs/decisions.md](docs/decisions.md) for the decisions with the owner and the rejected alternative.

## Final-project checklist

- [x] Two full features (catalogue, shelf) plus supporting auth/settings screens.
- [x] Eight reachable screens and a sensible first-launch login path.
- [x] Auth gate: token in secure storage, auto sign-in, sign out, 401 returns to login.
- [x] Search-as-you-type against Open Library with a 450 ms debounce.
- [x] Catalogue grid changes layout at 600 px; dark mode.
- [x] Destructive actions ask; in-flight buttons are disabled; both lists show four states; forms validate.
- [x] Real Open Library API and real CRUD on `api.restful-api.dev`; base URLs in `TEAM.md`.
- [x] Catalogue cache with stale banner; honest shelf offline view with Retry.
- [x] Exhaustive `ApiException` messages; 401 goes to login; 404, 5xx, no connection and bad response are distinct.
- [x] `USE_FAKES=true` runs the whole app with deterministic fakes.
- [x] 32 tests, including widget tests for the catalogue and shelf lists and the auth gate.
- [x] `flutter analyze` 0, `dart format .` clean, layer check empty, no `print()`, no non-null assertions, no `build()` over 60 lines.
- [x] `docs/decisions.md` with owner and rejected alternative.
- [x] GitHub Releases `v1.0.0`, `v1.1.0` and `v1.1.1` carry signed arm64 APKs.
- [x] Own applicationId, icon, splash and name; signed release with obfuscation and archived symbols.

## Fourteen-box pre-release checklist

1. [x] `applicationId` is `kz.serikbayev.shelf`.
2. [x] Version is `1.1.1+4` and the version was bumped after `v1.1.0`.
3. [x] Release APK is signed with the upload key.
4. [x] Release is built with `--split-per-abi`.
5. [x] Release is built with `--obfuscate --split-debug-info`; symbols are archived in `releases/1.1.1+4/`.
6. [x] `key.properties` and `*.jks` are ignored and absent from history.
7. [x] `USE_FAKES=true` demo build works without network.
8. [x] Real API build works against Open Library and `api.restful-api.dev`.
9. [x] `flutter analyze`, `dart format .`, `flutter test` and `tool/check_layers.sh` pass.
10. [x] Catalogue cache and stale banner verified offline.
11. [x] Auth gate, secure token and sign out verified.
12. [x] Shelf create, edit and delete verified with confirmation.
13. [x] About shows version `1.1.1`, release mode, `prod` and both hosts.
14. [x] GitHub Releases `v1.0.0`, `v1.1.0` and `v1.1.1` carry the signed arm64 APK.

The release APK was built locally; installing it on an emulator or physical phone is an external check for this build.

## Quality checklist

```text
$ flutter analyze
No issues found!

$ dart format .
(no diff)

$ flutter test
32 tests passed

$ bash tool/check_layers.sh
(no output)
```
