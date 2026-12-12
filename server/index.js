// API server: reads the MySQL database and serves it to the React app.
// Connection settings come from .env (copy .env.example to start).
import { createApp } from './app.js'
import { createPool, DB_HOST, DB_NAME } from './db.js'

const port = Number(process.env.API_PORT ?? 3001)
const db = createPool()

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
  console.log(`[api] listening on http://localhost:${port}, reading ${DB_NAME} on ${DB_HOST}`)
})
