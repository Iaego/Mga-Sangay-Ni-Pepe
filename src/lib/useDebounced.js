import { useEffect, useState } from 'react'

// Returns `value` once it has stopped changing for `delay` ms.
// Clearing to an empty value applies at once, so closing the search never lags.
export function useDebounced(value, delay = 200) {
  const [settled, setSettled] = useState(value)

  useEffect(() => {
    const t = setTimeout(() => setSettled(value), value === '' ? 0 : delay)
    return () => clearTimeout(t)
  }, [value, delay])

  return settled
}
