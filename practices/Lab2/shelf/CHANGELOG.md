# Changelog

## 1.1.1+4 - 2026-12-19

- Removed the Reading insights feature and its tests; the app keeps the catalogue, CRUD shelf, auth/401 gate, secure token, settings, profile photo and About.
- Kept direct `MaterialPageRoute` navigation across the remaining screens.
- Updated the README and verification notes for the 32-test build.

## 1.1.0+3 - 2026-12-01

- Added the Reading insights feature: shelf entries are joined with the cached Open Library catalogue into totals, progress and a responsive book list.
- A 401 now clears the token and returns the app to the login gate.
- Added API mapping, auth, auth-gate and insights tests; the suite now has 45 tests.
- Fixed the hosted collection listing: the app keeps a local index of server IDs and fetches each shelf entry by ID because the service's list endpoint omits created objects.
- Refactored screens so every `build()` is under 60 lines and removed non-null assertions.
- Added the final proposal, team notes, decisions, API examples and release checklist.

## 1.0.0+2 - 2026-12-01

- Final-project baseline: the complete Lab 2 Shelf app.
- Open Library catalogue with search, cache and a 600 px grid.
- CRUD shelf with create, edit, delete and a dirty-form guard.
- Login gate, secure token, settings, profile photo, About and 17 tests.
- Signed arm64 release built with split ABI, obfuscation and archived symbols.

## 0.9.0+1 - 2026-11-24

- Initial `Shelf` application structure: login, catalogue, detail and architecture layers.
