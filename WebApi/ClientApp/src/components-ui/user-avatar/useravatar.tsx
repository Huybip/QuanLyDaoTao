import { useState } from 'react'
import { initials } from '../utils/utils'

export function UserAvatar({
  ten,
  src,
  kichThuoc = 'vua',
}: {
  ten: string
  src?: string | null
  kichThuoc?: 'nho' | 'vua' | 'lon'
}) {
  const [loiAnh, setLoiAnh] = useState(false)
  return (
    <span className={`ui-avatar ui-avatar-${kichThuoc}`} role="img" aria-label={ten} title={ten}>
      {src && !loiAnh
        ? <img src={src} alt="" onError={() => setLoiAnh(true)} />
        : <span aria-hidden="true">{initials(ten)}</span>}
    </span>
  )
}
