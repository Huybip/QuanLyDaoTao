import { useEffect, useRef, useState, type ReactNode } from 'react'
import { CheckIcon, ChevronDownIcon } from '@primer/octicons-react'

export type MucChon = {
  giaTri: string
  nhan: string
}

export function ChonMuc({
  ariaLabel,
  icon,
  giaTri,
  danhSach,
  onChange,
}: {
  ariaLabel: string
  icon?: ReactNode
  giaTri: string
  danhSach: MucChon[]
  onChange: (v: string) => void
}) {
  const [mo, setMo] = useState(false)
  const bocRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!mo) return
    function dongKhiBamNgoai(e: MouseEvent) {
      if (bocRef.current && !bocRef.current.contains(e.target as Node)) setMo(false)
    }
    function dongKhiEsc(e: KeyboardEvent) {
      if (e.key === 'Escape') setMo(false)
    }
    document.addEventListener('mousedown', dongKhiBamNgoai)
    document.addEventListener('keydown', dongKhiEsc)
    return () => {
      document.removeEventListener('mousedown', dongKhiBamNgoai)
      document.removeEventListener('keydown', dongKhiEsc)
    }
  }, [mo])

  const mucHienTai = danhSach.find(m => m.giaTri === giaTri) ?? danhSach[0]

  return (
    <div className="tq-chon-boc" ref={bocRef}>
      <button
        type="button"
        className={mo ? 'tq-chon-nut dang-mo' : 'tq-chon-nut'}
        aria-label={ariaLabel}
        aria-expanded={mo}
        aria-haspopup="listbox"
        onClick={() => setMo(v => !v)}
      >
        {icon && <span className="tq-chon-icon">{icon}</span>}
        <span className="tq-chon-nhan">{mucHienTai?.nhan ?? ''}</span>
        <ChevronDownIcon size={14} className={mo ? 'tq-chon-mui-ten xoay' : 'tq-chon-mui-ten'} />
      </button>

      {mo && danhSach.length > 0 && (
        <div className="tq-chon-menu" role="listbox" aria-label={ariaLabel}>
          {danhSach.map(m => {
            const dangChon = m.giaTri === giaTri
            return (
              <button
                key={m.giaTri}
                type="button"
                role="option"
                aria-selected={dangChon}
                className={dangChon ? 'tq-chon-muc dang-chon' : 'tq-chon-muc'}
                onClick={() => {
                  onChange(m.giaTri)
                  setMo(false)
                }}
              >
                <span>{m.nhan}</span>
                {dangChon && <CheckIcon size={14} />}
              </button>
            )
          })}
        </div>
      )}
    </div>
  )
}
