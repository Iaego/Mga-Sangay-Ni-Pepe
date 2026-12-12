import { useCallback, useEffect, useMemo, useState } from 'react'
import Graph from './components/Graph.jsx'
import Masthead from './components/Masthead.jsx'
import SearchBox from './components/SearchBox.jsx'
import Timeline from './components/Timeline.jsx'
import ReadingPanel from './components/ReadingPanel.jsx'
import SectionFilter from './components/SectionFilter.jsx'
import Tour from './components/Tour.jsx'
import { ALL_YEARS, buildGraph, nodeShownAt } from './lib/graph.js'
import { fetchGraph } from './lib/api.js'
import { milestones } from './data/milestones.js'

function App() {
  const [load, setLoad] = useState({ status: 'loading' })
  const [attempt, setAttempt] = useState(0)

  useEffect(() => {
    const ctrl = new AbortController()
    fetchGraph(ctrl.signal)
      .then((data) => {
        if (!data.entities?.length) {
          setLoad({
            status: 'error',
            message:
              'The database has no entries yet. Load the seed files from src/database with seed_all.sql, then try again.',
          })
          return
        }
        setLoad({ status: 'ready', graph: buildGraph(data) })
      })
      .catch((err) => {
        if (err.name !== 'AbortError') setLoad({ status: 'error', message: err.message })
      })
    return () => ctrl.abort()
  }, [attempt])

  const retry = () => {
    setLoad({ status: 'loading' })
    setAttempt((a) => a + 1)
  }

  return (
    <div className="app">
      <div className="stain s1" />
      <div className="stain s2" />
      <div className="stain s3" />
      {load.status === 'ready' ? (
        <Explorer graph={load.graph} />
      ) : (
        <div className="status" role={load.status === 'error' ? 'alert' : 'status'}>
          <h1>Mga Sangay ni Pepe</h1>
          {load.status === 'loading' ? (
            <p>Setting the type…</p>
          ) : (
            <>
              <p>The map could not be loaded.</p>
              <p className="why">{load.message}</p>
              <button onClick={retry}>Try again</button>
            </>
          )}
        </div>
      )}
      <div className="frame" aria-hidden="true" />
    </div>
  )
}

// Remembers that this browser has seen the guide. Storage can be unavailable
// (private windows, blocked cookies): then the guide simply shows each visit.
const TOUR_KEY = 'mga-sangay-ni-pepe:guide-seen'
const tourSeen = () => {
  try {
    return localStorage.getItem(TOUR_KEY) === '1'
  } catch {
    return false
  }
}
const markTourSeen = () => {
  try {
    localStorage.setItem(TOUR_KEY, '1')
  } catch {
    /* nothing to remember it in */
  }
}

function Explorer({ graph }) {
  const counts = useMemo(() => {
    const c = {}
    for (const n of graph.nodes) c[n.type] = (c[n.type] ?? 0) + 1
    return c
  }, [graph])

  const [year, setYear] = useState(ALL_YEARS)
  const [hiddenTypes, setHiddenTypes] = useState(() => new Set())
  const [hiddenSections, setHiddenSections] = useState(() => new Set())
  // The panel keeps showing the last entity while it slides closed.
  const [panelSlug, setPanelSlug] = useState(null)
  const [panelOpen, setPanelOpen] = useState(false)
  const [touched, setTouched] = useState(false)
  // What the search list is showing, so the map can light it up: { slugs, active } or null
  const [preview, setPreview] = useState(null)
  const [tourOpen, setTourOpen] = useState(false)

  // First visit: open the guide once the map has had a moment to settle.
  useEffect(() => {
    if (tourSeen()) return
    const t = setTimeout(() => setTourOpen(true), 900)
    return () => clearTimeout(t)
  }, [])

  const openTour = () => {
    setPanelOpen(false)
    setTourOpen(true)
  }
  const closeTour = () => {
    markTourSeen()
    setTourOpen(false)
  }

  const select = useCallback((slug) => {
    if (slug) {
      setPanelSlug(slug)
      setPanelOpen(true)
      setTouched(true)
    } else {
      setPanelOpen(false)
    }
  }, [])

  useEffect(() => {
    const onKey = (e) => {
      if (e.key === 'Escape') setPanelOpen(false)
    }
    addEventListener('keydown', onKey)
    return () => removeEventListener('keydown', onKey)
  }, [])

  // The masthead shrinks while the panel is open; the class lives on <body> so
  // the fixed-position pieces outside this component can follow it too.
  useEffect(() => {
    document.body.classList.toggle('panel-open', panelOpen)
  }, [panelOpen])

  const toggleIn = (setter) => (key) =>
    setter((prev) => {
      const next = new Set(prev)
      if (next.has(key)) next.delete(key)
      else next.add(key)
      return next
    })
  const toggleType = toggleIn(setHiddenTypes)
  const toggleSection = toggleIn(setHiddenSections)
  const setAllSections = (hide) => setHiddenSections(new Set(hide ? graph.sections.map((s) => s.key) : []))

  // A search pick must be visible: show its type and section, and every year if it joins later.
  const pickFromSearch = (slug) => {
    const n = graph.bySlug[slug]
    if (!nodeShownAt(n, year)) setYear(ALL_YEARS)
    if (hiddenTypes.has(n.type)) toggleType(n.type)
    if (hiddenSections.has(n.section)) toggleSection(n.section)
    select(slug)
  }

  return (
    <>
      <Graph
        graph={graph}
        year={year}
        hiddenTypes={hiddenTypes}
        hiddenSections={hiddenSections}
        selectedSlug={panelOpen ? panelSlug : null}
        preview={preview}
        onSelect={select}
      />
      <Masthead counts={counts} hiddenTypes={hiddenTypes} onToggleType={toggleType} />
      <SectionFilter
        sections={graph.sections}
        hidden={hiddenSections}
        onToggle={toggleSection}
        onSetAll={setAllSections}
      />
      <SearchBox nodes={graph.nodes} onPick={pickFromSearch} onPreview={setPreview} />
      <button className="guide-toggle" onClick={openTour}>
        Guide
        <span className="state">how to read the map</span>
      </button>
      <p className="hint" style={touched ? { opacity: 0 } : undefined}>
        Drag to pan, scroll to zoom. Select any figure to read of it.
      </p>
      <Timeline year={year} onYear={setYear} milestones={milestones} />
      <ReadingPanel
        node={panelSlug ? graph.bySlug[panelSlug] : null}
        graph={graph}
        year={year}
        onSelect={select}
        onClose={() => setPanelOpen(false)}
      />
      {tourOpen && <Tour onDone={closeTour} />}
    </>
  )
}

export default App
