import { useEffect, useRef, useState } from 'react'
import { ALL_YEARS, FIRST_YEAR, LAST_YEAR } from '../lib/graph.js'

const TICKS = [1861, 1872, 1882, 1887, 1892] // "All" is drawn at the end
const STEP_MS = 420

// Year slider: the graph shows only connections made up to this year.
// Play walks through Rizal's life one year at a time.
export default function Timeline({ year, onYear, milestones }) {
  const [playing, setPlaying] = useState(false)
  const yearRef = useRef(year)

  useEffect(() => {
    yearRef.current = year
  }, [year])

  useEffect(() => {
    if (!playing) return
    const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches
    const id = setInterval(() => {
      if (yearRef.current >= ALL_YEARS) {
        setPlaying(false)
        return
      }
      onYear(yearRef.current + 1)
    }, reduce ? 120 : STEP_MS)
    return () => clearInterval(id)
  }, [playing, onYear])

  const togglePlay = () => {
    if (playing) return setPlaying(false)
    if (year >= LAST_YEAR) onYear(FIRST_YEAR)
    setPlaying(true)
  }

  const all = year === ALL_YEARS
  const note = all ? 'Every link, dated or not' : milestones[
    Object.keys(milestones)
      .map(Number)
      .filter((y) => y <= year)
      .pop()
  ]

  return (
    <div className="timeline">
      <button className="play" onClick={togglePlay} aria-label={playing ? 'Pause' : 'Play Rizal’s life from 1861'}>
        <svg viewBox="0 0 12 12" aria-hidden="true">
          <path d={playing ? 'M2 1h3v10H2zM7 1h3v10H7z' : 'M2 1 L11 6 L2 11 Z'} />
        </svg>
      </button>
      <div className="track">
        <input
          type="range"
          min={FIRST_YEAR}
          max={ALL_YEARS}
          value={year}
          aria-label="Show connections up to year"
          aria-valuetext={all ? 'All years' : String(year)}
          onChange={(e) => {
            setPlaying(false)
            onYear(Number(e.target.value))
          }}
        />
        <div className="ticks" aria-hidden="true">
          {TICKS.map((y) => (
            <span key={y} style={{ left: `${((y - FIRST_YEAR) / (ALL_YEARS - FIRST_YEAR)) * 100}%` }}>
              {y}
            </span>
          ))}
          <span style={{ left: '100%' }}>All</span>
        </div>
      </div>
      <div className="year" aria-live="polite">
        {all ? 'All' : year}
        <small>{note}</small>
      </div>
    </div>
  )
}
