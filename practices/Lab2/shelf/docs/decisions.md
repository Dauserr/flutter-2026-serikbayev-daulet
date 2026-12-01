# Decisions

One line per decision, the owner, and the alternative that was rejected.

1. Catalogue data comes from Open Library search, not a local list - Daulet; rejected: a bundled JSON catalogue with local filtering.
2. The shelf is remote CRUD on `api.restful-api.dev`; because its list endpoint omits created objects, the app keeps only a local index of server IDs and fetches every entry by ID - Daulet; rejected: a local copy of the shelf data.
3. The final feature is `features/insights`, not a second app - Daulet; rejected: a new project that would discard the approved Lab 2 scope.
4. Insights joins shelf entries with the cached `Book` by `bookKey` in `ReadingInsights` - Daulet; rejected: a second network request per shelf row in `build()`.
5. `BookCache` stores the last good catalogue search and falls back to the shelf snapshot for a missing book; the shelf is never cached - Daulet; rejected: caching user-owned server data and showing a false offline success.
6. Two `ApiClient`s share one `SecureStore` but keep separate hosts; the collection client opts out of the app Bearer token because the public mock rejects unknown tokens - Daulet; rejected: sending the fake token to both hosts and turning every save into a 401.
7. A 401 calls `AuthModel.expire()` through the `ApiClient` callback and returns to login - Daulet; rejected: showing "Session expired" while leaving the user inside the app.
8. Search is a debounced server query, not a full-list download - Daulet; rejected: fetching everything and filtering locally.
9. The login flow is fake and deterministic; the token is still stored in secure storage - Daulet; rejected: adding a third auth backend outside the course.
10. Settings are read before `runApp`, so the first frame has the right theme - Daulet; rejected: loading preferences after the first build.
11. The shelf form uses `PopScope` and asks only when dirty - Daulet; rejected: blocking every back gesture or silently discarding edits.
12. Delete asks with `showDialog<bool>` and the list reloads from the server - Daulet; rejected: optimistic removal without confirmation.
13. The profile photo is copied to Documents and its path is stored in prefs - Daulet; rejected: keeping a temporary path that disappears on restart.
14. Catalogue and insights switch to adaptive layouts at 600 px - Daulet; rejected: one fixed phone layout.
15. `v1.0.0` is the Lab 2 baseline and `v1.1.0` is the final build - Daulet; rejected: a single release with no visible milestone.
