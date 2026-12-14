// @vitest-environment happy-dom
import { mount, flushPromises, config } from '@vue/test-utils'
import PrimeVue from 'primevue/config'
config.global.plugins = [PrimeVue]

import { describe, expect, it, vi } from 'vitest'
import HubInstallDialog from '../HubInstallDialog.vue'

vi.mock('@iconify/vue', () => ({Icon: {name: 'Icon', template: '<span />'}}))

const api = vi.hoisted(() => ({post: vi.fn(), get: vi.fn()}))
vi.mock('../../../composables/useWippy', () => ({useApi: () => api}))
vi.mock('../../../api/registry', () => ({listEntries: vi.fn().mockResolvedValue({entries: []}), kindIcon: () => 'tabler:box'}))

function plan(value = '', reason?: string) {
  return {success: true, dependency: {id: 'app.deps:example'},
    graph: [{module: 'acme/example', depth: 0}], missing_requirements: value ? [] : ['acme.example:scope'], applicable: !!value,
    requirements: [{name: 'scope', full_id: 'acme.example:scope', parameter_name: 'acme.example:scope', module: 'acme/example',
      expected_kind: 'security.scope', required: true, missing: !value, value,
      value_source: value ? 'llm' : 'empty', choice_reason: reason,
      suggestions: [{value: 'host:primary'}, {value: 'host:secondary'}]}],
    install_payload: {component: 'acme/example', parameters: value ? [{name: 'acme.example:scope', value}] : []}}
}

function transitivePlan(value = '', reason?: string) {
  return {success: true, dependency: {id: 'app.deps:example'},
    graph: [{module: 'acme/example', depth: 0}, {module: 'acme/child', depth: 1, parent: 'acme/example'}],
    missing_requirements: value ? [] : ['acme.child:scope'], applicable: !!value,
    requirements: [{name: 'scope', full_id: 'acme.child:scope', parameter_name: 'acme.child:scope', module: 'acme/child',
      transitive: true, expected_kind: 'security.scope', required: true, missing: !value, value,
      value_source: value ? 'llm' : 'empty', choice_reason: reason,
      suggestions: [{value: 'host:primary'}, {value: 'host:secondary'}]}],
    install_payload: {component: 'acme/example',
      requirement_bindings: value ? [{name: 'acme.child:scope', value}] : []}}
}

async function open() {
  api.get.mockImplementation(async (url: string) => ({data: url.includes('/registry/') ? {entries: [], kinds: []} : {dependencies: [], modules: []}}))
  const wrapper = mount(HubInstallDialog, {props: {modelValue: false, component: 'acme/example'},
    global: {stubs: {Teleport: true, Icon: true}}})
  await wrapper.setProps({modelValue: true})
  await flushPromises()
  return wrapper
}

