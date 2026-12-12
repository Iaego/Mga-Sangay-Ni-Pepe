import Glyph from './Glyph.jsx'
import { TYPES } from '../lib/graph.js'

// The broadside title block. The type list doubles as the show/hide filter.
export default function Masthead({ counts, hiddenTypes, onToggleType }) {
  return (
    <header className="masthead">
      <p className="kicker">A New Map of Connections.</p>
      <p className="announce">
        Being an account of the persons, writings, societies and events in the life of the Filipino patriot,
      </p>
      <h1>Mga Sangay ni Pepe,</h1>
      <p className="or">or,</p>
      <p className="sub">The Branches of José Rizal.</p>
      <p className="devoted">Devoted especially to</p>
      <div className="types" role="group" aria-label="Show or hide by type">
        {TYPES.map((t) => (
          <button key={t.key} aria-pressed={!hiddenTypes.has(t.key)} onClick={() => onToggleType(t.key)}>
            <Glyph type={t.key} />
            <span className="n">{counts[t.key] ?? 0}</span>
            {t.plural}
          </button>
        ))}
      </div>
    </header>
  )
}
