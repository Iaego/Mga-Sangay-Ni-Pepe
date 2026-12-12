import express from 'express'

// The five tables of src/database/schema.sql, read as the graph the React app draws.
// Relationship ends are returned as entity slugs, and citations as source ids that
// point into one shared `sources` list.
const QUERIES = {
  entities: `
    SELECT slug, name, type, category, start_year, end_year, bio
    FROM entities
    ORDER BY id`,
  relationships: `
    SELECT r.id, s.slug AS source, t.slug AS target, r.rel_type, r.label, r.year
    FROM relationships r
    JOIN entities s ON s.id = r.source_id
    JOIN entities t ON t.id = r.target_id
    ORDER BY r.id`,
  sources: `
    SELECT id, citation, url
    FROM sources
    ORDER BY id`,
  entitySources: `
    SELECT e.slug, es.source_id
    FROM entity_sources es
    JOIN entities e ON e.id = es.entity_id`,
  relationshipSources: `
    SELECT relationship_id, source_id
    FROM relationship_sources`,
}

export async function readGraph(db) {
  const [entities, relationships, sources, entitySources, relationshipSources] = await Promise.all(
    Object.values(QUERIES).map(async (sql) => (await db.query(sql))[0]),
  )

  const bySlug = new Map()
  for (const row of entitySources) {
    if (!bySlug.has(row.slug)) bySlug.set(row.slug, [])
    bySlug.get(row.slug).push(row.source_id)
  }
  const byRel = new Map()
  for (const row of relationshipSources) {
    if (!byRel.has(row.relationship_id)) byRel.set(row.relationship_id, [])
    byRel.get(row.relationship_id).push(row.source_id)
  }

  return {
    entities: entities.map((e) => ({ ...e, source_ids: bySlug.get(e.slug) ?? [] })),
    relationships: relationships.map(({ id, ...r }) => ({ ...r, source_ids: byRel.get(id) ?? [] })),
    sources,
  }
}

// Database failures we can explain in a sentence: what went wrong and what to do.
export const KNOWN = {
  ECONNREFUSED: 'Cannot reach MySQL. Start it (XAMPP: manager-osx, Manage Servers, MySQL Database, Start) and check DB_HOST and DB_PORT in .env.',
  ER_ACCESS_DENIED_ERROR: 'MySQL refused the login. Check DB_USER and DB_PASSWORD in .env.',
  ER_BAD_DB_ERROR: 'The database does not exist yet. Load it from src/database with seed_all.sql.',
  ER_NO_SUCH_TABLE: 'A table is missing. Reload the database with seed_all.sql.',
}

export function createApp(db) {
  const app = express()

  app.get('/api/graph', async (req, res) => {
    try {
      res.json(await readGraph(db))
    } catch (err) {
      const known = KNOWN[err.code]
      // A known problem gets one line; anything else gets the full error for debugging.
      if (known) console.error(`[api] /api/graph failed (${err.code}): ${known}`)
      else console.error('[api] /api/graph failed:', err)
      res.status(503).json({ error: known ?? 'The database query failed. See the API terminal for details.' })
    }
  })

  app.use('/api', (req, res) => res.status(404).json({ error: `No API route for ${req.method} ${req.originalUrl}` }))
  return app
}
