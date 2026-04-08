# StreamDB — Movie Streaming Platform UI

## Setup (3 steps)

### 1. Install dependencies
```bash
npm install
```

### 2. Configure your MySQL credentials
Open `server.js` and edit lines 10–15:
```js
const pool = mysql.createPool({
  host:     'localhost',   // your MySQL host
  user:     'root',        // your MySQL user
  password: '',            // your MySQL password
  database: 'MovieStreamingDB',
});
```
Or use environment variables:
```bash
DB_HOST=localhost DB_USER=root DB_PASS=yourpassword node server.js
```

### 3. Start the server
```bash
npm start
```
Open → http://localhost:3000

## Requirements
- Node.js 16+
- MySQL 8.0 with MovieStreamingDB imported
- Run `movie_streaming.sql` first if you haven't already:
  ```bash
  mysql -u root -p < movie_streaming.sql
  ```

## What's included
- `server.js`       — Express REST API (all endpoints)
- `public/index.html` — Full frontend (5 pages, modals, charts)

## API Endpoints
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/health | DB connection check |
| GET | /api/stats | Dashboard numbers |
| GET | /api/movies | All movies (filter: genre, search, sort) |
| GET | /api/movies/:id | Single movie + cast + reviews |
| GET | /api/genres | All genres |
| GET | /api/users | All users with plan info |
| GET | /api/users/:id | Single user + history + watchlist |
| GET | /api/subscriptions | All subscriptions |
| GET | /api/subscriptions/plans | All plans |
| GET | /api/analytics/* | ratings, genres, plans, revenue, countries, watchstats |
| GET | /api/reviews/recent | Latest 15 reviews |
