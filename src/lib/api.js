// Loads the whole graph from the API (server/app.js), which reads MySQL.
export async function fetchGraph(signal) {
  let res
  try {
    res = await fetch('/api/graph', { signal })
  } catch (err) {
    if (err.name === 'AbortError') throw err
    throw new Error('Cannot reach the API. Start it with npm run dev, which runs the API and the site together.', { cause: err })
  }
  const body = await res.json().catch(() => null)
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