describe('Hub install Fill gaps review', () => {
  it('blocks dismissal during apply and closes the modal after a successful install', async () => {
    let completeInstall!: (value: any) => void
    api.post.mockReset().mockImplementation(async (url: string) => {
      if (url.endsWith('/install')) return new Promise(resolve => { completeInstall = resolve })
      return {data: plan('host:primary')}
    })
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await wrapper.findAll('button').find(b => b.text() === 'Install')!.trigger('click')
    await flushPromises()
    expect(wrapper.findAll('button').find(b => b.text() === 'Cancel')!.attributes('disabled')).toBeDefined()
    expect(wrapper.emitted('update:modelValue')).toBeUndefined()
    completeInstall({data: {success: true}})
    await flushPromises()
    expect(wrapper.emitted('installed')).toEqual([['acme/example', []]])
    expect(wrapper.emitted('update:modelValue')).toEqual([[false]])
    wrapper.unmount()
  })
  it('passes observer warnings from an applied install to the page', async () => {
    const warning = {observer: 'acme.security:observer', message: 'scope projection did not finish'}
    api.post.mockReset().mockImplementation(async (url: string) =>
      url.endsWith('/install') ? {data: {success: true, warnings: [warning]}} : {data: plan('host:primary')})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await wrapper.findAll('button').find(b => b.text() === 'Install')!.trigger('click')
    await flushPromises()
    expect(wrapper.emitted('installed')).toEqual([['acme/example', [warning]]])
    expect(wrapper.emitted('update:modelValue')).toEqual([[false]])
    wrapper.unmount()
  })
  it('keeps an unchanged reviewed plan current when the requirement input loses focus before AI suggestion', async () => {
    api.post.mockReset().mockImplementation(async (url: string) => ({data:
      url.endsWith('/fill-gaps') ? plan('host:secondary', 'Secondary serves this audience.') : plan()}))
    const wrapper = await open()
    await wrapper.findComponent({name: 'RequirementValueInput'}).find('input').trigger('blur')
    await flushPromises()
    expect(api.post).toHaveBeenCalledTimes(1)
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/fill-gaps',
      expect.objectContaining({requirement_ids: ['acme.example:scope']}))
    expect(wrapper.text()).toContain('Secondary serves this audience.')
    wrapper.unmount()
  })
  it('fills only on click, shows the reason, keeps values editable, and waits for apply', async () => {
    api.post.mockReset().mockImplementation(async (url: string) => ({data:
      url.endsWith('/fill-gaps') ? plan('host:secondary', 'Secondary serves this audience.') : plan(api.post.mock.calls.slice(-1)[0]?.[1]?.parameters?.[0]?.value || '')}))
    const wrapper = await open()
    expect(api.post).toHaveBeenCalledTimes(1)
    const fill = wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!
    expect(fill).toBeDefined()
    await fill.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/fill-gaps', expect.objectContaining({component: 'acme/example'}))
    expect(wrapper.text()).toContain('Secondary serves this audience.')
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    await wrapper.findAll('button').find(b => b.text() === 'Accept suggestion')!.trigger('click')
    await flushPromises()
    const input = wrapper.findComponent({name: 'RequirementValueInput'})
    expect(input.props('modelValue')).toBe('host:secondary')
    input.vm.$emit('update:model-value', 'host:primary')
    await flushPromises()
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('host:primary')
    expect(api.post.mock.calls.some(([url]) => url.endsWith('/install'))).toBe(false)
    wrapper.unmount()
  })

  it('keeps Apply blocked when the model leaves a required gap', async () => {
    api.post.mockReset().mockResolvedValue({data: plan()})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    const install = wrapper.findAll('button').find(b => b.text() === 'Install')!
    expect(install.attributes('disabled')).toBeDefined()
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    wrapper.unmount()
  })

  it('reviews an editable transitive fill, replans it on commit, and includes it only in the reviewed install', async () => {
    api.post.mockReset().mockImplementation(async (url: string, payload?: any) => {
      if (url.endsWith('/fill-gaps')) return {data: transitivePlan('host:secondary', 'Secondary serves this audience.')}
      if (url.endsWith('/plan')) {
        const selected = payload?.requirement_bindings?.[0]?.value || ''
        return {data: transitivePlan(selected)}
      }
      if (url.endsWith('/install')) return {data: {success: true}}
      throw new Error(`Unexpected endpoint ${url}`)
    })
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()

    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    await wrapper.findAll('button').find(b => b.text() === 'Accept all')!.trigger('click')
    await flushPromises()

    let input = wrapper.findComponent({name: 'RequirementValueInput'})
    expect(input.props('modelValue')).toBe('host:secondary')
    input.vm.$emit('update:model-value', 'host:primary')
    input.vm.$emit('commit')
    await flushPromises()

    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/plan', expect.objectContaining({
      requirement_bindings: [{name: 'acme.child:scope', value: 'host:primary'}],
    }))
    input = wrapper.findComponent({name: 'RequirementValueInput'})
    expect(input.props('modelValue')).toBe('host:primary')

    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await wrapper.findAll('button').find(b => b.text() === 'Install')!.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/install', expect.objectContaining({
      requirement_bindings: [{name: 'acme.child:scope', value: 'host:primary'}],
    }))
    wrapper.unmount()
  })

  it('installs typed false and zero values exactly as the plan payload carries them', async () => {
    const payload = {id: 'app.deps:example', component: 'acme/example', migration_policy: 'up',
      parameters: [{name: 'acme.example:enabled', value: false}, {name: 'acme.example:count', value: 0}]}
    api.post.mockReset().mockImplementation(async (url: string) => {
      if (url.endsWith('/install')) return {data: {success: true}}
      return {data: {...plan('host:primary'), install_payload: payload, requirements: [
        {name: 'enabled', full_id: 'acme.example:enabled', parameter_name: 'acme.example:enabled',
          module: 'acme/example', expected_type: 'boolean', required: true, value: false},
        {name: 'count', full_id: 'acme.example:count', parameter_name: 'acme.example:count',
          module: 'acme/example', expected_type: 'integer', required: true, value: 0},
      ]}}
    })
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await wrapper.findAll('button').find(b => b.text() === 'Install')!.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/install', payload)
    wrapper.unmount()
  })

  it('hides AI when no gaps remain and shows the final bindings', async () => {
    api.post.mockReset().mockResolvedValue({data: plan('host:primary')})
    const wrapper = await open()
    expect(wrapper.findAll('button').some(b => b.text() === 'Suggest with AI')).toBe(false)
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('host:primary')
    wrapper.unmount()
  })

  it('requests exactly unfilled rows and keeps proposals pending until accepted', async () => {
    api.post.mockReset().mockImplementation(async (url: string) => ({data:
      url.endsWith('/fill-gaps') ? plan('host:secondary', 'A valid candidate.') : plan()}))
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/fill-gaps', expect.objectContaining({
      requirement_ids: ['acme.example:scope'],
    }))
    expect(wrapper.text()).toContain('AI')
    expect(wrapper.text()).toContain('host:secondary')
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    await wrapper.findAll('button').find(b => b.text() === 'Reject suggestion')!.trigger('click')
    expect(wrapper.text()).not.toContain('A valid candidate.')
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    expect(api.post.mock.calls.some(([url]) => url.endsWith('/install'))).toBe(false)
    wrapper.unmount()
  })

  it('lets the user edit a pending suggestion and validates the edited value', async () => {
    api.post.mockReset().mockImplementation(async (url: string, payload?: any) => ({data:
      url.endsWith('/fill-gaps') ? plan('host:secondary', 'A valid candidate.') : plan(payload?.parameters?.[0]?.value || '')}))
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    await wrapper.findAll('button').find(b => b.text() === 'Edit suggestion')!.trigger('click')
    const input = wrapper.findComponent({name: 'RequirementValueInput'})
    input.vm.$emit('update:model-value', 'host:primary')
    input.vm.$emit('commit')
    await flushPromises()
    expect(input.props('modelValue')).toBe('host:primary')
    expect(wrapper.text()).not.toContain('A valid candidate.')
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/plan', expect.objectContaining({
      parameters: [{name: 'acme.example:scope', value: 'host:primary'}],
    }))
    wrapper.unmount()
  })

  it.each(['UNAVAILABLE', 'INVALID_CHOICE'])('explains %s without disabling manual input', async code => {
    const failed = plan()
    Object.assign(failed.requirements[0], {resolution_error: {code, message: 'Configure a fast model or select a value manually.'}})
    api.post.mockReset().mockResolvedValue({data: failed})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('Configure a fast model')
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('disabled')).not.toBe(true)
    wrapper.unmount()
  })

  it('explains failed requests and preserves the manual plan', async () => {
    api.post.mockReset().mockImplementation(async (url: string) => {
      if (url.endsWith('/fill-gaps')) throw new Error('Model service unavailable')
      return {data: plan()}
    })
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('Model service unavailable')
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('')
    wrapper.unmount()
  })

  it.each(['/plan', '/fill-gaps'])('surfaces typed native failures from %s without applying', async endpoint => {
    const failure = {response: {data: {code: 'Internal', error: 'Failed to expand changeset',
      details: {cause: '<script>unresolved requirement</script>'}}}}
    api.post.mockReset().mockImplementation(async (url: string) => {
      if (url.endsWith(endpoint)) throw failure
      return {data: plan()}
    })
    const wrapper = await open()
    if (endpoint === '/fill-gaps') {
      await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
      await flushPromises()
    }
    const alert = wrapper.find('[role="alert"]')
    expect(alert.exists()).toBe(true)
    expect(alert.text()).toContain('Internal: Failed to expand changeset')
    expect(alert.find('summary').text()).toBe('Error details')
    expect(alert.find('pre').text()).toContain('<script>unresolved requirement</script>')
    expect(alert.find('script').exists()).toBe(false)
    expect(wrapper.findAll('button').find(b => b.text() === 'Install')!.attributes('disabled')).toBeDefined()
    expect(api.post.mock.calls.some(([url]) => url.endsWith('/install'))).toBe(false)
    if (endpoint === '/fill-gaps') {
      expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('disabled')).not.toBe(true)
    }
    wrapper.unmount()
  })

  it('keeps install disabled after a plan error', async () => {
    api.post.mockReset().mockRejectedValue(new Error('Plan unavailable'))
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(wrapper.findAll('button').find(b => b.text() === 'Install')!.attributes('disabled')).toBeDefined()
    wrapper.unmount()
  })

  it('ignores an AI response arriving after a manual edit', async () => {
    let resolve: (value: unknown) => void = () => {}
    api.post.mockReset().mockImplementation(async (url: string) => url.endsWith('/fill-gaps')
      ? new Promise(r => {resolve = r}) : {data: plan()})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    wrapper.findComponent({name: 'RequirementValueInput'}).vm.$emit('update:model-value', 'host:primary')
    resolve({data: plan('host:secondary', 'Stale suggestion')})
    await flushPromises()
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('host:primary')
    expect(wrapper.text()).not.toContain('Stale suggestion')
    wrapper.unmount()
  })


  it('accepts one row while retaining other pending suggestions', async () => {
    const two = (first = '', second = '', ai = false) => ({...plan(first), requirements: [
      {...plan(first).requirements[0], value_source: ai && first ? 'llm' : 'provided', choice_reason: ai ? 'First reason' : undefined},
      {...plan(second).requirements[0], name: 'other', full_id: 'acme.example:other', parameter_name: 'acme.example:other',
        value_source: ai && second ? 'llm' : 'provided', choice_reason: ai ? 'Second reason' : undefined},
    ]})
    api.post.mockReset().mockImplementation(async (url: string, payload?: any) => ({data: url.endsWith('/fill-gaps')
      ? two('host:primary', 'host:secondary', true)
      : two(payload?.parameters?.find((p: any) => p.name === 'acme.example:scope')?.value,
            payload?.parameters?.find((p: any) => p.name === 'acme.example:other')?.value)}))
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    await wrapper.findAll('button').find(b => b.text() === 'Accept suggestion')!.trigger('click')
    await flushPromises()
    expect(wrapper.findAll('button').filter(b => b.text() === 'Accept suggestion')).toHaveLength(1)
    expect(wrapper.text()).toContain('Second reason')
    wrapper.unmount()
  })

  it('refreshes the plan after changing the migration decision', async () => {
    api.post.mockReset().mockResolvedValue({data: plan('host:primary')})
    const wrapper = await open()
    await wrapper.find('input[type="checkbox"]').setValue(false)
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith('/api/v1/keeper/hub/dependencies/plan', expect.objectContaining({
      run_migrations: false, migration_policy: 'none',
    }))
    wrapper.unmount()
  })

  it('ignores an older plan response after a newer plan completes', async () => {
    let resolve: (value: unknown) => void = () => {}
    let count = 0
    api.post.mockReset().mockImplementation(async () => {
      count++
      if (count === 2) return new Promise(r => {resolve = r})
      return {data: plan(count > 2 ? 'host:primary' : '')}
    })
    const wrapper = await open()
    const input = wrapper.findComponent({name: 'RequirementValueInput'})
    input.vm.$emit('update:model-value', 'host:secondary')
    input.vm.$emit('commit')
    await flushPromises()
    input.vm.$emit('update:model-value', 'host:primary')
    input.vm.$emit('commit')
    await flushPromises()
    resolve({data: plan('host:secondary')})
    await flushPromises()
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('host:primary')
    wrapper.unmount()
  })


  it('does not restore pending proposals when a newer manual review supersedes acceptance', async () => {
    let resolve: (value: unknown) => void = () => {}
    let calls = 0
    const two = (value = '', ai = false) => ({...plan(value), requirements: [
      {...plan(value).requirements[0], choice_reason: ai ? 'First proposal' : undefined},
      {...plan().requirements[0], name: 'other', full_id: 'acme.example:other', parameter_name: 'acme.example:other',
        value: ai ? 'host:secondary' : '', value_source: ai ? 'llm' : 'empty', choice_reason: ai ? 'Old other proposal' : undefined},
    ]})
    api.post.mockReset().mockImplementation(async (url: string) => {
      if (url.endsWith('/fill-gaps')) return {data: two('host:secondary', true)}
      calls++
      if (calls === 2) return new Promise(r => {resolve = r})
      return {data: two(calls > 2 ? 'host:primary' : '')}
    })
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Suggest with AI')!.trigger('click')
    await flushPromises()
    await wrapper.findAll('button').find(b => b.text() === 'Accept suggestion')!.trigger('click')
    const input = wrapper.findAllComponents({name: 'RequirementValueInput'})[0]
    input.vm.$emit('update:model-value', 'host:primary')
    input.vm.$emit('commit')
    await flushPromises()
    resolve({data: two('host:secondary')})
    await flushPromises()
    expect(wrapper.text()).not.toContain('Old other proposal')
    expect(input.props('modelValue')).toBe('host:primary')
    wrapper.unmount()
  })


  it('shows a newly resolved package default after replanning an empty row', async () => {
    let calls = 0
    api.post.mockReset().mockImplementation(async () => ({data: plan(++calls === 1 ? '' : 'host:primary')}))
    const wrapper = await open()
    await wrapper.find('input[placeholder="latest"]').setValue('2.0.0')
    await flushPromises()
    expect(wrapper.findComponent({name: 'RequirementValueInput'}).props('modelValue')).toBe('host:primary')
    wrapper.unmount()
  })

  it('removes obsolete input validity when the new version removes a requirement', async () => {
    let calls = 0
    api.post.mockReset().mockImplementation(async () => ({data: ++calls === 1 ? plan() : {
      ...plan('host:primary'), requirements: [], missing_requirements: [],
    }}))
    const wrapper = await open()
    wrapper.findComponent({name: 'RequirementValueInput'}).vm.$emit('validity', false)
    await wrapper.find('input[placeholder="latest"]').setValue('2.0.0')
    await flushPromises()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(wrapper.findAll('button').find(b => b.text() === 'Install')!.attributes('disabled')).toBeUndefined()
    wrapper.unmount()
  })
})

