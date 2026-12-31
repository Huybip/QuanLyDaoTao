import { useEffect, useId, useRef, type ReactNode } from 'react'
import { classNames } from '../utils/utils'

export function Modal({
  mo,
  tieuDe,
  onDong,
  children,
  footer,
  className,
}: {
  mo: boolean
  tieuDe: string
  onDong: () => void
  children: ReactNode
  footer?: ReactNode
  className?: string
}) {
  const titleId = useId()
  const dialogRef = useRef<HTMLElement>(null)

  useEffect(() => {
    if (!mo) return
    const overflowCu = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    dialogRef.current?.focus()
    function dongEscape(e: KeyboardEvent) {
      if (e.key === 'Escape') onDong()
    }
    document.addEventListener('keydown', dongEscape)
    return () => {
      document.body.style.overflow = overflowCu
      document.removeEventListener('keydown', dongEscape)
    }
  }, [mo, onDong])

  if (!mo) return null
  return (
    <div className="ui-modal-backdrop" onMouseDown={e => { if (e.target === e.currentTarget) onDong() }}>
      <section
        ref={dialogRef}
        className={classNames('ui-modal', className)}
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
      >
        <header className="ui-modal-header">
          <h2 id={titleId}>{tieuDe}</h2>
          <button type="button" className="ui-modal-close" aria-label="Đóng hộp thoại" onClick={onDong}>×</button>
        </header>
        <div className="ui-modal-content">{children}</div>
        {footer && <footer className="ui-modal-actions">{footer}</footer>}
      </section>
    </div>
  )
}
