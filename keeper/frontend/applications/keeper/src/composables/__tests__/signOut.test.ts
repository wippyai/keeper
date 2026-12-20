import { describe, expect, it, vi } from 'vitest'
import { signOut } from '../signOut'

function setup(post: () => Promise<unknown>) {
  const order: string[] = []
  const api = { post: vi.fn(async () => { order.push('post'); return post() }) }
  const host = {
    logout: vi.fn(() => { order.push('host.logout') }),
    toast: vi.fn(),
  }
  return { api, host, order }
}

describe('Sign out', () => {
  it('revokes the session on the server before the host drops local state', async () => {
    const { api, host, order } = setup(async () => ({ data: { success: true } }))
    await signOut(api as never, host as never)
    expect(api.post).toHaveBeenCalledWith('/api/v1/user/logout')
    expect(order).toEqual(['post', 'host.logout'])
    expect(host.toast).not.toHaveBeenCalled()
  })

  it('tells the person and still signs out locally when revocation fails', async () => {
    const { api, host, order } = setup(async () => { throw { response: { status: 500 } } })
    await signOut(api as never, host as never)
    expect(order).toEqual(['post', 'host.logout'])
    expect(host.toast).toHaveBeenCalledTimes(1)
  })

  it('signs out quietly when the session is already refused', async () => {
    const { api, host, order } = setup(async () => { throw { response: { status: 401 } } })
    await signOut(api as never, host as never)
    expect(order).toEqual(['post', 'host.logout'])
    expect(host.toast).not.toHaveBeenCalled()
  })
})
