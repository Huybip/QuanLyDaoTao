export function PlaceHolder({
  dong = 3,
  chieuRong = '100%',
}: {
  dong?: number
  chieuRong?: string | number
}) {
  const soDong = Math.max(0, Math.floor(dong))
  return (
    <div className="ui-placeholder" style={{ width: chieuRong }} aria-hidden="true">
      {Array.from({ length: soDong }, (_, index) => (
        <span key={index} style={{ width: index === soDong - 1 ? '62%' : '100%' }} />
      ))}
    </div>
  )
}
