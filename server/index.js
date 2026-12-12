// API server: reads the MySQL database and serves it to the React app.
// Connection settings come from .env (copy .env.example to start).
import mysql from 'mysql2/promise'
import { createApp } from './app.js'

const env = process.env
const port = Number(env.API_PORT ?? 3001)

const db = mysql.createPool({
  host: env.DB_HOST ?? 'localhost',
  port: Number(env.DB_PORT ?? 3306),
  user: env.DB_USER ?? 'root',
  password: env.DB_PASSWORD ?? '',
  database: env.DB_NAME ?? 'mga_sangay_ni_pepe',
  charset: 'utf8mb4',
  connectionLimit: 5,
})

// Express 5 passes a startup error (such as the port being taken) to this callback.
createApp(db).listen(port, (err) => {
  if (err) {
    console.error(
      err.code === 'EADDRINUSE'
        ? `[api] Port ${port} is already in use. Another copy of the API is probably running: stop it, or set API_PORT in .env.`
        : `[api] Could not start: ${err.message}`,
    )
    process.exit(1)
  }
  console.log(`[api] listening on http://localhost:${port}, reading ${env.DB_NAME ?? 'mga_sangay_ni_pepe'} on ${env.DB_HOST ?? 'localhost'}`)
})
