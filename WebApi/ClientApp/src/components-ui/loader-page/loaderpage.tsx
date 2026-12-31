export function LoaderPage({ thongBao = 'Đang tải dữ liệu...' }: { thongBao?: string }) {
  return (
    <div className="ui-loader" role="status" aria-live="polite">
      <span className="ui-spinner" aria-hidden="true" />
      <span>{thongBao}</span>
    </div>
  )
}
