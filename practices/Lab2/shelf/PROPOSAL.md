# Proposal - Shelf: a reading tracker with insights

Approved as a continuation of Lab 2 in the instructor's chat: the final project is the same Shelf app with one new feature on top, not a second app. This file records that scope.

## The user and the sentence

A KBTU student who reads outside the course searches Open Library for a book and keeps a personal shelf of what they want to read, are reading, and have read. In one sentence: **a KBTU student searches Open Library and turns their personal shelf into one clear reading-progress dashboard.**

## Features

| Feature | Folder | Owner | What it does |
|---|---|---|---|
| Catalogue | `lib/features/catalogue` | Daulet Serikbayev | Open Library search, book detail, offline cache |
| Shelf | `lib/features/shelf` | Daulet Serikbayev | CRUD entries with status, rating, pages, notes and target date |
| Insights | `lib/features/insights` | Daulet Serikbayev | Joins shelf entries with cached catalogue books into reading statistics |
| Auth and settings | `lib/features/auth`, `settings`, `profile`, `about` | Daulet Serikbayev | Login gate, token, dark mode, default filter, avatar, About |

## Screens

1. **Login** - email and password validation, disabled button in flight, token in secure storage.
2. **Catalogue** - Open Library search with debounce, four states, stale banner, 600 px grid.
3. **Book detail** - nested authors and facts, Open Library link, add-to-shelf action.
4. **Shelf** - the user's server entries, four states, status filter, edit and delete with confirmation.
5. **Shelf form** - create or edit, validators, status and rating dropdowns, date picker, dirty-form guard.
6. **Reading insights** - total books, finished books, pages, average rating, progress, joined book list; adaptive cards at 600 px.
7. **Settings** - dark mode, default shelf filter, profile photo, sign out.
8. **Profile photo** - gallery or camera behind the permission flow, saved in Documents.
9. **About** - version, build mode, environment, both hosts and licences.

## Data

- **Catalogue:** `https://openlibrary.org/search.json` and `https://openlibrary.org/works/{key}.json`. `Book` has `key`, `title`, nested `authors` (`BookAuthor.name`, nullable `key`), nullable `coverId`, nullable `firstPublishYear`, `editionCount`, `ebookAccess` and `languages`.
- **Collection:** `https://api.restful-api.dev/objects`. `ShelfEntry` has `bookKey`, `title`, `authors`, `status`, nullable `rating`, `pagesRead`, `notes`, `targetDate` and `finished`.
- **Join:** `BookInsight` combines a `ShelfEntry` with the cached `Book` for the same `bookKey`; the cached title, authors and cover win, and the shelf snapshot is the fallback.

## Storage and device

Token in `flutter_secure_storage`; dark mode and the default filter in `shared_preferences`; last good catalogue search in `books.json` under Documents; avatar in `avatar.jpg` under Documents. Device feature: camera and gallery through `image_picker` and `permission_handler`.

## Split

Solo submission. Daulet owns every feature, `core/api`, `core/storage`, tests and release. The pair-only rules (two owners, external PR review, 35 % shortlog split) are recorded as not satisfied in `TEAM.md`, not simulated.

## Risks

- Open Library rate-limits or goes down: the last successful search is cached; `USE_FAKES=true` gives a deterministic defence build.
- The hosted CRUD service is unavailable: the shelf shows the honest error with Retry; the fake shelf repository is used for the offline defence.
- The cache has no book for a shelf entry: insights falls back to the title and authors stored in the entry.
