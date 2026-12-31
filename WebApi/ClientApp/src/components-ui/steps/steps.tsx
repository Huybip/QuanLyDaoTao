export type StepItem = { id: string; nhan: string; moTa?: string }

export function Steps({
  cacBuoc,
  buocHienTai,
  ariaLabel = 'Các bước thực hiện',
}: {
  cacBuoc: readonly StepItem[]
  buocHienTai: number
  ariaLabel?: string
}) {
  return (
    <ol className="ui-steps" aria-label={ariaLabel}>
      {cacBuoc.map((buoc, index) => {
        const hoanTat = index < buocHienTai
        const hienTai = index === buocHienTai
        return (
          <li key={buoc.id} className={hoanTat ? 'ui-step ui-step-done' : hienTai ? 'ui-step ui-step-current' : 'ui-step'} aria-current={hienTai ? 'step' : undefined}>
            <span className="ui-step-index">{hoanTat ? '✓' : index + 1}</span>
            <span className="ui-step-copy">
              <strong>{buoc.nhan}</strong>
              {buoc.moTa && <small>{buoc.moTa}</small>}
            </span>
          </li>
        )
      })}
    </ol>
  )
}
