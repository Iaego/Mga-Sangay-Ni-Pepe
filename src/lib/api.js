// Loads the whole graph.
// - npm run dev: from the API (server/app.js), which reads MySQL live.
// - The built site (npm run build, hosted anywhere): from graph.json, a snapshot
//   of the database saved by npm run export. No server or database is needed.
const STATIC = import.meta.env.PROD
const URL = STATIC ? `${import.meta.env.BASE_URL}graph.json` : '/api/graph'

export async function fetchGraph(signal) {
  let res
  try {
    res = await fetch(URL, { signal })
  } catch (err) {
    if (err.name === 'AbortError') throw err
    throw new Error(
      STATIC
        ? 'Cannot reach the site’s data. Check your connection and try again.'
        : 'Cannot reach the API. Start it with npm run dev, which runs the API and the site together.',
      { cause: err },
    )
  }
  const body = await res.json().catch(() => null)
  if (STATIC && (!res.ok || !body)) {
    throw new Error(
      res.status === 404
        ? 'graph.json is missing from this build. Run npm run export, then npm run build, and upload dist/ again.'
        : `The site’s data could not be read (${res.status}).`,
    )
  }
  if (!res.ok) {
    throw new Error(
      body?.error ??
        (res.status === 502 || res.status === 504
          ? 'The API is not running. Start it with npm run dev, which runs the API and the site together.'
          : `The API answered ${res.status}.`),
    )
  }
  return body
}
