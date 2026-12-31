export function ThemeModeSwitch({
  dark,
  onChange,
  nhan = 'Chế độ tối',
  disabled = false,
}: {
  dark: boolean
  onChange: (dark: boolean) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <button
      type="button"
      className="ui-theme-switch"
      role="switch"
      aria-checked={dark}
      disabled={disabled}
      onClick={() => onChange(!dark)}
    >
      <span className="ui-theme-track" aria-hidden="true"><span /></span>
      <span>{nhan}</span>
    </button>
  )
}
