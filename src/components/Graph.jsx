import { useEffect, useRef } from 'react'
import { select } from 'd3-selection'
import { zoom as d3zoom, zoomIdentity, zoomTransform } from 'd3-zoom'
import { drag as d3drag } from 'd3-drag'
import { forceSimulation, forceLink, forceManyBody, forceCollide, forceX, forceY } from 'd3-force'
import 'd3-transition'
import { HUB, isFiltered, linkShownAt, nodeShownAt, shapePath, typeOf } from '../lib/graph.js'

const PANEL_WIDTH = 410
const MOBILE = 760
const reduceMotion = () => matchMedia('(prefers-reduced-motion: reduce)').matches
const rectOf = (selector) => document.querySelector(selector)?.getBoundingClientRect()

// Names never print smaller than this on screen: zooming out makes them
// bigger on the map instead, and the ones that would then collide give way.
const LABEL_MIN_PX = 12
const SMALLEST_FONT = 13 // .node.minor text in index.css
const ZOOM_STEPS = 24 // per factor of e (2.718×) of zoom
const fontOf = (d) => (d.slug === HUB ? 24 : d.deg < 3 ? 13 : 14) // as in index.css

/*
 * The force-directed graph. D3 owns everything inside the SVG (positions,
 * zoom, drag, hover); React passes in what to show and hears about selections.
 */
