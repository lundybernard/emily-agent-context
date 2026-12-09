import { expect, test } from 'claude-code/testing'

import { formatRow } from '../row'

type RowAgent = Parameters<typeof formatRow>[0]
type Palette = Parameters<typeof formatRow>[1]

const PALETTE: Palette = {
  normalWhite: '<w>',
  boldYellow: '<y>',
  reset: '</>',
  tempCool: '<cool>',
  tempWarm: '<warm>',
  tempHot: '<hot>',
  tempCrit: '<crit>',
  tempFire: '<fire>',
  titleColor: '<title>',
  statusOkColor: '<ok>',
}
const AGENT: RowAgent = {
  type: 'Code Builder',
  description: 'Build rows',
  label: 'Reading the typings',
  taskStatus: 'running',
  model: 'claude-opus-5-5',
  effort: 'high',
  contextWindowSize: 200000,
  tokenCount: 12345,
  columns: 120,
}
const LAST_REQUEST: RowAgent['lastRequest'] = {
  at: 0,
  model: 'claude-opus-5-5',
  effort: 'medium',
}

test('formatRow: a running agent shows every segment', () => {
  const row = formatRow(AGENT, PALETTE)
  expect(row).toBe(
    '<title>Code Builder: Build rows</><w> | </>' +
      '<w>[opus</><y>·high</><w>]</><w> | </>' +
      '<cool>6%</> <cool>12.3k</><w> | </><w>Reading the typings</>',
  )
})

test('formatRow: no model or no context window gives no row', () => {
  const { model: _model, ...noModel } = AGENT
  const { contextWindowSize: _window, ...noWindow } = AGENT

  const rows = [formatRow(noModel, PALETTE), formatRow(noWindow, PALETTE)]

  expect(rows).toEqual([undefined, undefined])
})

test('formatRow: the model shows its family name', () => {
  const models = [
    'claude-fable-5',
    'claude-sonnet-5',
    'claude-haiku-4-5',
    'custom-model-1',
  ]

  const rows = models.map(model => formatRow({ ...AGENT, model }, PALETTE))

  expect(rows).toEqual([
    expect.stringContaining('<w>[fable</>'),
    expect.stringContaining('<w>[sonnet</>'),
    expect.stringContaining('<w>[haiku</>'),
    expect.stringContaining('<w>[custom-model-1</>'),
  ])
})

test('formatRow: no effort shows the model alone', () => {
  const { effort: _effort, ...noEffort } = AGENT
  const row = formatRow(noEffort, PALETTE)
  expect(row).toEqual(expect.stringContaining('<w>[opus</><w>]</>'))
})

test("formatRow: no effort of its own shows the last request's", () => {
  const { effort: _effort, ...noEffort } = AGENT

  const row = formatRow({ ...noEffort, lastRequest: LAST_REQUEST }, PALETTE)

  expect(row).toEqual(
    expect.stringContaining('<w>[opus</><y>·medium</><w>]</>'),
  )
})

test("formatRow: its own effort wins over the last request's", () => {
  const row = formatRow({ ...AGENT, lastRequest: LAST_REQUEST }, PALETTE)
  expect(row).toEqual(expect.stringContaining('<w>[opus</><y>·high</><w>]</>'))
})

test('formatRow: an agent that is not running leads with its status', () => {
  const statuses = ['completed', 'failed'] as const

  const rows = statuses.map(taskStatus =>
    formatRow({ ...AGENT, taskStatus }, PALETTE),
  )

  expect(rows).toEqual([
    expect.stringMatching(/^<ok>✓ <\/><title>/),
    expect.stringMatching(/^<y>failed <\/><title>/),
  ])
})

test('formatRow: the title names the agent once', () => {
  const names = [
    { type: 'Code Builder', description: 'Code Builder: Build rows' },
    { type: '', description: 'Checker: check the diff' },
    { type: '', description: 'check the diff' },
    { type: 'Code Builder', description: 'Code Builder: ' },
  ]

  const rows = names.map(name => formatRow({ ...AGENT, ...name }, PALETTE))

  expect(rows).toEqual([
    expect.stringMatching(/^<title>Code Builder: Build rows<\/>/),
    expect.stringMatching(/^<title>Checker: check the diff<\/>/),
    expect.stringMatching(/^<title>check the diff<\/>/),
    expect.stringMatching(/^<title>Code Builder<\/>/),
  ])
})

test('formatRow: a label equal to the description shows no activity', () => {
  const row = formatRow({ ...AGENT, label: 'Build rows' }, PALETTE)
  expect(row).toBe(
    '<title>Code Builder: Build rows</><w> | </>' +
      '<w>[opus</><y>·high</><w>]</><w> | </><cool>6%</> <cool>12.3k</>',
  )
})

