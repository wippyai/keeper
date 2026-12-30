// @vitest-environment happy-dom
import { mount, flushPromises, config } from '@vue/test-utils'
import PrimeVue from 'primevue/config'
import { describe, expect, it, vi } from 'vitest'
import LoggerPage from '../logger.vue'

config.global.plugins = [PrimeVue]

const get = vi.hoisted(() => vi.fn())
const listeners = vi.hoisted(() => new Map<string, (evt: any) => void>())
vi.mock('@iconify/vue', () => ({ Icon: { name: 'Icon', template: '<i />' } }))
vi.mock('../../composables/useWippy', () => ({
  useApi: () => ({ get }),
  useWippy: () => ({ on: (topic: string, fn: (evt: any) => void) => { listeners.set(topic, fn); return () => listeners.delete(topic) } }),
}))

const counters = { debug: 0, info: 1, warn: 0, error: 0 }
const entry = (message: string, timestamp: number) => ({ timestamp, path: 'p', level: 0, message, logger_name: 'p', caller: '', fields: {} })

describe('log page', () => {
  it('puts a live batch above the loaded entries, newest on top, and updates the counters', async () => {
    get.mockImplementation((url: string) => Promise.resolve({ data: url.endsWith('/stats')
      ? { success: true, stats: { buffer_size: 10, stored_count: 1, total_received: 1, uptime_ns: 1, counters } }
      : { success: true, logs: [entry('loaded', 1)], total_count: 1, filtered: false, count: 1 } }))
    const wrapper = mount(LoggerPage, { global: { stubs: { PageHeader: true } } })
    await flushPromises()
    listeners.get('keeper.logs')!({ data: { entries: [entry('second', 2), entry('third', 3)], counters: { ...counters, info: 3 } } })
    await flushPromises()
    expect(wrapper.findAll('.log-msg').map(m => m.text())).toEqual(['third', 'second', 'loaded'])
    expect(wrapper.findAll('.counter-num').map(c => c.text())).toContain('3')
  })
})
