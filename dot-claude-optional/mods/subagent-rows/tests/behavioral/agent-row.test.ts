import type { RenderPropsOf } from 'claude-code'
import { expect, test } from 'claude-code/testing'

import { drawRow, engineBodies } from '../agent-row-site'

type AgentRowProps = RenderPropsOf['AgentRow']

const HOME = '/home/test'
const SURFACES = ['terminal', 'desktop', 'vscode', 'mobile'] as const
const AGENT: AgentRowProps = {
  id: 'a1',
  name: 'rows',
  description: 'Build rows mod',
  type: 'Code Builder',
  kind: 'local_agent',
  status: 'running',
  taskStatus: 'running',
  label: 'Reading the typings',
  startTime: 0,
  cwd: '/work',
  model: 'claude-opus-5-5',
  effort: 'high',
  contextWindowSize: 200000,
  tokenCount: 12345,
  tokenSamples: [12345],
  hasRow: true,
  rowIds: ['a1'],
  columns: 120,
  isHidden: false,
}
const ROW =
  '\x1b[1;36mCode Builder: Build rows mod\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37m[opus\x1b[00m\x1b[1;33m·high\x1b[00m' +
  '\x1b[0;37m]\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[1;32m6%\x1b[00m \x1b[1;32m12.3k\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37mReading the typings\x1b[00m'
const LAST_REQUEST: AgentRowProps['lastRequest'] = {
  at: 0,
  model: 'claude-opus-5-5',
  effort: 'medium',
}
const REQUEST_EFFORT_ROW =
  '\x1b[1;36mCode Builder: Build rows mod\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37m[opus\x1b[00m\x1b[1;33m·medium\x1b[00m' +
  '\x1b[0;37m]\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[1;32m6%\x1b[00m \x1b[1;32m12.3k\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37mReading the typings\x1b[00m'
const THEME =
  "# Test theme.\ntemp_cool='\\033[38;5;117m'   # light sky blue\n" +
  "title_color='\\033[38;5;81m'\n"
const THEMED_ROW =
  '\x1b[38;5;81mCode Builder: Build rows mod\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37m[opus\x1b[00m\x1b[1;33m·high\x1b[00m' +
  '\x1b[0;37m]\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[38;5;117m6%\x1b[00m ' +
  '\x1b[38;5;117m12.3k\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37mReading the typings\x1b[00m'
const FIRE_ROW =
  '\x1b[1;36mCode Builder: Build rows mod\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37m[opus\x1b[00m\x1b[1;33m·high\x1b[00m' +
  '\x1b[0;37m]\x1b[00m' +
  '\x1b[0;37m | \x1b[00m\x1b[1;32m39%\x1b[00m 🔥\x1b[1;91m385k\x1b[00m🔥' +
  '\x1b[0;37m | \x1b[00m\x1b[0;37mReading the typings\x1b[00m'

test('a subagent row shows title, model, context use, activity', async (
  $,
  on,
) => {
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  for (const surface of SURFACES) await drawRow($, AGENT, surface)

  expect(bodies).toEqual(SURFACES.map(() => ROW))
})

test("an agent with no effort of its own shows its last request's", async (
  $,
  on,
) => {
  const { effort: _effort, ...noEffort } = AGENT
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  await drawRow($, { ...noEffort, lastRequest: LAST_REQUEST })

  expect(bodies).toEqual([REQUEST_EFFORT_ROW])
})

test('a row from 385k tokens shows the fire alarm', async ($, on) => {
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  await drawRow($, { ...AGENT, tokenCount: 385000, contextWindowSize: 1e6 })

  expect(bodies).toEqual([FIRE_ROW])
})

test('the theme file recolours the row', async ($, on) => {
  const paths: string[] = []
  on('env.get', () => ({ value: HOME }))
  on('fs.read', (_, e) => {
    paths.push(e.path)
    return { value: THEME }
  })
  const bodies = engineBodies(on)

  await drawRow($, AGENT)

  expect(paths).toEqual([`${HOME}/.claude/.statusline-theme`])
  expect(bodies).toEqual([THEMED_ROW])
})

test('an unset HOME reads the theme from the root folder', async (
  $,
  on,
) => {
  const paths: string[] = []
  on('env.get', () => ({ value: undefined }))
  on('fs.read', (_, e) => {
    paths.push(e.path)
    return { value: '' }
  })

  await drawRow($, AGENT)

  expect(paths).toEqual(['/.claude/.statusline-theme'])
})

test('a row with no model passes on as it arrives', async ($, on) => {
  const { model: _model, ...noModel } = AGENT
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  await drawRow($, { ...noModel, body: 'legacy row' })

  expect(bodies).toEqual(['legacy row'])
})

test('the row replaces a body the legacy setting drew', async ($, on) => {
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  await drawRow($, { ...AGENT, body: 'legacy row' })

  expect(bodies).toEqual([ROW])
})

test('a teammate row keeps the engine look', async ($, on) => {
  const teammate: AgentRowProps = { ...AGENT, kind: 'in_process_teammate' }
  on('env.get', () => ({ value: HOME }))
  const bodies = engineBodies(on)

  await drawRow($, teammate)

  expect(bodies).toEqual([undefined])
})
