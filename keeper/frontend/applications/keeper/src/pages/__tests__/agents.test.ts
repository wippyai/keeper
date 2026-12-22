// @vitest-environment happy-dom
import { mount, flushPromises, config } from '@vue/test-utils'
import PrimeVue from 'primevue/config'
import { describe, expect, it, vi } from 'vitest'
import AgentsPage from '../agents.vue'

config.global.plugins = [PrimeVue]

const get = vi.hoisted(() => vi.fn())
vi.mock('@iconify/vue', () => ({ Icon: { name: 'Icon', template: '<i />' } }))
vi.mock('vue-router', () => ({ useRouter: () => ({ push: vi.fn() }), useRoute: () => ({ params: {}, query: {} }) }))
vi.mock('../../composables/useWippy', () => ({ useApi: () => ({ get }), useHost: () => ({}) }))

describe('agents page', () => {
  it('shows an agent with a faulty class beside the others and names the fault', async () => {
    get.mockResolvedValue({ data: { agents: [
      { id: 'app:first', title: 'First', class: ['public', 'chat', 'extra'], model: 'm', start_token: 't' },
      { id: 'app:second', title: 'Second', class: [], fault: 'class is one word or a list of words, got number', model: 'm', start_token: 't' },
    ] } })
    const wrapper = mount(AgentsPage, { global: { stubs: { PageHeader: true, EntryDetailPanel: true } } })
    await flushPromises()
    const rows = wrapper.findAll('.agent-row')
    expect(rows).toHaveLength(2)
    expect(rows[0].find('.agent-fault').exists()).toBe(false)
    expect(rows[1].text()).toContain('Second')
    expect(rows[1].find('.agent-fault').text()).toBe('class is one word or a list of words, got number')
  })
})
