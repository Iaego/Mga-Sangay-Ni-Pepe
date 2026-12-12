import { useEffect, useLayoutEffect, useRef, useState } from 'react'

// The first-visit guide. Each step spotlights one control; a step whose
// control is not on screen (hidden by a narrow layout) is skipped.
const STEPS = [
  {
    target: null,
    title: 'Welcome to the map',
    body: 'Every figure here is a person, a work, a circle or an event in José Rizal’s life, and every line is a link between them. Here is how to find your way around.',
  },
  {
    target: '.node.hub',
    title: 'Select a figure',
    body: 'Click any figure to read its story, its connections and the sources behind them. Hover over one to light up who it is linked to. Drag to pan, and scroll or pinch to zoom.',
  },
  {
    target: '.search',
    title: 'Search',
    body: 'Type a name, a title or a place. Words inside each story count too, and the highlighted result shows a preview. Press Enter to open it.',
  },
  {
    target: '.types',
    title: 'Filter by kind',
    body: 'A circle is a person, a square a work, a hexagon a circle or society, and a diamond an event. Click a kind to hide it, and again to bring it back.',
  },
  {
    target: '.sections',
    title: 'Filter by section',
    body: 'Each section is one part of the research: family, the Propaganda Movement, Freemasonry, the retraction and more. Untick a section to hide it.',
  },
  {
    target: '.timeline',
    title: 'Follow his life',
    body: 'Drag the slider, or press play, to watch the network grow from 1861 to 1896. “All” shows every link, dated or not.',
  },
]

const PAD = 8 // room between a control and the spotlight's edge
const GAP = 14 // room between the spotlight and the card

function rectOf(selector) {
  if (!selector) return null
  const el = document.querySelector(selector)
  const r = el?.getBoundingClientRect()
  return r && r.width > 0 && r.height > 0 ? r : null
}

const shown = (step) => !step.target || rectOf(step.target)

export default function Tour({ onDone }) {
  const [index, setIndex] = useState(0)
  const [rect, setRect] = useState(null)
  const [cardPos, setCardPos] = useState(null)
  const cardRef = useRef(null)
  const step = STEPS[index]

  // The map keeps settling while the tour runs, so follow the target each frame.
  useEffect(() => {
    let frame
    let last = ''
    const follow = () => {
      const r = rectOf(step.target)
      const key = r ? `${r.left|0},${r.top|0},${r.width|0},${r.height|0}` : ''
      if (key !== last) {
        last = key
        setRect(r ? { left: r.left - PAD, top: r.top - PAD, width: r.width + 2 * PAD, height: r.height + 2 * PAD } : null)
      }
      frame = requestAnimationFrame(follow)
    }
    follow()
    return () => cancelAnimationFrame(frame)
  }, [step])

  // Put the card below the spotlight if it fits, else above, else beside it.
  useLayoutEffect(() => {
    const card = cardRef.current
    if (!card) return
    const w = card.offsetWidth
    const h = card.offsetHeight
    const vw = innerWidth
    const vh = innerHeight
    if (!rect) {
      setCardPos({ left: (vw - w) / 2, top: (vh - h) / 2 })
      return
    }
    const clampX = (x) => Math.min(Math.max(x, 16), vw - w - 16)
    const clampY = (y) => Math.min(Math.max(y, 16), vh - h - 16)
    const centreX = clampX(rect.left + rect.width / 2 - w / 2)
    if (rect.top + rect.height + GAP + h <= vh - 16) setCardPos({ left: centreX, top: rect.top + rect.height + GAP })
    else if (rect.top - GAP - h >= 16) setCardPos({ left: centreX, top: rect.top - GAP - h })
    else if (rect.left + rect.width + GAP + w <= vw - 16) setCardPos({ left: rect.left + rect.width + GAP, top: clampY(rect.top) })
    else setCardPos({ left: clampX(rect.left - GAP - w), top: clampY(rect.top) })
  }, [rect, index])

  // Steps whose control is visible right now.
  const order = STEPS.map((s, i) => i).filter((i) => shown(STEPS[i]))
  const at = Math.max(order.indexOf(index), 0)
  const isLast = at === order.length - 1

  const next = () => (isLast ? onDone() : setIndex(order[at + 1]))
  const back = () => at > 0 && setIndex(order[at - 1])

  useEffect(() => {
    const onKey = (e) => {
      if (e.key === 'Escape') {
        e.stopImmediatePropagation()
        onDone()
      } else if (e.key === 'ArrowRight') next()
      else if (e.key === 'ArrowLeft') back()
    }
    addEventListener('keydown', onKey, true)
    return () => removeEventListener('keydown', onKey, true)
  })

  useEffect(() => {
    cardRef.current?.querySelector('.tour-next')?.focus()
  }, [index])

  return (
    <div className="tour" role="dialog" aria-modal="true" aria-labelledby="tour-title" aria-describedby="tour-body">
      <div className={`tour-spot${rect ? '' : ' none'}`} style={rect ?? undefined} aria-hidden="true" />
      <div className="tour-card" ref={cardRef} style={cardPos ?? { visibility: 'hidden' }}>
        <p className="tour-count">
          Step {at + 1} of {order.length}
        </p>
        <h2 id="tour-title">{step.title}</h2>
        <p id="tour-body">{step.body}</p>
        <div className="tour-actions">
          <button className="tour-skip" onClick={onDone}>
            {isLast ? 'Close' : 'Skip the guide'}
          </button>
          <span>
            {at > 0 && (
              <button className="tour-back" onClick={back}>
                Back
              </button>
            )}
            <button className="tour-next" onClick={next}>
              {isLast ? 'Start exploring' : 'Next'}
            </button>
          </span>
        </div>
      </div>
    </div>
  )
}
