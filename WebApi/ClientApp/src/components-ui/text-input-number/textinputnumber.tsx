import type { InputHTMLAttributes } from 'react'
import { TextInput } from '../text-input/textinput'

export function TextInputNumber({
  step = 1,
  ...props
}: Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> & { nhan?: string; troGiup?: string; loi?: string }) {
  return <TextInput {...props} type="number" step={step} />
}
