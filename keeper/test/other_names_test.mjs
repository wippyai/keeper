// SPDX-License-Identifier: MPL-2.0
// The module starts and answers in an app whose router and web server have names of their own.
import assert from 'node:assert/strict'
import { spawn, spawnSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:net'
import { dirname, join, resolve } from 'node:path'
import test from 'node:test'
import { fileURLToPath } from 'node:url'

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const WIPPY = process.env.WIPPY || 'wippy'
const ROUTES = [
    ['POST', '/api/keeper/events/subscribe', 401],
    ['POST', '/api/keeper/events/unsubscribe', 401],
    ['POST', '/api/keeper/git/pull-request', 401],
    ['GET', '/api/keeper/hub/registry', 401],
    ['POST', '/api/keeper/hub/dependencies/fill-gaps', 401],
    ['GET', `/app/wc/wippy-monaco/${readdirSync(join(ROOT, 'static/wippy-monaco')).find(name => name.endsWith('.js'))}`, 200],
]

const app = port => `version: "1.0"
namespace: app
entries:
  - {name: processes, kind: process.host, lifecycle: {auto_start: true}}
  - {name: db, kind: db.sql.sqlite, file: ./.wippy/app.db, lifecycle: {auto_start: true}}
  - {name: settings, kind: env.storage.memory}
  - {name: web, kind: http.service, addr: "127.0.0.1:${port}", lifecycle: {auto_start: true}}
  - {name: routes, kind: http.router, meta: {server: app:web}, prefix: /api}
  - name: dep.keeper
    kind: ns.dependency
    component: keeper/keeper
    version: "*"
    parameters:
      - {name: api_router, value: app:routes}
      - {name: ui_server, value: app:web}
      - {name: public_gateway, value: app:web}
      - {name: env_storage, value: app:settings}
      - {name: admin_scope, value: app:admins}
      - {name: userspace.dataflow:api_router, value: app:routes}
      - {name: wippy.bootloader:application_host, value: app:processes}
      - {name: wippy.bootloader:env_storage, value: app:settings}
      - {name: wippy.migration:app_db, value: app:db}
      - {name: wippy.relay:application_host, value: app:processes}
      - {name: wippy.relay:user_security_scope, value: app:people}
      - {name: wippy.session:api_router, value: app:routes}
      - {name: wippy.session:env_storage, value: app:settings}
      - {name: wippy.session.forms.ui:ui_server, value: app:web}
      - {name: wippy.usage:target_db, value: app:db}
      - {name: wippy.views:api_router, value: app:routes}
      - {name: wippy.views:env_storage, value: app:settings}
      - {name: wippy.views:server, value: app:web}
`

const freePort = () => new Promise((done, reject) => {
    const server = createServer()
    server.on('error', reject)
    server.listen(0, '127.0.0.1', () => { const { port } = server.address(); server.close(() => done(port)) })
})

test('every route answers on the router the app names', { timeout: 180000 }, async t => {
    mkdirSync(join(ROOT, 'test/.wippy'), { recursive: true })
    const directory = mkdtempSync(join(ROOT, 'test/.wippy/other-names-'))
    t.after(() => rmSync(directory, { recursive: true, force: true }))
    mkdirSync(join(directory, 'src'))
    const port = await freePort()
    writeFileSync(join(directory, 'wippy.lock'), 'directories:\n  modules: .wippy\n  src: ./src\n')
    writeFileSync(join(directory, '.wippy.yaml'), `version: "1.0"\nworkspace:\n  replacements:\n    keeper/keeper: ${ROOT}\n${process.env.EXTRA || ""}`)
    writeFileSync(join(directory, 'src/_index.yaml'), app(port))
    const update = spawnSync(WIPPY, ['update'], { cwd: directory, encoding: 'utf8' })
    assert.equal(update.status, 0, update.stdout + update.stderr)

    const child = spawn(WIPPY, ['run', '-c'], { cwd: directory, stdio: ['ignore', 'pipe', 'pipe'] })
    let output = ''
    const ended = new Promise(done => child.on('exit', done))
    t.after(async () => { child.kill('SIGTERM'); await ended })
    await new Promise((ready, reject) => {
        const read = chunk => { output += chunk; if (output.includes('service app:web is running')) ready() }
        child.stdout.on('data', read)
        child.stderr.on('data', read)
        child.on('exit', () => reject(new Error(output.trim().split('\n').slice(-8).join('\n'))))
    })
    for (const [method, path, status] of ROUTES) {
        const answer = await fetch(`http://127.0.0.1:${port}${path}`, { method })
        assert.equal(answer.status, status, `${method} ${path}: ${await answer.text()}`)
    }
})
