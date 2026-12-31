import type { SelectOption } from '../selectbox-base/selectboxbase'

export function ThanhLoc({
  options,
  selected,
  onChange,
  ariaLabel = 'Bộ lọc',
}: {
  options: readonly SelectOption[]
  selected: readonly string[]
  onChange: (selected: string[]) => void
  ariaLabel?: string
}) {
  function doiChon(value: string) {
    onChange(selected.includes(value) ? selected.filter(item => item !== value) : [...selected, value])
  }

  return (
    <div className="ui-filter-chips" role="group" aria-label={ariaLabel}>
      {options.map(option => (
        <button
          key={option.value}
          type="button"
          className={selected.includes(option.value) ? 'ui-filter-chip ui-filter-chip-active' : 'ui-filter-chip'}
          aria-pressed={selected.includes(option.value)}
          disabled={option.disabled}
          onClick={() => doiChon(option.value)}
        >
          {option.label}
        </button>
      ))}
    </div>
  )
}