export default function Graph({ graph, year, hiddenTypes, hiddenSections, selectedSlug, preview, onSelect }) {
  const svgRef = useRef(null)
  const worldRef = useRef(null)
  const api = useRef(null)
  const view = useRef({ year, hiddenTypes, hiddenSections, selected: null, hovered: null, preview: null })
  const onSelectRef = useRef(onSelect)

  useEffect(() => {
    onSelectRef.current = onSelect
  })

  // Build the simulation and the SVG once per data set.
  useEffect(() => {
    // d3-force writes positions onto nodes and swaps link ends for node objects,
    // so the simulation works on its own copies and the shared data stays as rows.
    const nodes = graph.nodes.map((n) => ({ ...n }))
    const links = graph.links.map((l) => ({ ...l }))
    const bySlug = Object.fromEntries(nodes.map((n) => [n.slug, n]))
    const svg = select(svgRef.current)
    const world = select(worldRef.current)
    world.selectAll('*').remove()

    // Names are sized and placed for the zoom rounded to a step of about 4%:
    // panning leaves them alone, and a pinch re-does them only at each step.
    let scale = 1 // how much the type is enlarged to stay readable (the --ls CSS variable)
    let labelK = 1 // the zoom the names were last placed for
    let zoomStep = null
    const zoom = d3zoom()
      .scaleExtent([0.35, 3])
      .on('zoom', (e) => {
        world.attr('transform', e.transform)
        const step = Math.round(Math.log(e.transform.k) * ZOOM_STEPS)
        if (step === zoomStep) return
        zoomStep = step
        labelK = Math.exp(step / ZOOM_STEPS)
        const s = Math.max(1, LABEL_MIN_PX / (SMALLEST_FONT * labelK))
        if (s !== scale) {
          scale = s
          world.style('--ls', s)
        }
        placeLabels() // before this frame paints, so names never show at the wrong size
      })
    svg.call(zoom).on('dblclick.zoom', null)

    const linkSel = world.append('g').selectAll('line').data(links).join('line').attr('class', 'link')
    const labelSel = world
      .append('g')
      .selectAll('text')
      .data(links)
      .join('text')
      .attr('class', 'edge-label')
      .attr('text-anchor', 'middle')
      .text((d) => d.label)
    const nodeSel = world
      .append('g')
      .selectAll('g')
      .data(nodes)
      .join('g')
      .attr('class', (d) => 'node' + (d.slug === HUB ? ' hub' : '') + (d.deg < 3 ? ' minor' : ''))
      .attr('tabindex', 0)
      .attr('role', 'button')
      .attr('aria-label', (d) => `${d.name}, ${typeOf(d.type).single.toLowerCase()}, ${d.deg} connections`)
    nodeSel.append('path').attr('class', 'shape').attr('d', (d) => shapePath(d.type, d.r))
    const nameSel = nodeSel.append('text').text((d) => d.name)
    // Width of each name per pixel of type, so boxes can be worked out at any size.
    const measure = () =>
      nameSel.each(function (d) {
        const w = this.getComputedTextLength()
        if (w) d.em = w / fontOf(d)
      })
    measure()

    // Where a name may sit, in order of preference: below its figure, above,
    // to the right, to the left, then on the four diagonals. Each gives the text's anchor, its offset from
    // the figure's centre (baseline), and its box relative to that centre.
    const SPOTS = [
      (d, w, size, gap) => {
        const y = d.r + gap + (d.type === 'event' ? 4 : 0) + size * 0.8
        return ['middle', 0, y, -w / 2, y - size * 0.8, w / 2, y + size * 0.25]
      },
      (d, w, size, gap) => {
        const y = -d.r - gap - size * 0.25 - (d.type === 'event' ? 4 : 0)
        return ['middle', 0, y, -w / 2, y - size * 0.8, w / 2, y + size * 0.25]
      },
      (d, w, size, gap) => {
        const x = d.r + gap
        return ['start', x, size * 0.3, x, -size * 0.5, x + w, size * 0.55]
      },
      (d, w, size, gap) => {
        const x = -d.r - gap
        return ['end', x, size * 0.3, x - w, -size * 0.5, x, size * 0.55]
      },
      ...[
        [1, 1],
        [-1, 1],
        [1, -1],
        [-1, -1],
      ].map(([sx, sy]) => (d, w, size, gap) => {
        const x = sx * (d.r * 0.7 + gap)
        const y = sy > 0 ? d.r * 0.7 + gap + size * 0.8 : -d.r * 0.7 - gap - size * 0.25
        const left = sx > 0 ? x : x - w
        return [sx > 0 ? 'start' : 'end', x, y, left, y - size * 0.8, left + w, y + size * 0.25]
      }),
    ]

    // Show names most-important first, each in the first spot that overlaps no
    // name already shown and no other figure; a name with no free spot waits
    // until you zoom in and make room. The hovered
    // or selected figure, Rizal, and (when there are few) the figures linked to
    // the one in focus always keep their names. Dimmed figures show none.
    const labelRank = (d) =>
      d === v.selected ? 0 : d === v.hovered ? 1 : d.slug === HUB ? 2 : d.lit ? 3 : 5
    const FEW = 20
    const placeLabels = () => {
      const pad = 3 / labelK
      const order = nodes
        .filter((d) => !d.gone && !d.dim)
        .sort((a, b) => labelRank(a) - labelRank(b) || b.deg - a.deg)
      const keep = order.filter((d) => d.lit).length <= FEW ? 3 : 2
      // Boxes already taken, filed in a grid of cells about 80px across on
      // screen, so each check looks only at its neighbours.
      const cell = 80 / labelK
      const grid = new Map()
      const eachCell = (b, fn) => {
        for (let cx = Math.floor(b[0] / cell); cx <= Math.floor(b[2] / cell); cx++)
          for (let cy = Math.floor(b[1] / cell); cy <= Math.floor(b[3] / cell); cy++) fn(cx + ',' + cy)
      }
      const take = (b) =>
        eachCell(b, (key) => {
          const list = grid.get(key)
          if (list) list.push(b)
          else grid.set(key, [b])
        })
      // How many taken boxes this one overlaps (a box spanning two cells may count twice).
      const overlaps = (box, d) => {
        let hits = 0
        eachCell(box, (key) => {
          for (const b of grid.get(key) ?? [])
            if (b[4] !== d && box[0] < b[2] && box[2] > b[0] && box[1] < b[3] && box[3] > b[1]) hits++
        })
        return hits
      }
      // Figures are obstacles too, so a name never sits on another figure.
      for (const d of order) take([d.x - d.r, d.y - d.r, d.x + d.r, d.y + d.r, d])
      const spotOf = new Map()
      for (const d of order) {
        const size = fontOf(d) * scale
        const w = (d.em ?? 0.5 * d.name.length) * size
        const gap = 4 * scale
        let chosen = null
        let least = null // for a name that must show: the spot that overlaps least
        let leastHits = Infinity
        for (const spot of SPOTS) {
          const [anchor, dx, dy, bx0, by0, bx1, by1] = spot(d, w, size, gap)
          const box = [d.x + bx0 - pad, d.y + by0 - pad, d.x + bx1 + pad, d.y + by1 + pad]
          const hits = overlaps(box, d)
          if (!hits) {
            chosen = [anchor, dx, dy, box]
            break
          }
          if (hits < leastHits) {
            leastHits = hits
            least = [anchor, dx, dy, box]
          }
        }
        if (!chosen && labelRank(d) <= keep) chosen = least
        if (chosen) {
          take(chosen[3])
          spotOf.set(d, chosen)
        }
      }
      // Touch the page only where something changed.
      nodeSel.each(function (d) {
        const unlabeled = !spotOf.has(d)
        if (d.unlabeled !== unlabeled) {
          d.unlabeled = unlabeled
          this.classList.toggle('unlabeled', unlabeled)
        }
      })
      nameSel.each(function (d) {
        const spot = spotOf.get(d)
        if (!spot) return
        const old = d.spot
        d.spot = spot
        if (old && old[0] === spot[0] && old[1] === spot[1] && old[2] === spot[2] && old[4] === scale) return
        spot[4] = scale
        if (!old || old[0] !== spot[0]) this.style.textAnchor = spot[0]
        // The text is enlarged by a CSS scale() about the figure's centre, so
        // its offset is given before scaling.
        this.setAttribute('dx', spot[1] / scale)
        this.setAttribute('dy', spot[2] / scale)
      })
    }
    let labelFrame = 0
    const placeLabelsSoon = () => {
      if (!labelFrame)
        labelFrame = requestAnimationFrame(() => {
          labelFrame = 0
          placeLabels()
        })
    }

    const hub = bySlug[HUB]
    if (hub) {
      hub.fx = 0
      hub.fy = 0
    }
    const sim = forceSimulation(nodes)
      .force(
        'link',
        forceLink(links)
          .id((d) => d.slug)
          .distance((l) => (l.source.slug === HUB || l.target.slug === HUB ? 240 : 130))
          .strength(0.3),
      )
      .force('charge', forceManyBody().strength((d) => (d.slug === HUB ? -1800 : -520)))
      .force('collide', forceCollide((d) => d.r + 30))
      .force('x', forceX(0).strength(0.015))
      .force('y', forceY(0).strength(0.11))
      .stop()
    for (let i = 0; i < 320; i++) sim.tick() // settle before first paint: no jiggle on load

    const draw = () => {
      linkSel
        .attr('x1', (d) => d.source.x)
        .attr('y1', (d) => d.source.y)
        .attr('x2', (d) => d.target.x)
        .attr('y2', (d) => d.target.y)
      labelSel.attr('x', (d) => (d.source.x + d.target.x) / 2).attr('y', (d) => (d.source.y + d.target.y) / 2 - 4)
      nodeSel.attr('transform', (d) => `translate(${d.x},${d.y})`)
      placeLabelsSoon()
    }
    sim.on('tick', draw)
    draw()

    nodeSel.call(
      d3drag()
        .on('start', (e, d) => {
          if (!e.active) sim.alphaTarget(0.2).restart()
          d.fx = d.x
          d.fy = d.y
        })
        .on('drag', (e, d) => {
          d.fx = e.x
          d.fy = e.y
        })
        .on('end', (e, d) => {
          if (!e.active) sim.alphaTarget(0)
          if (d.slug !== HUB) {
            d.fx = null
            d.fy = null
          }
        }),
    )

    // ---- what is visible / highlighted
    const v = view.current
    const filtered = (n) => isFiltered(n, v.hiddenTypes, v.hiddenSections)
    const hiddenEnd = (l) => filtered(l.source) || filtered(l.target)
    const visibleLink = (l) => linkShownAt(l, v.year) && !hiddenEnd(l)
    const visibleNode = (n) => nodeShownAt(n, v.year) && !filtered(n)
    const neighbours = (n) => {
      const set = new Set([n.slug])
      for (const l of links) {
        if (visibleLink(l) && (l.source === n || l.target === n)) {
          set.add(l.source.slug)
          set.add(l.target.slug)
        }
      }
      return set
    }
    const render = () => {
      const focus = v.hovered || v.selected
      const near = focus ? neighbours(focus) : null
      // While the search list is open (and nothing is hovered or selected), its
      // matches stand out and everything else steps back.
      const found = !focus && v.preview ? v.preview.slugs : null
      const touches = (l) => focus && (l.source === focus || l.target === focus)
      nodeSel
        .classed('hidden-type', filtered)
        .classed('gone', (d) => !visibleNode(d))
        .classed('dim', (d) => (near && !near.has(d.slug)) || (found && !found.has(d.slug)))
        .classed('lit', (d) => (near && near.has(d.slug) && d !== focus) || (found && found.has(d.slug)))
        .classed('selected', (d) => d === v.selected)
        .classed('previewed', (d) => !!found && d.slug === v.preview.active)
      for (const d of nodes) {
        d.gone = !visibleNode(d)
        d.lit = (near && near.has(d.slug)) || (found && found.has(d.slug))
        d.dim = !d.lit && !!(near || found)
      }
      placeLabels()
      linkSel
        .classed('hidden-type', hiddenEnd)
        .classed('gone', (l) => !visibleLink(l))
        .classed('lit', (l) => visibleLink(l) && touches(l))
        .classed('dim', (l) => (focus && !touches(l)) || !!found)
      labelSel
        .classed('hidden-type', hiddenEnd)
        .classed('lit', (l) => visibleLink(l) && touches(l) && focus.slug !== HUB)
    }

    // ---- camera
    // Frame the figures on show (for the chosen year and filters) in the space
    // between the masthead and the controls.
    const fit = (animate = false) => {
      const w = innerWidth
      const h = innerHeight
      let [x0, x1, y0, y1] = [Infinity, -Infinity, Infinity, -Infinity]
      for (const n of nodes) {
        if (!visibleNode(n)) continue
        x0 = Math.min(x0, n.x)
        x1 = Math.max(x1, n.x)
        y0 = Math.min(y0, n.y)
        y1 = Math.max(y1, n.y)
      }
      const top = (rectOf('.masthead')?.bottom ?? 0) + 24
      const bottom = h - (rectOf(w > MOBILE ? '.timeline' : '.search')?.top ?? h) + 24
      const wide = w > MOBILE ? w - 120 : (w - 40) * 1.7 // on phones the sides may overflow; pan to see them
      const k = Math.min(wide / (x1 - x0 + 160), (h - top - bottom) / (y1 - y0 + 60), 1.1)
      const t = zoomIdentity
        .translate(w / 2 - ((x0 + x1) / 2) * k, top + (h - top - bottom) / 2 - ((y0 + y1) / 2) * k)
        .scale(k)
      ;(animate && !reduceMotion() ? svg.transition().duration(600) : svg).call(zoom.transform, t)
    }
    // Bring a node to the middle of the space left beside (or above) the reading panel.
    const panTo = (n) => {
      if (!n) return
      const desktop = innerWidth > MOBILE
      const head = rectOf('.masthead')?.bottom ?? 0
      const cx = (innerWidth - (desktop ? PANEL_WIDTH : 0)) / 2
      const cy = desktop ? (head + innerHeight - 100) / 2 : head + (innerHeight * 0.38 - head) / 2
      const k = Math.max(zoomTransform(svg.node()).k, 0.9)
      svg
        .transition()
        .duration(reduceMotion() ? 0 : 600)
        .call(zoom.transform, zoomIdentity.translate(cx - n.x * k, cy - n.y * k).scale(k))
    }

    // ---- input
    nodeSel
      .on('mouseenter', (e, d) => {
        v.hovered = d
        render()
      })
      .on('mouseleave', () => {
        v.hovered = null
        render()
      })
      .on('click', (e, d) => {
        e.stopPropagation()
        onSelectRef.current(d.slug)
      })
      .on('keydown', (e, d) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault()
          onSelectRef.current(d.slug)
        }
      })
    svg.on('click', () => {
      if (v.selected) onSelectRef.current(null)
    })

    const onResize = () => {
      if (!v.selected) fit()
    }
    const onFonts = () => {
      measure() // names are wider or narrower once the real typeface is in
      placeLabels()
      onResize() // and the masthead's height changes
    }
    addEventListener('resize', onResize)
    document.fonts?.ready.then(onFonts)

    api.current = { render, fit, panTo, bySlug }
    fit() // frame first, so names are placed for the zoom the map opens at
    render()

    return () => {
      sim.stop()
      cancelAnimationFrame(labelFrame)
      svg.on('.zoom', null).on('click', null)
      svg.interrupt()
      removeEventListener('resize', onResize)
      world.selectAll('*').remove()
      api.current = null
    }
  }, [graph])

  // Year slider, type and section filters
  useEffect(() => {
    view.current.year = year
    view.current.hiddenTypes = hiddenTypes
    view.current.hiddenSections = hiddenSections
    api.current?.render()
    // Reframe around what is now on show, unless someone is reading a figure.
    if (!view.current.selected) api.current?.fit(true)
  }, [year, hiddenTypes, hiddenSections])

  // Search preview
  useEffect(() => {
    view.current.preview = preview
    api.current?.render()
  }, [preview])

  // Selection: centre on the new node; when cleared, reframe the whole graph
  // once the full masthead has come back.
  const hadSelection = useRef(false)
  useEffect(() => {
    const n = (selectedSlug && api.current?.bySlug[selectedSlug]) || null
    view.current.selected = n
    view.current.hovered = null
    api.current?.render()
    if (n) {
      hadSelection.current = true
      api.current?.panTo(n)
      return
    }
    if (hadSelection.current) {
      hadSelection.current = false
      const t = setTimeout(() => api.current?.fit(true), 360)
      return () => clearTimeout(t)
    }
  }, [selectedSlug, graph])

  return (
    <svg
      id="graph"
      ref={svgRef}
      role="img"
      aria-label="Network of people, works, organizations and events connected to José Rizal"
    >
      <g className="world" ref={worldRef} />
    </svg>
  )
}
