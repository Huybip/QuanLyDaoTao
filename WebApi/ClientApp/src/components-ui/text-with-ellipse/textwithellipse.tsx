import type { CSSProperties } from 'react'

export function TextWithEllipse({
  children,
  maxWidth = '100%',
}: {
  children: string
  maxWidth?: CSSProperties['maxWidth']
}) {
  return <span className="ui-ellipsis" style={{ maxWidth }} title={children}>{children}</span>
}
