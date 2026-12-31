export function NutSapXep({
  nhan,
  thuTu,
  onChange,
  disabled = false,
}: {
  nhan: string
  thuTu: 'asc' | 'desc' | null
  onChange: (thuTu: 'asc' | 'desc') => void
  disabled?: boolean
}) {
  const tiepTheo = thuTu === 'asc' ? 'desc' : 'asc'
  const moTa = thuTu === 'asc' ? 'đang tăng dần' : thuTu === 'desc' ? 'đang giảm dần' : 'chưa sắp xếp'

  return (
    <button
      type="button"
      className="ui-sort-button"
      aria-label={`Sắp xếp ${nhan}, ${moTa}`}
      aria-pressed={thuTu !== null}
      disabled={disabled}
      onClick={() => onChange(tiepTheo)}
    >
      {nhan}<span aria-hidden="true">{thuTu === 'asc' ? ' ↑' : thuTu === 'desc' ? ' ↓' : ' ↕'}</span>
    </button>
  )
}
