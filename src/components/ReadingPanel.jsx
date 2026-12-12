import { useEffect, useRef } from 'react'
import Glyph from './Glyph.jsx'
import { lifespan, linkShownAt, typeOf } from '../lib/graph.js'

// The side column with an entity's bio and every connection, oldest first
// (undated ones last). Connections hidden at the timeline's year are shown faded.
// Citations are numbered like footnotes: the bio's first, then each connection's.
export default function ReadingPanel({ node, graph, year, onSelect, onClose }) {
  const ref = useRef(null)

  useEffect(() => {
    if (ref.current) ref.current.scrollTop = 0
  }, [node])

  const conns = node
    ? graph.links
        .filter((l) => l.source === node.slug || l.target === node.slug)
        .sort((a, b) => (a.year ?? Infinity) - (b.year ?? Infinity))
    : []

  const cited = []
  const note = (id) => {
    if (!cited.includes(id)) cited.push(id)
    return cited.indexOf(id) + 1
  }
  const marks = (ids = []) => ids.length > 0 && <sup className="cite">{ids.map(note).join(',')}</sup>
  const bioMarks = node && marks(node.source_ids)
  const rows = conns.map((l) => ({ l, m: marks(l.source_ids) }))

  return (
    <aside className="panel" ref={ref} aria-live="polite">
      <button className="close" onClick={onClose} aria-label="Close">
        ×
      </button>
      {node && (
        <>
          <p className="kind">
            <Glyph type={node.type} /> {typeOf(node.type).single}
            {lifespan(node) && `, ${lifespan(node)}`}
          </p>
          <h2>{node.name}</h2>
          <p className="bio">
            {node.bio}
            {bioMarks}
          </p>

          <h3>
            Connections <span>{conns.length}</span>
          </h3>
          <ul className="conns">
            {rows.map(({ l, m }) => {
              const src = graph.bySlug[l.source]
              const tgt = graph.bySlug[l.target]
              const other = src === node ? tgt : src
              return (
                <li key={`${src.slug}-${tgt.slug}-${l.rel_type}`} className={linkShownAt(l, year) ? '' : 'later'}>
                  <button onClick={() => onSelect(other.slug)}>
                    <Glyph type={other.type} />
                    <span className="who">{other.name}</span>
                    <span className="lead" />
                    <span className="when">{l.year ?? 'n.d.'}</span>
                    <span className="how">
                      {src.name} {l.label} {tgt.name}.{m}
                    </span>
                  </button>
                </li>
              )
            })}
          </ul>

          <h3>Sources</h3>
          {cited.length ? (
            <ol className="sources">
              {cited.map((id) => {
                const s = graph.sourcesById[id]
                return (
                  <li key={id}>
                    {s?.url ? (
                      <a href={s.url} target="_blank" rel="noreferrer">
                        {s.citation}
                      </a>
                    ) : (
                      (s?.citation ?? `Source ${id}`)
                    )}
                  </li>
                )
              })}
            </ol>
          ) : (
            <p className="sources none">No sources are recorded for this entry yet.</p>
          )}
        </>
      )}
    </aside>
  )
}
