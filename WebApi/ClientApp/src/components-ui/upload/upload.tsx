import { useRef, useState, type DragEvent, type ChangeEvent } from 'react'

export function Upload({
  onFiles,
  accept,
  multiple = false,
  disabled = false,
  nhan = 'Chọn tệp',
}: {
  onFiles: (files: File[]) => void
  accept?: string
  multiple?: boolean
  disabled?: boolean
  nhan?: string
}) {
  const inputRef = useRef<HTMLInputElement>(null)
  const [keoTha, setKeoTha] = useState(false)

  function gui(files: FileList | null) {
    if (!files) return
    const danhSach = Array.from(files)
    onFiles(multiple ? danhSach : danhSach.slice(0, 1))
  }

  function chonTep(e: ChangeEvent<HTMLInputElement>) {
    gui(e.target.files)
    e.target.value = ''
  }

  function thaTep(e: DragEvent<HTMLDivElement>) {
    e.preventDefault()
    setKeoTha(false)
    if (!disabled) gui(e.dataTransfer.files)
  }

  return (
    <div
      className={keoTha ? 'ui-upload ui-upload-dragging' : 'ui-upload'}
      onDragEnter={e => { e.preventDefault(); if (!disabled) setKeoTha(true) }}
      onDragOver={e => e.preventDefault()}
      onDragLeave={e => { if (e.currentTarget === e.target) setKeoTha(false) }}
      onDrop={thaTep}
    >
      <input ref={inputRef} type="file" className="ui-upload-input" accept={accept} multiple={multiple} disabled={disabled} onChange={chonTep} />
      <span>Kéo thả tệp vào đây hoặc</span>
      <button type="button" className="ui-button ui-button-vien ui-button-vua" onClick={() => inputRef.current?.click()} disabled={disabled}>{nhan}</button>
    </div>
  )
}