test('formatRow: tabs and line breaks become spaces', () => {
  const agents = [
    { type: 'Code\tBuilder', description: 'Build\nrows', label: 'One\r\ntwo' },
    { description: 'Build\nrows', label: 'Build rows' },
  ]

  const rows = agents.map(agent => formatRow({ ...AGENT, ...agent }, PALETTE))

  expect(rows).toEqual([
    '<title>Code Builder: Build rows</><w> | </>' +
      '<w>[opus</><y>·high</><w>]</><w> | </><cool>6%</> <cool>12.3k</>' +
      '<w> | </><w>One  two</>',
    '<title>Code Builder: Build rows</><w> | </>' +
      '<w>[opus</><y>·high</><w>]</><w> | </><cool>6%</> <cool>12.3k</>',
  ])
})

test('formatRow: the activity is cut to the row columns', () => {
  // The row ahead of the label takes 52 columns, so the label gets
  // `columns - 54`: rooms of 19 (its length), 18, 2, 1 and below zero.
  const agents = [
    { columns: 73 },
    { columns: 72 },
    { columns: 56 },
    { columns: 55 },
    { columns: 40 },
    { columns: undefined, label: 'Reading the typings for AgentRow' },
    { columns: 73, taskStatus: 'completed' as const },
  ]

  const rows = agents.map(agent => formatRow({ ...AGENT, ...agent }, PALETTE))

  expect(rows).toEqual([
    expect.stringMatching(/12\.3k<\/><w> \| <\/><w>Reading the typings<\/>$/),
    expect.stringMatching(/12\.3k<\/><w> \| <\/><w>Reading the typin…<\/>$/),
    expect.stringMatching(/12\.3k<\/><w> \| <\/><w>R…<\/>$/),
    expect.stringMatching(/12\.3k<\/>$/),
    expect.stringMatching(/12\.3k<\/>$/),
    expect.stringMatching(/ \| <\/><w>Reading the typings for A…<\/>$/),
    expect.stringMatching(/ \| <\/><w>Reading the typi…<\/>$/),
  ])
})

test('formatRow: the cut counts code points, not UTF-16 units', () => {
  // At 59 columns the label gets 5. The robot type takes 10 code points and
  // 11 UTF-16 units, so at 71 columns the label fits only by code points.
  const agents = [
    { columns: 59, label: '🚀🚀🚀 launch' },
    { columns: 59, label: '🚀🚀🚀🚀' },
    { columns: 71, type: '🤖 Composer' },
  ]

  const rows = agents.map(agent => formatRow({ ...AGENT, ...agent }, PALETTE))

  expect(rows).toEqual([
    expect.stringMatching(/<w>🚀🚀🚀 …<\/>$/),
    expect.stringMatching(/<w>🚀🚀🚀🚀<\/>$/),
    expect.stringMatching(/<w>Reading the typings<\/>$/),
  ])
})

test('formatRow: context use is graded cool, warm, hot and crit', () => {
  // Each usage sits on a band edge or one past it, for tokens and for %.
  const usages = [
    { tokenCount: 100000, contextWindowSize: 204082 },
    { tokenCount: 100001, contextWindowSize: 200000 },
    { tokenCount: 200000, contextWindowSize: 289856 },
    { tokenCount: 200001, contextWindowSize: 285714 },
    { tokenCount: 300000, contextWindowSize: 357142 },
    { tokenCount: 300001, contextWindowSize: 352940 },
  ]

  const rows = usages.map(usage => formatRow({ ...AGENT, ...usage }, PALETTE))

  expect(rows).toEqual([
    expect.stringContaining('<cool>49%</> <cool>100k</>'),
    expect.stringContaining('<warm>50%</> <warm>100k</>'),
    expect.stringContaining('<warm>69%</> <warm>200k</>'),
    expect.stringContaining('<hot>70%</> <hot>200k</>'),
    expect.stringContaining('<hot>84%</> <hot>300k</>'),
    expect.stringContaining('<crit>85%</> <crit>300k</>'),
  ])
})

test('formatRow: from 385k tokens the count shows the fire alarm', () => {
  // A 1M window keeps the fill cool, so only the token count changes.
  const tokenCounts = [384999, 385000]

  const rows = tokenCounts.map(tokenCount =>
    formatRow({ ...AGENT, tokenCount, contextWindowSize: 1e6 }, PALETTE),
  )

  expect(rows).toEqual([
    expect.stringContaining('<cool>38%</> <crit>385k</><w> | </>'),
    expect.stringContaining('<cool>39%</> 🔥<fire>385k</>🔥<w> | </>'),
  ])
})

test('formatRow: the activity room counts the fire marks', () => {
  // With the alarm the row ahead of the label takes 54 code points, so the
  // 19-point label fits at 75 columns and is cut at 74.
  const agents = [{ columns: 75 }, { columns: 74 }]

  const rows = agents.map(agent =>
    formatRow(
      { ...AGENT, ...agent, tokenCount: 385000, contextWindowSize: 1e6 },
      PALETTE,
    ),
  )

  expect(rows).toEqual([
    expect.stringMatching(/🔥<w> \| <\/><w>Reading the typings<\/>$/),
    expect.stringMatching(/🔥<w> \| <\/><w>Reading the typin…<\/>$/),
  ])
})
