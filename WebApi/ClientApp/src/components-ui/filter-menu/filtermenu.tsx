import { useEffect, useRef, useState } from 'react'
import type { SelectOption } from '../selectbox-base/selectboxbase'

export function FilterMenu({
  options,
  selected,
  onChange,
  nhan = 'Bộ lọc',
  disabled = false,
}: {
  options: readonly SelectOption[]
  selected: readonly string[]
  onChange: (selected: string[]) => void
  nhan?: string
  disabled?: boolean
}) {
  const [mo, setMo] = useState(false)
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!mo) return
    function dongNgoai(e: MouseEvent) {
      if (e.target instanceof Node && ref.current && !ref.current.contains(e.target)) setMo(false)
    }
    function dongEscape(e: KeyboardEvent) {
      if (e.key === 'Escape') setMo(false)
    }
    document.addEventListener('mousedown', dongNgoai)
    document.addEventListener('keydown', dongEscape)
    return () => {
      document.removeEventListener('mousedown', dongNgoai)
      document.removeEventListener('keydown', dongEscape)
    }
  }, [mo])

  function doiChon(value: string, checked: boolean) {
    onChange(checked ? [...new Set([...selected, value])] : selected.filter(item => item !== value))
  }

  return (
    <div className="ui-filter-menu" ref={ref}>
      <button type="button" className="ui-button ui-button-vien ui-button-vua" aria-expanded={mo} onClick={() => setMo(v => !v)} disabled={disabled}>
        {nhan}{selected.length > 0 && <span className="ui-filter-count">{selected.length}</span>}
      </button>
      {mo && (
        <div className="ui-filter-popover" role="group" aria-label={nhan}>
          {options.map(option => (
            <label key={option.value} className="ui-filter-option">
              <input
                type="checkbox"
                checked={selected.includes(option.value)}
                disabled={option.disabled}
                onChange={e => doiChon(option.value, e.target.checked)}
              />
              {option.label}
            </label>
          ))}
          {!options.length && <span className="ui-filter-empty">Không có lựa chọn.</span>}
        </div>
      )}
    </div>
  )
}
