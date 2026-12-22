// @vitest-environment happy-dom
import { config, flushPromises, mount } from '@vue/test-utils'
import PrimeVue from 'primevue/config'
import { beforeEach, describe, expect, it, vi } from 'vitest'
import App from '../app.vue'

config.global.plugins = [PrimeVue]

const NOTICE = 'Keeper is available to administrators only.'

const mocks = vi.hoisted(() => ({ get: vi.fn(), route: { name: 'agents', fullPath: '/agents', query: {} } }))

vi.mock('@iconify/vue', () => ({ Icon: { name: 'Icon', template: '<i />' } }))
vi.mock('vue-router', () => ({ useRouter: () => ({ push: vi.fn() }), useRoute: () => mocks.route }))
vi.mock('../../composables/useWippy', () => ({
  useApi: () => ({ get: mocks.get, post: vi.fn(() => Promise.resolve({ data: { success: true } })) }),
  useConfig: () => ({}),
  useHost: () => ({ setContext: vi.fn(), logout: vi.fn() }),
  useWippy: () => ({ on: vi.fn(() => vi.fn()) }),
}))

const LOOKUP_FAILED = {
  success: false, code: 'KEEPER_ADMIN_LOOKUP_FAILED', error: 'Keeper could not check the administrator account',
}
const NOT_CONFIGURED = {
  success: false, code: 'KEEPER_CONFIG_EMPTY', error: 'Keeper configuration incomplete', details: { requirement: 'keeper:admin_scope' },
}

function answerKeeper(status: number, data: object = { success: false, error: 'Admin required' }) {
  mocks.get.mockImplementation((url: string) => {
    if (url.startsWith('/api/v1/keeper/') && status !== 200) {
      return Promise.reject({ response: { status, data }, message: 'Request failed' })
    }
    return Promise.resolve({ data: { success: true } })
  })
}

async function open(name: string) {
  mocks.route.name = name
  const wrapper = mount(App, { global: { stubs: { RouterView: { template: '<div class="page" />' } } } })
  await flushPromises()
  return wrapper
}

describe('Keeper for a user who is not an administrator', () => {
  beforeEach(() => { mocks.get.mockReset() })

  for (const name of ['dashboard', 'agents', 'changes', 'settings-registry', 'plugin']) {
    it(`says so in place of ${name}`, async () => {
      answerKeeper(403)
      const wrapper = await open(name)
      expect(wrapper.text()).toContain(NOTICE)
      expect(wrapper.find('.page').exists()).toBe(false)
      wrapper.unmount()
    })
  }

  for (const name of ['sessions', 'session-detail', 'workflow', 'dataflow-detail']) {
    it(`keeps ${name}, which shows the user's own work`, async () => {
      answerKeeper(403)
      const wrapper = await open(name)
      expect(wrapper.text()).not.toContain(NOTICE)
      expect(wrapper.find('.page').exists()).toBe(true)
      wrapper.unmount()
    })
  }

  for (const status of [200, 500, 503]) {
    it(`shows the page when Keeper answers ${status}`, async () => {
      answerKeeper(status)
      const wrapper = await open('agents')
      expect(wrapper.text()).not.toContain(NOTICE)
      expect(wrapper.find('.page').exists()).toBe(true)
      wrapper.unmount()
    })
  }

  for (const [data, line] of [
    [LOOKUP_FAILED, 'Keeper could not check the administrator account'],
    [NOT_CONFIGURED, 'Keeper configuration incomplete: keeper:admin_scope'],
  ] as const) {
    it(`shows "${line}" in place of the page`, async () => {
      answerKeeper(503, data)
      const wrapper = await open('agents')
      expect(wrapper.text()).toContain(line)
      expect(wrapper.text()).not.toContain(NOTICE)
      expect(wrapper.find('.page').exists()).toBe(false)
      wrapper.unmount()
    })

    it(`keeps the user's own sessions when Keeper answers "${line}"`, async () => {
      answerKeeper(503, data)
      const wrapper = await open('sessions')
      expect(wrapper.text()).not.toContain(line)
      expect(wrapper.find('.page').exists()).toBe(true)
      wrapper.unmount()
    })
  }
})
