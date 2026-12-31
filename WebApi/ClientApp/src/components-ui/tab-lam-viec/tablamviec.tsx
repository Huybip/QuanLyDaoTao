export type TabLamViecItem = { id: string; nhan: string; disabled?: boolean }

export function TabLamViec({
  tabs,
  giaTri,
  onChange,
  ariaLabel = 'Các mục',
}: {
  tabs: readonly TabLamViecItem[]
  giaTri: string
  onChange: (id: string) => void
  ariaLabel?: string
}) {
  return (
    <div className="ui-tabs" role="tablist" aria-label={ariaLabel}>
      {tabs.map(tab => (
        <button
          key={tab.id}
          type="button"
          role="tab"
          aria-selected={giaTri === tab.id}
          aria-controls={`${tab.id}-panel`}
          disabled={tab.disabled}
          className={giaTri === tab.id ? 'ui-tab ui-tab-active' : 'ui-tab'}
          onClick={() => onChange(tab.id)}
        >
          {tab.nhan}
        </button>
      ))}
    </div>
  )
}
