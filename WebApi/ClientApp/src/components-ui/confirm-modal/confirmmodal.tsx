import type { ReactNode } from 'react'
import { AppButton } from '../app-button/appbutton'
import { Button } from '../button/button'
import { Modal } from '../modal/modal'

export function ConfirmModal({
  mo,
  tieuDe = 'Xác nhận thao tác',
  noiDung,
  dongY = 'Xác nhận',
  huy = 'Hủy',
  dangXuLy = false,
  onDong,
  onXacNhan,
}: {
  mo: boolean
  tieuDe?: string
  noiDung: ReactNode
  dongY?: string
  huy?: string
  dangXuLy?: boolean
  onDong: () => void
  onXacNhan: () => void
}) {
  return (
    <Modal mo={mo} tieuDe={tieuDe} onDong={onDong}>
      <div className="ui-confirm-body">{noiDung}</div>
      <footer className="ui-modal-actions">
        <Button onClick={onDong} disabled={dangXuLy}>{huy}</Button>
        <AppButton onClick={onXacNhan} dangTai={dangXuLy}>{dongY}</AppButton>
      </footer>
    </Modal>
  )
}