describe('Hub install contract', () => {
  type Row = {name: string; value: unknown}
  type Request = {namespace?: string; id?: string; parameters?: Row[]; requirement_bindings?: Row[]}

  // Keeper-shaped planner: resolves defaults, keeps them implicit in the payload,
  // and returns the request that installs the planned values.
  function statefulPlanner() {
    const requests: Request[] = []
    const installs: unknown[] = []
    const respond = (request: Request) => {
      const params = new Map((request.parameters || []).map(p => [p.name, p.value]))
      const bindings = new Map((request.requirement_bindings || []).map(b => [b.name, b.value]))
      const namespace = request.namespace || 'app.deps'
      const scope = params.get('acme.example:scope')
      const child = bindings.get('acme.child:server')
      const settings = params.get('acme.example:settings')
      const requirements = [
        {name: 'scope', full_id: 'acme.example:scope', parameter_name: 'acme.example:scope', module: 'acme/example',
          expected_kind: 'security.scope', required: true, missing: scope === undefined, value: scope ?? '',
          value_source: scope === undefined ? 'empty' : 'provided'},
        {name: 'mode', full_id: 'acme.example:mode', parameter_name: 'acme.example:mode', module: 'acme/example',
          expected_type: 'string', required: true, default: 'fast', value: params.get('acme.example:mode') ?? 'fast',
          value_source: params.has('acme.example:mode') ? 'provided' : 'default'},
        {name: 'settings', full_id: 'acme.example:settings', parameter_name: 'acme.example:settings', module: 'acme/example',
          expected_type: 'object', required: true, missing: settings === undefined, value: settings ?? '',
          value_source: settings === undefined ? 'empty' : 'provided'},
        {name: 'server', full_id: 'acme.child:server', parameter_name: 'acme.child:server', module: 'acme/child',
          transitive: true, expected_kind: 'http.service', required: true, missing: child === undefined, value: child ?? '',
          value_source: child === undefined ? 'empty' : 'provided'},
      ]
      const missing = requirements.filter(r => r.missing).map(r => r.full_id)
      return {success: true, dependency: {id: `${namespace}:example`},
        graph: [{module: 'acme/example', depth: 0}, {module: 'acme/child', depth: 1, parent: 'acme/example'}],
        requirements, missing_requirements: missing, applicable: missing.length === 0,
        install_payload: {id: `${namespace}:example`, namespace, component: 'acme/example', version: '1.2.0',
          migration_policy: 'up', parameters: [...params].map(([name, value]) => ({name, value})),
          requirement_bindings: [...bindings].map(([name, value]) => ({name, value}))}}
    }
    api.post.mockReset().mockImplementation(async (url: string, payload: Request) => {
      if (url.endsWith('/install')) {
        installs.push(payload)
        return {data: {success: true}}
      }
      if (url.endsWith('/plan')) {
        requests.push(payload)
        return {data: respond(payload)}
      }
      throw new Error(`Unexpected endpoint ${url}`)
    })
    const lastRequest = () => requests[requests.length - 1]
    return {requests, installs, lastRequest, last: () => respond(lastRequest())}
  }

  function input(wrapper: Awaited<ReturnType<typeof open>>, name: string) {
    return wrapper.findAllComponents({name: 'RequirementValueInput'}).find(c => c.props('requirement').parameter_name === name)!
  }

  async function edit(wrapper: Awaited<ReturnType<typeof open>>, name: string, value: unknown) {
    const row = input(wrapper, name)
    row.vm.$emit('update:model-value', value)
    row.vm.$emit('commit')
    await flushPromises()
  }

  async function bindAll(wrapper: Awaited<ReturnType<typeof open>>) {
    await edit(wrapper, 'acme.example:scope', 'host:primary')
    await edit(wrapper, 'acme.example:settings', {})
    await edit(wrapper, 'acme.child:server', 'app:gateway')
  }

  function installButton(wrapper: Awaited<ReturnType<typeof open>>) {
    return wrapper.findAll('button').find(b => b.text() === 'Install')!
  }

  it('installs exactly the last plan payload and never re-sends package defaults', async () => {
    const planner = statefulPlanner()
    const wrapper = await open()
    expect(input(wrapper, 'acme.example:mode').props('modelValue')).toBe('fast')
    await bindAll(wrapper)
    for (const request of planner.requests) {
      expect(request.id).toBeUndefined()
      expect((request.parameters || []).map(p => p.name)).not.toContain('acme.example:mode')
    }
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await installButton(wrapper).trigger('click')
    await flushPromises()
    expect(planner.installs).toEqual([planner.last().install_payload])
    expect(JSON.stringify(planner.installs[0])).not.toContain('acme.example:mode')
    wrapper.unmount()
  })

  it('keeps a missing transitive row blocked until it is bound', async () => {
    const planner = statefulPlanner()
    const wrapper = await open()
    await edit(wrapper, 'acme.example:scope', 'host:primary')
    await edit(wrapper, 'acme.example:settings', {})
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(wrapper.text()).toContain('unsatisfied')
    expect(installButton(wrapper).attributes('disabled')).toBeDefined()
    await edit(wrapper, 'acme.child:server', 'app:gateway')
    expect(planner.lastRequest().requirement_bindings).toEqual([{name: 'acme.child:server', value: 'app:gateway'}])
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(installButton(wrapper).attributes('disabled')).toBeUndefined()
    wrapper.unmount()
  })

  it('sends an operator override of a package default as a deliberate edit', async () => {
    const planner = statefulPlanner()
    const wrapper = await open()
    await edit(wrapper, 'acme.example:mode', 'safe')
    expect(planner.lastRequest().parameters).toEqual([{name: 'acme.example:mode', value: 'safe'}])
    expect(input(wrapper, 'acme.example:mode').props('modelValue')).toBe('safe')
    wrapper.unmount()
  })

  it('removes a cleared edit from the plan request', async () => {
    const planner = statefulPlanner()
    const wrapper = await open()
    await edit(wrapper, 'acme.example:mode', 'safe')
    await edit(wrapper, 'acme.example:mode', '')
    expect(planner.lastRequest().parameters).toBeUndefined()
    expect(input(wrapper, 'acme.example:mode').props('modelValue')).toBe('fast')
    wrapper.unmount()
  })

  it.each([[{}], [[]]])('treats %j as a value in the plan request and readiness', async value => {
    const planner = statefulPlanner()
    const wrapper = await open()
    await edit(wrapper, 'acme.example:scope', 'host:primary')
    await edit(wrapper, 'acme.child:server', 'app:gateway')
    await edit(wrapper, 'acme.example:settings', value)
    expect(planner.lastRequest().parameters).toContainEqual({name: 'acme.example:settings', value})
    expect(input(wrapper, 'acme.example:settings').props('modelValue')).toEqual(value)
    expect(wrapper.findAll('button').some(b => b.text() === 'Suggest with AI')).toBe(false)
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(installButton(wrapper).attributes('disabled')).toBeUndefined()
    wrapper.unmount()
  })

  it('plans a namespace change after a plan from intent, not from the previous payload', async () => {
    const planner = statefulPlanner()
    const wrapper = await open()
    await bindAll(wrapper)
    const namespace = wrapper.find('input[placeholder="auto"]')
    await namespace.setValue('other.deps')
    await namespace.trigger('change')
    await flushPromises()
    const request = planner.lastRequest()
    expect(request.namespace).toBe('other.deps')
    expect(request.id).toBeUndefined()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    await installButton(wrapper).trigger('click')
    await flushPromises()
    expect(planner.installs).toEqual([expect.objectContaining({id: 'other.deps:example', namespace: 'other.deps'})])
    wrapper.unmount()
  })

  it('blocks Install when Keeper reports the plan as not applicable', async () => {
    api.post.mockReset().mockResolvedValue({data: {...plan('host:primary'), applicable: false}})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(installButton(wrapper).attributes('disabled')).toBeDefined()
    wrapper.unmount()
  })

  it('blocks Install on a row Keeper marks invalid even when it displays a value', async () => {
    const invalid = plan('host:primary')
    Object.assign(invalid.requirements[0], {invalid: true, invalid_reason: 'Not a security scope'})
    api.post.mockReset().mockResolvedValue({data: invalid})
    const wrapper = await open()
    await wrapper.findAll('button').find(b => b.text() === 'Skip')!.trigger('click')
    expect(installButton(wrapper).attributes('disabled')).toBeDefined()
    wrapper.unmount()
  })

  it('scans the current plan payload', async () => {
    const planner = statefulPlanner()
    const scan = {success: true, overall_status: 'clean', overall_summary: 'Clean', modules: [], scanned: 0, total: 0}
    const planned = api.post.getMockImplementation()!
    api.post.mockImplementation(async (url: string, payload: Request) =>
      url.endsWith('/scan') ? {data: scan} : planned(url, payload))
    const wrapper = await open()
    await bindAll(wrapper)
    await wrapper.findAll('button').find(b => b.text() === 'Run scan')!.trigger('click')
    await flushPromises()
    expect(api.post).toHaveBeenLastCalledWith(expect.stringMatching(/\/scan$/), planner.last().install_payload)
    wrapper.unmount()
  })
})
