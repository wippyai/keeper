import { describe, expect, it, vi } from 'vitest'
import { listPlugins } from '../plugins'

describe('keeper plugins', () => {
  it("come from Keeper's registry route", async () => {
    const get = vi.fn().mockResolvedValue({ data: { entries: [{ id: 'app:panel', kind: 'registry.entry', meta: { title: 'Panel', slot: 'changes.detail', url: '/p' } }] } })
    const plugins = await listPlugins({ get } as any)
    expect(get).toHaveBeenCalledWith('/api/v1/keeper/registry/entries', {
      params: { limit: 200, offset: 0, kind: 'registry.entry', 'meta.type': 'keeper.plugin' },
    })
    expect(plugins).toEqual([expect.objectContaining({ id: 'app:panel', name: 'panel', title: 'Panel', slot: 'changes.detail', url: '/p' })])
  })

  it('pass a failed request on to the page', async () => {
    const get = vi.fn().mockRejectedValue(new Error('Request failed'))
    await expect(listPlugins({ get } as any)).rejects.toThrow('Request failed')
  })
})
