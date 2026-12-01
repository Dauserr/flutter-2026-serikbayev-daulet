# Team

Solo implementation. The instructor approved the final project as the existing Lab 2 Shelf app with one feature added, so the repository continues from Lab 2 instead of starting a second app. No partner was available; pair-only rules are recorded as not satisfied, not simulated.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue` | Daulet Serikbayev | self-review |
| `lib/features/shelf` | Daulet Serikbayev | self-review |
| `lib/features/insights` | Daulet Serikbayev | self-review |
| `lib/features/auth` | Daulet Serikbayev | self-review |
| `lib/features/settings`, `profile`, `about` | Daulet Serikbayev | self-review |
| `lib/core/api` | Daulet Serikbayev | self-review |
| `lib/core/storage` | Daulet Serikbayev | self-review |
| `test/` | Daulet Serikbayev | self-review |
| Release and docs | Daulet Serikbayev | self-review |

## Workflow

The Lab 2 work was committed directly to `main`. A second GitHub account was not available, so no external pull request review, no `feature/<name>` branch history and no reviewer comments exist. This is a real limitation of the submission, not a workflow that is claimed.

## Contributions

```text
$ git shortlog -sn --all
    44  Dauserr
```

The only contributor is `Dauserr <dauser200606@gmail.com>` (Daulet Serikbayev). The 35 % pair rule cannot be evaluated.

## APIs

| Resource | Base URL | Used by |
|---|---|---|
| Catalogue | `https://openlibrary.org` | `HttpBookRepository` |
| Collection | `https://api.restful-api.dev` | `HttpShelfRepository` |

Catalogue calls: `GET /search.json?q=<query>&limit=30` and `GET /works/{key}.json` through the search result keys. Collection calls: `GET /objects`, `GET /objects/{id}`, `POST /objects`, `PUT /objects/{id}`, `DELETE /objects/{id}`.

## Decisions

- Keep one `ApiClient` per host; the collection client opts out of the app Bearer token because the public mock rejects unknown tokens - Daulet.
- Cache only the last good catalogue search; the shelf is user-owned server data, and only its server IDs are indexed locally - Daulet.
- Join the shelf with the cached catalogue in `ReadingInsights`, not on the shelf screen - Daulet.
- Add `features/insights` as the final-project feature rather than a second app - Daulet.
- Clear the token and return to login on a 401 through the `ApiClient` callback - Daulet.
- Use the shelf snapshot when the catalogue cache has no book for a `bookKey` - Daulet.
- Keep the login flow fake and deterministic; the course allows a fake auth gate - Daulet.
- Use `PopScope` for a dirty shelf form; Save is an explicit exit - Daulet.
- Use the shared fake repositories for the offline defence build - Daulet.
- Release `v1.0.0` as the Lab 2 baseline and `v1.1.0` as the final build with insights - Daulet.

## Releases

| Tag | Version | Contents |
|---|---|---|
| `v1.0.0` | `1.0.0 (2)` | Lab 2 baseline: catalogue, shelf, auth, settings, 17 tests |
| `v1.1.0` | `1.1.0 (3)` | Adds Reading insights, 401 gate, cleanup, 45 tests |

Both releases carry the signed arm64 APK. The pair PR review remains missing because the submission is solo.
