// Saves the whole database as public/graph.json, the file the hosted (static)
// site reads instead of the API. Run it after changing the seeds:
//   npm run export
// then rebuild (npm run build) and upload dist/, or commit and push.
import { mkdir, writeFile } from 'node:fs/promises'
import { createPool, DB_HOST, DB_NAME } from './db.js'
import { KNOWN, readGraph } from './app.js'

const OUT = new URL('../public/graph.json', import.meta.url)
const db = createPool()

try {
  const graph = await readGraph(db)
  if (!graph.entities.length) {
    throw Object.assign(new Error('The database has no entries. Load it with seed_all.sql first.'), { code: 'EMPTY' })
  }
  await mkdir(new URL('.', OUT), { recursive: true })
  await writeFile(OUT, JSON.stringify(graph) + '\n')
  console.log(
    `[export] Saved public/graph.json: ${graph.entities.length} entities, ${graph.relationships.length} relationships, ` +
      `${graph.sources.length} sources from ${DB_NAME} on ${DB_HOST}.`,
  )
} catch (err) {
  const known = KNOWN[err.code]
  console.error(`[export] Nothing was saved. ${known ?? err.message}`)
  process.exitCode = 1
} finally {
  await db.end()
}
