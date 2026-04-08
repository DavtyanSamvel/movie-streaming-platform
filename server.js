const express = require('express');
const mysql   = require('mysql2/promise');
const cors    = require('cors');
const path    = require('path');

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// ── EDIT THESE to match your MySQL setup ─────────────────────────────────────
const pool = mysql.createPool({
  host:     process.env.DB_HOST || 'localhost',
  user:     process.env.DB_USER || 'root',
  password: process.env.DB_PASS || 'Arpine2004$',
  database: process.env.DB_NAME || 'MovieStreamingDB',
  waitForConnections: true,
  connectionLimit: 10,
});

const q = async (sql, params = []) => {
  const [rows] = await pool.execute(sql, params);
  return rows;
};

// ── HEALTH ─────────────────────────────────────────────────────────────────
app.get('/api/health', async (_, res) => {
  try { await pool.query('SELECT 1'); res.json({ ok: true }); }
  catch (e) { res.status(500).json({ ok: false, error: e.message }); }
});

// ── DASHBOARD STATS ────────────────────────────────────────────────────────
app.get('/api/stats', async (_, res) => {
  try {
    const [[movies]]  = await pool.query('SELECT COUNT(*) c FROM Movies');
    const [[users]]   = await pool.query('SELECT COUNT(*) c FROM Users');
    const [[revenue]] = await pool.query("SELECT COALESCE(SUM(amount),0) c FROM Payments WHERE status='success'");
    const [[reviews]] = await pool.query('SELECT COUNT(*) c FROM Reviews');
    const [[avgRat]]  = await pool.query('SELECT ROUND(AVG(rating),1) c FROM Reviews');
    res.json({
      movies:    movies.c,
      users:     users.c,
      revenue:   parseFloat(revenue.c).toFixed(2),
      reviews:   reviews.c,
      avgRating: avgRat.c
    });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ── MOVIES ─────────────────────────────────────────────────────────────────
app.get('/api/movies', async (req, res) => {
  try {
    const { genre, search, sort = 'rating' } = req.query;
    const sortMap = { rating: 'm.rating', year: 'm.release_year', title: 'm.title', duration: 'm.duration_min' };
    const sortCol = sortMap[sort] || 'm.rating';

    let sql = `
      SELECT m.movie_id, m.title, m.description, m.release_year,
             m.duration_min, m.rating, m.age_rating, m.country,
             l.language_name,
             GROUP_CONCAT(DISTINCT g.genre_name ORDER BY g.genre_name SEPARATOR ', ') AS genres,
             GROUP_CONCAT(DISTINCT a.full_name  ORDER BY a.full_name  SEPARATOR ', ') AS actors,
             GROUP_CONCAT(DISTINCT d.full_name  SEPARATOR ', ')                        AS directors
      FROM Movies m
      LEFT JOIN Languages l        ON m.language_id    = l.language_id
      LEFT JOIN Movie_Genres mg    ON m.movie_id        = mg.movie_id
      LEFT JOIN Genres g           ON mg.genre_id       = g.genre_id
      LEFT JOIN Movie_Cast mc      ON m.movie_id        = mc.movie_id
      LEFT JOIN Actors a           ON mc.actor_id       = a.actor_id
      LEFT JOIN Movie_Directors md ON m.movie_id        = md.movie_id
      LEFT JOIN Directors d        ON md.director_id    = d.director_id
      WHERE 1=1`;
    const params = [];
    if (genre)  { sql += ' AND g.genre_name = ?';   params.push(genre); }
    if (search) { sql += ' AND m.title LIKE ?';     params.push(`%${search}%`); }
    sql += ` GROUP BY m.movie_id ORDER BY ${sortCol} DESC`;
    res.json(await q(sql, params));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/movies/:id', async (req, res) => {
  try {
    const rows = await q(`
      SELECT m.*, l.language_name,
        GROUP_CONCAT(DISTINCT g.genre_name SEPARATOR ', ')  AS genres,
        GROUP_CONCAT(DISTINCT d.full_name  SEPARATOR ', ')  AS directors,
        GROUP_CONCAT(DISTINCT CONCAT(a.full_name,'|||',COALESCE(mc.role_name,'')) SEPARATOR ';;;') AS cast_raw
      FROM Movies m
      LEFT JOIN Languages l        ON m.language_id    = l.language_id
      LEFT JOIN Movie_Genres mg    ON m.movie_id        = mg.movie_id
      LEFT JOIN Genres g           ON mg.genre_id       = g.genre_id
      LEFT JOIN Movie_Directors md ON m.movie_id        = md.movie_id
      LEFT JOIN Directors d        ON md.director_id    = d.director_id
      LEFT JOIN Movie_Cast mc      ON m.movie_id        = mc.movie_id
      LEFT JOIN Actors a           ON mc.actor_id       = a.actor_id
      WHERE m.movie_id = ?
      GROUP BY m.movie_id`, [req.params.id]);

    if (!rows.length) return res.status(404).json({ error: 'Not found' });
    const movie = rows[0];
    const cast = (movie.cast_raw || '').split(';;;').filter(Boolean).map(s => {
      const [name, role] = s.split('|||');
      return { name, role: role || '' };
    });
    const reviews = await q(`
      SELECT r.rating, r.comment, r.created_at, u.username, u.full_name
      FROM Reviews r JOIN Users u ON r.user_id = u.user_id
      WHERE r.movie_id = ? ORDER BY r.created_at DESC`, [req.params.id]);
    const qualities = await q(
      'SELECT quality, file_size_mb FROM Content_Quality WHERE movie_id = ? ORDER BY FIELD(quality,"4K","FHD","HD","SD")',
      [req.params.id]);
    res.json({ ...movie, cast, reviews, qualities });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ── GENRES ─────────────────────────────────────────────────────────────────
app.get('/api/genres', async (_, res) => {
  try { res.json(await q('SELECT * FROM Genres ORDER BY genre_name')); }
  catch (e) { res.status(500).json({ error: e.message }); }
});

// ── USERS ──────────────────────────────────────────────────────────────────
app.get('/api/users', async (_, res) => {
  try {
    res.json(await q(`
      SELECT u.user_id, u.username, u.full_name, u.email, u.country,
             u.created_at, u.is_active,
             sp.plan_name, sp.price, sp.video_quality,
             s.status AS sub_status, s.end_date,
             COUNT(DISTINCT wh.history_id) AS watch_count,
             COUNT(DISTINCT r.review_id)   AS review_count
      FROM Users u
      LEFT JOIN Subscriptions s      ON u.user_id = s.user_id
      LEFT JOIN SubscriptionPlans sp ON s.plan_id  = sp.plan_id
      LEFT JOIN Watch_History wh     ON u.user_id  = wh.user_id
      LEFT JOIN Reviews r            ON u.user_id  = r.user_id
      GROUP BY u.user_id
      ORDER BY u.user_id`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/users/:id', async (req, res) => {
  try {
    const rows = await q(`
      SELECT u.*, sp.plan_name, sp.price, sp.video_quality, sp.max_screens,
             s.status AS sub_status, s.start_date AS sub_start, s.end_date AS sub_end
      FROM Users u
      LEFT JOIN Subscriptions s      ON u.user_id = s.user_id
      LEFT JOIN SubscriptionPlans sp ON s.plan_id  = sp.plan_id
      WHERE u.user_id = ?`, [req.params.id]);
    if (!rows.length) return res.status(404).json({ error: 'Not found' });
    const history   = await q(`SELECT m.title, wh.watched_at, wh.progress_pct, wh.completed FROM Watch_History wh JOIN Movies m ON wh.movie_id = m.movie_id WHERE wh.user_id = ? ORDER BY wh.watched_at DESC LIMIT 10`, [req.params.id]);
    const watchlist = await q(`SELECT m.movie_id, m.title, m.rating, m.release_year FROM Watchlist w JOIN Movies m ON w.movie_id = m.movie_id WHERE w.user_id = ?`, [req.params.id]);
    const reviews   = await q(`SELECT m.title, r.rating, r.comment, r.created_at FROM Reviews r JOIN Movies m ON r.movie_id = m.movie_id WHERE r.user_id = ? ORDER BY r.created_at DESC`, [req.params.id]);
    res.json({ ...rows[0], history, watchlist, reviews });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ── SUBSCRIPTIONS ──────────────────────────────────────────────────────────
app.get('/api/subscriptions', async (_, res) => {
  try {
    res.json(await q(`
      SELECT s.subscription_id, u.full_name, u.username, u.country,
             sp.plan_name, sp.price, sp.video_quality, sp.max_screens,
             s.start_date, s.end_date, s.status,
             p.payment_method, p.amount AS paid_amount
      FROM Subscriptions s
      JOIN Users u               ON s.user_id         = u.user_id
      JOIN SubscriptionPlans sp  ON s.plan_id          = sp.plan_id
      LEFT JOIN Payments p       ON p.subscription_id  = s.subscription_id AND p.status='success'
      ORDER BY s.subscription_id`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/subscriptions/plans', async (_, res) => {
  try { res.json(await q('SELECT * FROM SubscriptionPlans ORDER BY price')); }
  catch (e) { res.status(500).json({ error: e.message }); }
});

// ── ANALYTICS ──────────────────────────────────────────────────────────────
app.get('/api/analytics/ratings', async (_, res) => {
  try { res.json(await q('SELECT title, rating FROM Movies ORDER BY rating DESC LIMIT 10')); }
  catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/analytics/genres', async (_, res) => {
  try {
    res.json(await q(`
      SELECT g.genre_name, COUNT(mg.movie_id) AS count
      FROM Genres g JOIN Movie_Genres mg ON g.genre_id = mg.genre_id
      GROUP BY g.genre_id ORDER BY count DESC`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/analytics/plans', async (_, res) => {
  try {
    res.json(await q(`
      SELECT sp.plan_name, COUNT(s.subscription_id) AS count,
             COALESCE(SUM(p.amount),0) AS revenue
      FROM SubscriptionPlans sp
      LEFT JOIN Subscriptions s  ON sp.plan_id          = s.plan_id
      LEFT JOIN Payments p       ON p.subscription_id   = s.subscription_id AND p.status='success'
      GROUP BY sp.plan_id ORDER BY count DESC`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/analytics/revenue', async (_, res) => {
  try {
    res.json(await q(`
      SELECT payment_method, COUNT(*) AS count, SUM(amount) AS total
      FROM Payments WHERE status='success'
      GROUP BY payment_method ORDER BY total DESC`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/analytics/countries', async (_, res) => {
  try {
    res.json(await q(`
      SELECT country, COUNT(*) AS count FROM Users
      WHERE country IS NOT NULL GROUP BY country ORDER BY count DESC LIMIT 12`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/analytics/watchstats', async (_, res) => {
  try {
    const [[total]]     = await pool.query('SELECT COUNT(*) c FROM Watch_History');
    const [[completed]] = await pool.query('SELECT COUNT(*) c FROM Watch_History WHERE completed=1');
    const [[wl]]        = await pool.query('SELECT COUNT(*) c FROM Watchlist');
    const [[avg]]       = await pool.query('SELECT ROUND(AVG(progress_pct),1) c FROM Watch_History');
    res.json({ total: total.c, completed: completed.c, watchlist: wl.c, avgProgress: avg.c });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ── RECENT REVIEWS ─────────────────────────────────────────────────────────
app.get('/api/reviews/recent', async (_, res) => {
  try {
    res.json(await q(`
      SELECT r.rating, r.comment, r.created_at, u.username, m.title, m.movie_id
      FROM Reviews r
      JOIN Users u  ON r.user_id  = u.user_id
      JOIN Movies m ON r.movie_id = m.movie_id
      ORDER BY r.created_at DESC LIMIT 15`));
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// ── START ──────────────────────────────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n  StreamDB API  →  http://localhost:${PORT}`);
  console.log(`  Front-end     →  http://localhost:${PORT}/index.html\n`);
});
