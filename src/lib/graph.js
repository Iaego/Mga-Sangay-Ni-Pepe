export const FIRST_YEAR = 1861
export const LAST_YEAR = 1896
// The slider's last stop: every link, including undated ones and those after 1896
// (the retraction controversy, Virchow's eulogy).
export const ALL_YEARS = LAST_YEAR + 1
export const HUB = 'rizal'

export const TYPES = [
  { key: 'person', plural: 'People', single: 'Person' },
  { key: 'work', plural: 'Works', single: 'Work' },
  { key: 'organization', plural: 'Circles', single: 'Organization' },
  { key: 'event', plural: 'Events', single: 'Event' },
]
export const typeOf = (key) => TYPES.find((t) => t.key === key)

// One section per seed file in src/database/seeds, by the entity's category.
// A category no section lists (a new seed file) gets a section of its own.
const SECTIONS = [
  { key: 'works', label: 'Rizal and his works', file: '01', categories: ['core', 'works', 'personal'] },
  { key: 'propaganda', label: 'Propaganda Movement', file: '02', categories: ['propaganda_movement'] },
  { key: 'friends', label: 'Friends and scholars', file: '03', categories: ['friends_and_scholars'] },
  { key: 'freemasonry', label: 'Freemasonry', file: '04', categories: ['freemasonry'] },
  { key: 'revolution', label: 'Revolution and La Liga', file: '05', categories: ['revolution', 'la_liga'] },
  { key: 'retraction', label: 'The retraction', file: '06', categories: ['retraction'] },
  { key: 'trial', label: 'Trial and execution', file: '07', categories: ['trial_and_execution'] },
  { key: 'family', label: 'Family', file: '08', categories: ['family'] },
  { key: 'uncles', label: 'Uncles', file: '09', categories: ['uncles'] },
  { key: 'teachers', label: 'Teachers and mentors', file: '10', categories: ['teachers_and_mentors'] },
  { key: 'influences', label: 'Influences', file: '11', categories: ['influences'] },
  { key: 'romance', label: 'Romantic partners', file: '12', categories: ['romance'] },
  { key: 'essays', label: 'Essays and letters', file: '13', categories: ['essays_and_letters'] },
]
const SECTION_OF_CATEGORY = Object.fromEntries(SECTIONS.flatMap((s) => s.categories.map((c) => [c, s.key])))
const sectionKeyOf = (category) => SECTION_OF_CATEGORY[category] ?? `other:${category}`

// The sections present in the data, in seed order, each with its node count.
function sectionsOf(nodes) {
  const count = {}
  for (const n of nodes) count[n.section] = (count[n.section] ?? 0) + 1
  const extra = Object.keys(count)
    .filter((k) => k.startsWith('other:'))
    .map((k) => {
      const c = k.slice(6).replace(/_/g, ' ')
      return { key: k, label: c.charAt(0).toUpperCase() + c.slice(1), categories: [k.slice(6)] }
    })
  return [...SECTIONS, ...extra].filter((s) => count[s.key]).map((s) => ({ ...s, count: count[s.key] }))
}

// Hidden by the type or section filters. Rizal, the hub, is never hidden.
export const isFiltered = (n, hiddenTypes, hiddenSections) =>
  n.slug !== HUB && (hiddenTypes.has(n.type) || hiddenSections.has(n.section))

// One outline per type: person = circle, work = square (a page),
// organization = hexagon, event = diamond.
export function shapePath(type, r) {
  if (type === 'person') return `M${-r},0a${r},${r} 0 1,0 ${2 * r},0a${r},${r} 0 1,0 ${-2 * r},0`
  if (type === 'work') {
    const s = r * 0.9
    return `M${-s},${-s}H${s}V${s}H${-s}Z`
  }
  if (type === 'event') {
    const s = r * 1.25
    return `M0,${-s}L${s},0L0,${s}L${-s},0Z`
  }
  const pts = Array.from({ length: 6 }, (_, i) => {
    const a = (Math.PI / 3) * i + Math.PI / 6
    return `${Math.cos(a) * r * 1.1},${Math.sin(a) * r * 1.1}`
  })
  return `M${pts.join('L')}Z`
}

export function lifespan(n) {
  if (!n.start_year) return ''
  return n.end_year && n.end_year !== n.start_year ? `${n.start_year}–${n.end_year}` : `${n.start_year}`
}

export const linkShownAt = (l, year) => year === ALL_YEARS || (l.year != null && l.year <= year)
export const nodeShownAt = (n, year) => year === ALL_YEARS || n.first <= year

// Turns the API's rows into nodes and links (ends as slugs).
// Each node also gets its degree, the first dated year it joins the network
// (Infinity if all its links are undated), and a radius.
export function buildGraph({ entities, relationships, sources = [] }) {
  const nodes = entities.map((e) => ({
    ...e,
    section: sectionKeyOf(e.category),
    deg: 0,
    first: e.slug === HUB ? FIRST_YEAR : Infinity,
  }))
  const bySlug = Object.fromEntries(nodes.map((n) => [n.slug, n]))
  const links = relationships.map((r) => ({ ...r }))
  for (const l of links) {
    for (const slug of [l.source, l.target]) {
      const n = bySlug[slug]
      if (!n) throw new Error(`Relationship refers to unknown entity "${slug}"`)
      n.deg++
      if (l.year != null) n.first = Math.min(n.first, l.year)
    }
  }
  for (const n of nodes) n.r = n.slug === HUB ? 26 : 6 + Math.sqrt(n.deg) * 3.2
  const sourcesById = Object.fromEntries(sources.map((src) => [src.id, src]))
  return { nodes, links, bySlug, sourcesById, sections: sectionsOf(nodes) }
}
