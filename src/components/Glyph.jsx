import { shapePath } from '../lib/graph.js'

// Small outline of a node type, used in the legend, search results and panel.
export default function Glyph({ type }) {
  return (
    <svg className="glyph" viewBox="-7 -7 14 14" aria-hidden="true">
      <path d={shapePath(type, 5.5)} />
    </svg>
  )
}
