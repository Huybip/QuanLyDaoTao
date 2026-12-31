import { useState } from 'react'
import type { CayLopNode } from '../types'

export function CayLopPhanCong({
  danhSach,
  idDangChon,
  onChon,
  ariaLabel = 'Cây lớp phân công',
}: {
  danhSach: readonly CayLopNode[]
  idDangChon?: number | string | null
  onChon: (node: CayLopNode) => void
  ariaLabel?: string
}) {
  const [dangMo, setDangMo] = useState<ReadonlySet<string>>(() => new Set())

  function doiTrangThai(id: number | string) {
    const key = String(id)
    setDangMo(current => {
      const next = new Set(current)
      if (next.has(key)) next.delete(key)
      else next.add(key)
      return next
    })
  }

  function veNode(node: CayLopNode) {
    const coCon = Boolean(node.children?.length)
    const mo = dangMo.has(String(node.id))
    const chon = idDangChon === node.id

    return (
      <li key={node.id} role="treeitem" aria-expanded={coCon ? mo : undefined} aria-selected={chon}>
        <div>
          <span className="cd-cay-lop-mui-ten">
            {coCon && (
              <button
                type="button"
                aria-label={`${mo ? 'Thu gọn' : 'Mở rộng'} ${node.ten}`}
                aria-expanded={mo}
                onClick={() => doiTrangThai(node.id)}
              >
                {mo ? '−' : '+'}
              </button>
            )}
          </span>
          <button
            type="button"
            className="cd-cay-lop-nut"
            aria-pressed={chon}
            onClick={() => onChon(node)}
          >
            {node.ma && <span className="cd-cay-lop-ma">{node.ma}</span>}
            <span>{node.ten}</span>
          </button>
        </div>
        {coCon && mo && <ul role="group">{node.children?.map(veNode)}</ul>}
      </li>
    )
  }

  return <ul className="cd-cay-lop" role="tree" aria-label={ariaLabel}>{danhSach.map(veNode)}</ul>
}
