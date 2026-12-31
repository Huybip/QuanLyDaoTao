import type { ReactNode } from 'react'
import { UserAvatar } from '../user-avatar/useravatar'

export function UserPanel({
  ten,
  email,
  vaiTro,
  avatar,
  children,
}: {
  ten: string
  email?: string
  vaiTro?: string
  avatar?: string | null
  children?: ReactNode
}) {
  return (
    <section className="ui-user-panel">
      <UserAvatar ten={ten} src={avatar} />
      <div className="ui-user-panel-info">
        <strong>{ten}</strong>
        {email && <span>{email}</span>}
        {vaiTro && <small>{vaiTro}</small>}
      </div>
      {children && <div className="ui-user-panel-actions">{children}</div>}
    </section>
  )
}
