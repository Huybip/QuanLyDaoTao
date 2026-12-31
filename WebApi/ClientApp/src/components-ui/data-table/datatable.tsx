import type { ReactNode } from 'react'

export type DataTableColumn<T> = {
  key: string
  tieuDe: string
  render: (dong: T) => ReactNode
  canLe?: 'trai' | 'giua' | 'phai'
}

export function DataTable<T>({
  columns,
  rows,
  rowKey,
  emptyMessage = 'Không có dữ liệu.',
  caption,
}: {
  columns: readonly DataTableColumn<T>[]
  rows: readonly T[]
  rowKey: (row: T) => string | number
  emptyMessage?: string
  caption?: string
}) {
  return (
    <div className="ui-table-wrap">
      <table className="ui-table">
        {caption && <caption>{caption}</caption>}
        <thead>
          <tr>{columns.map(column => (
            <th key={column.key} scope="col" className={column.canLe ? `ui-align-${column.canLe}` : undefined}>{column.tieuDe}</th>
          ))}</tr>
        </thead>
        <tbody>
          {rows.map(row => (
            <tr key={rowKey(row)}>
              {columns.map(column => (
                <td key={column.key} className={column.canLe ? `ui-align-${column.canLe}` : undefined}>{column.render(row)}</td>
              ))}
            </tr>
          ))}
          {!rows.length && <tr><td className="ui-table-empty" colSpan={Math.max(columns.length, 1)}>{emptyMessage}</td></tr>}
        </tbody>
      </table>
    </div>
  )
}
