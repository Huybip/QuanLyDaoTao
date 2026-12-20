export async function goi<T>(url: string, body?: object, method = body ? 'POST' : 'GET'): Promise<T> {
  const r = await fetch(url, {
    method, headers: body ? { 'Content-Type': 'application/json' } : undefined, body: body && JSON.stringify(body),
  })
  const kq = await r.json().catch(() => null)
  if (!r.ok || !kq?.is_success) throw new Error(kq?.message || (r.status === 401 ? 'Phiên đã hết, hãy tải lại trang để đăng nhập.' : 'Không thực hiện được.'))
  return kq.data as T
}
