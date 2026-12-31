export function TimKiemSinhVien({
  giaTri,
  onChange,
  ariaLabel = 'Tìm sinh viên',
  placeholder = 'Tìm theo mã hoặc họ tên',
  disabled = false,
}: {
  giaTri: string
  onChange: (tuKhoa: string) => void
  ariaLabel?: string
  placeholder?: string
  disabled?: boolean
}) {
  return (
    <span className="cd-search">
      <input
        type="search"
        aria-label={ariaLabel}
        placeholder={placeholder}
        value={giaTri}
        disabled={disabled}
        onChange={e => onChange(e.target.value)}
      />
      {giaTri && !disabled && (
        <button
          type="button"
          className="cd-search-clear"
          aria-label="Xóa từ khóa tìm kiếm"
          onClick={() => onChange('')}
        >
          Xóa
        </button>
      )}
    </span>
  )
}
