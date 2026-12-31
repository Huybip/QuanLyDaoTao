import { formatFileSize } from '../utils/utils'

export type TepDinhKem = {
  id: string | number
  ten: string
  url?: string
  kichThuoc?: number
}

export function TaiTepDinhKem({
  danhSach,
  onXoa,
}: {
  danhSach: readonly TepDinhKem[]
  onXoa?: (tep: TepDinhKem) => void
}) {
  if (!danhSach.length) return <p className="ui-attachments-empty">Chưa có tệp đính kèm.</p>
  return (
    <ul className="ui-attachments">
      {danhSach.map(tep => (
        <li key={tep.id}>
          <span className="ui-attachment-name">
            {tep.url ? <a href={tep.url} target="_blank" rel="noreferrer">{tep.ten}</a> : tep.ten}
            {tep.kichThuoc !== undefined && <small>{formatFileSize(tep.kichThuoc)}</small>}
          </span>
          {onXoa && <button type="button" aria-label={`Gỡ tệp ${tep.ten}`} onClick={() => onXoa(tep)}>Gỡ</button>}
        </li>
      ))}
    </ul>
  )
}
