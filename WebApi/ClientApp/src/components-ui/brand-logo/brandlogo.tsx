import type { ReactNode } from 'react'

export function BrandLogo({
  ten = 'ESSOFT',
  moTa,
  bieuTuong,
}: {
  ten?: string
  moTa?: string
  bieuTuong?: ReactNode
}) {
  return (
    <span className="ui-brand">
      <span className="ui-brand-mark" aria-hidden="true">{bieuTuong ?? ten.slice(0, 1)}</span>
      <span className="ui-brand-copy">
        <strong>{ten}</strong>
        {moTa && <small>{moTa}</small>}
      </span>
    </span>
  )
}
