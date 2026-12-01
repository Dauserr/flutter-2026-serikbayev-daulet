# API examples

The requests below are the ones the repositories use. They can be replayed in Postman or with `curl`; the app never talks to a server SDK.

## Catalogue - Open Library

```bash
curl "https://openlibrary.org/search.json?q=flutter&limit=30"
```

```json
{
  "numFound": 1095,
  "docs": [
    {
      "key": "/works/OL28961766W",
      "title": "Flutter Apprentice",
      "author_name": ["raywenderlich Tutorial Team", "Mike Katz"],
      "author_key": ["OL8010072A", "OL7498034A"],
      "cover_i": 14780498,
      "first_publish_year": 2021,
      "edition_count": 4,
      "ebook_access": "no_ebook",
      "language": ["eng"]
    }
  ]
}
```

```bash
curl "https://openlibrary.org/works/OL28961766W.json"
```

The work response contains nested `authors[].author.key`; the catalogue model uses the search result for the list and the work key for the detail link.

## Collection - restful-api.dev

```bash
curl "https://api.restful-api.dev/objects"
curl "https://api.restful-api.dev/objects/{id}"
```

```bash
curl -X POST "https://api.restful-api.dev/objects" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Flutter in Action",
    "data": {
      "bookKey": "/works/OL1W",
      "title": "Flutter in Action",
      "authors": "Eric Windmill",
      "status": "reading",
      "rating": 4,
      "pagesRead": 120,
      "notes": "Chapter 3",
      "targetDate": "2026-12-01T00:00:00.000",
      "finished": false
    }
  }'
```

```json
{
  "id": "ff808181a2289a8e01a231fc3b68419e",
  "name": "Flutter in Action",
  "createdAt": 1795534113897,
  "data": {
    "bookKey": "/works/OL1W",
    "title": "Flutter in Action",
    "authors": "Eric Windmill",
    "status": "reading",
    "rating": 4,
    "pagesRead": 120,
    "notes": "Chapter 3",
    "targetDate": "2026-12-01T00:00:00.000",
    "finished": false
  }
}
```

```bash
curl -X PUT "https://api.restful-api.dev/objects/{id}" \
  -H "Content-Type: application/json" \
  -d '{"name":"Flutter in Action","data":{"status":"read","pagesRead":320}}'

curl -X DELETE "https://api.restful-api.dev/objects/{id}"
```

`POST` returns `200`/`201`; `PUT` returns `200`; `DELETE` returns `200` with a message. The repository also accepts `204` for update and delete.

The hosted service's `GET /objects` currently returns only its 13 seed objects and omits objects created by the app. The app therefore stores only the created server IDs in `shared_preferences`, and `getAll` fetches every ID with `GET /objects/{id}`. The data itself is still read from the server; the local list is an index, not a copy of the shelf.
