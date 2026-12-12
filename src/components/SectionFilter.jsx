import { useEffect, useRef, useState } from 'react'

// Show or hide the map by research section: one row per seed file.
export default function SectionFilter({ sections, hidden, onToggle, onSetAll }) {
  const [open, setOpen] = useState(false)
  const boxRef = useRef(null)
  const hiddenCount = sections.filter((s) => hidden.has(s.key)).length

  useEffect(() => {
    if (!open) return
    const onDown = (e) => {
      if (!boxRef.current?.contains(e.target)) setOpen(false)
    }
    const onKey = (e) => {
      if (e.key === 'Escape') {
        setOpen(false)
        e.stopPropagation()
      }
    }
    document.addEventListener('mousedown', onDown)
    document.addEventListener('keydown', onKey, true)
    return () => {
      document.removeEventListener('mousedown', onDown)
      document.removeEventListener('keydown', onKey, true)
    }
  }, [open])

  return (
    <div className="sections" ref={boxRef}>
      <button className="sections-toggle" aria-expanded={open} aria-controls="sections-list" onClick={() => setOpen((o) => !o)}>
        Sections
        <span className="state">{hiddenCount ? `${hiddenCount} of ${sections.length} hidden` : 'all shown'}</span>
      </button>
      {open && (
        <div className="sections-pop" id="sections-list">
          <ul role="group" aria-label="Show or hide by section">
            {sections.map((s) => (
              <li key={s.key}>
                <label>
                  <input type="checkbox" checked={!hidden.has(s.key)} onChange={() => onToggle(s.key)} />
                  <span className="name">{s.label}</span>
                  <span className="n">{s.count}</span>
                </label>
              </li>
            ))}
          </ul>
          <p className="sections-all">
            <button onClick={() => onSetAll(false)} disabled={!hiddenCount}>
              Show all
            </button>
            <button onClick={() => onSetAll(true)} disabled={hiddenCount === sections.length}>
              Hide all
            </button>
          </p>
        </div>
      )}
    </div>
  )
}
