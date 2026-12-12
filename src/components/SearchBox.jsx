import { useEffect, useMemo, useRef, useState } from 'react'
import Glyph from './Glyph.jsx'
import { lifespan, typeOf } from '../lib/graph.js'
import { useDebounced } from '../lib/useDebounced.js'

const MAX_RESULTS = 7
const DEBOUNCE_MS = 200
const SNIPPET = 70 // characters of context on each side of a bio match

// Accent-insensitive folding, one input character at a time, keeping a map from
// each folded character back to its original position: "tangere" finds "Tángere",
// and the match can still be highlighted in the original text.
function fold(s) {
  let out = ''
  const map = []
  for (let i = 0; i < s.length; i++) {
    const f = s[i].normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
    out += f
    for (let k = 0; k < f.length; k++) map.push(i)
  }
  return { out, map }
}

function find(text, term) {
  const { out, map } = fold(text)
  const i = out.indexOf(term)
  if (i < 0) return null
  const start = map[i]
  const end = map[i + term.length - 1] + 1
  return { at: start, len: end - start, wordStart: i === 0 || /\W/.test(out[i - 1]) }
}

// Name matches first (word starts before mid-word, then the most connected),
// then matches in the bio.
function search(nodes, rawTerm) {
  const term = fold(rawTerm.trim()).out
  if (!term) return []
  const byName = []
  const byBio = []
  for (const node of nodes) {
    const hit = find(node.name, term)
    if (hit) {
      byName.push({ node, via: 'name', ...hit })
      continue
    }
    const bioHit = node.bio && find(node.bio, term)
    if (bioHit) byBio.push({ node, via: 'bio', ...bioHit })
  }
  byName.sort((a, b) => b.wordStart - a.wordStart || b.node.deg - a.node.deg || a.at - b.at)
  byBio.sort((a, b) => b.node.deg - a.node.deg)
  return [...byName, ...byBio].slice(0, MAX_RESULTS)
}

function Marked({ text, at, len }) {
  return (
    <>
      {text.slice(0, at)}
      <mark>{text.slice(at, at + len)}</mark>
      {text.slice(at + len)}
    </>
  )
}

// The bio around a bio match, or the opening of the bio for a name match.
function BioExcerpt({ match }) {
  const bio = match.node.bio ?? ''
  if (match.via !== 'bio') {
    return bio.length > 2 * SNIPPET + 20 ? `${bio.slice(0, 2 * SNIPPET).trimEnd()}…` : bio
  }
  const from = Math.max(0, match.at - SNIPPET)
  const to = Math.min(bio.length, match.at + match.len + SNIPPET)
  return (
    <>
      {from > 0 && '…'}
      <Marked text={bio.slice(from, to)} at={match.at - from} len={match.len} />
      {to < bio.length && '…'}
    </>
  )
}

function Preview({ match }) {
  const n = match.node
  const span = lifespan(n)
  const joins = Number.isFinite(n.first) ? `first linked in ${n.first}` : 'undated'
  return (
    <aside className="preview" aria-hidden="true">
      <p className="kind">
        <Glyph type={n.type} /> {typeOf(n.type).single}
        {span && `, ${span}`}
      </p>
      <h4>{n.name}</h4>
      <p className="excerpt">
        <BioExcerpt match={match} />
      </p>
      <p className="meta">
        {n.deg} {n.deg === 1 ? 'connection' : 'connections'}, {joins}
      </p>
      <p className="keys">Enter to open, arrows to move</p>
    </aside>
  )
}

export default function SearchBox({ nodes, onPick, onPreview }) {
  const [term, setTerm] = useState('')
  const [active, setActive] = useState(0)
  const [open, setOpen] = useState(false)
  const boxRef = useRef(null)

  // Typing updates the box at once; the (heavier) search runs once typing pauses.
  const settled = useDebounced(term, DEBOUNCE_MS)
  const matches = useMemo(() => search(nodes, settled), [nodes, settled])
  const pending = term.trim() !== settled.trim()
  const showList = open && term.trim() !== ''
  const current = matches[Math.min(active, matches.length - 1)]

  useEffect(() => {
    const onDown = (e) => {
      if (!boxRef.current?.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', onDown)
    return () => document.removeEventListener('mousedown', onDown)
  }, [])

  // Let the map highlight what the list shows.
  useEffect(() => {
    onPreview(
      showList && matches.length ? { slugs: new Set(matches.map((m) => m.node.slug)), active: current?.node.slug } : null,
    )
  }, [showList, matches, current, onPreview])

  const pick = (n) => {
    setTerm('')
    setOpen(false)
    onPick(n.slug)
  }

  const onKeyDown = (e) => {
    if (e.key === 'Escape') {
      setOpen(false)
      e.stopPropagation()
      return
    }
    if (!matches.length) return
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      e.preventDefault()
      setActive((a) => (a + (e.key === 'ArrowDown' ? 1 : -1) + matches.length) % matches.length)
    }
    // Enter acts on what is on screen, even if a newer search is still waiting.
    if (e.key === 'Enter' && current) pick(current.node)
  }

  return (
    <div className="search" ref={boxRef}>
      <label htmlFor="q" className="sr">
        Find a person, work or event
      </label>
      <input
        id="q"
        type="search"
        placeholder="Find a person, work or event"
        autoComplete="off"
        role="combobox"
        aria-expanded={showList}
        aria-controls="results"
        aria-activedescendant={showList && current ? `result-${current.node.slug}` : undefined}
        value={term}
        onChange={(e) => {
          setTerm(e.target.value)
          setActive(0)
          setOpen(true)
        }}
        onFocus={() => setOpen(true)}
        onKeyDown={onKeyDown}
      />
      {showList && (
        <div className={`search-pop${pending ? ' pending' : ''}`}>
          <ul className="results" id="results" role="listbox">
            {matches.length ? (
              matches.map((m, i) => (
                <li key={m.node.slug}>
                  <button
                    id={`result-${m.node.slug}`}
                    role="option"
                    aria-selected={m === current}
                    className={m === current ? 'active' : ''}
                    onClick={() => pick(m.node)}
                    onMouseEnter={() => setActive(i)}
                  >
                    <Glyph type={m.node.type} />
                    <span>{m.via === 'name' ? <Marked text={m.node.name} at={m.at} len={m.len} /> : m.node.name}</span>
                    <small>{m.via === 'bio' ? 'in bio' : typeOf(m.node.type).single}</small>
                  </button>
                </li>
              ))
            ) : (
              <li className="empty">{pending ? 'Searching…' : 'No match. Try a surname, a title or a place.'}</li>
            )}
          </ul>
          {current && <Preview match={current} />}
        </div>
      )}
    </div>
  )
}
