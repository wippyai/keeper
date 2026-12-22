import type { ProxyApiInstance } from '../types'
import { listEntries } from './registry'

export interface KeeperPlugin {
  id: string
  name: string
  title: string
  description?: string
  url: string
  icon?: string
  slot: string
  props?: Record<string, unknown>
}

export async function listPlugins(api: ProxyApiInstance['api']): Promise<KeeperPlugin[]> {
  const { entries } = await listEntries(api, { kind: 'registry.entry', metaType: 'keeper.plugin' })
  return (entries || []).map(({ id, meta }) => ({
    id,
    name: meta?.name || id.split(':').pop() || id,
    title: meta?.title || meta?.name || id,
    description: meta?.description,
    url: meta?.url || '',
    icon: meta?.icon,
    slot: meta?.slot || 'generic',
    props: meta?.props,
  }))
}
