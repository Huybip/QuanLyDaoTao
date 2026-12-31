export function HighlightText({
  text,
  tuKhoa,
}: {
  text: string
  tuKhoa: string
}) {
  if (!tuKhoa) return <>{text}</>
  const escaped = tuKhoa.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
  const parts = text.split(new RegExp(`(${escaped})`, 'ig'))
  return (
    <>
      {parts.map((part, index) => (
        part.toLocaleLowerCase() === tuKhoa.toLocaleLowerCase()
          ? <mark key={index}>{part}</mark>
          : <span key={index}>{part}</span>
      ))}
    </>
  )
}
