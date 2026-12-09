import type { RenderPropsOf } from 'claude-code'

import type { Palette } from './palette'

/** The AgentRow props that the row reads. */
type RowAgent = Pick<
  RenderPropsOf['AgentRow'],
  | 'type'
  | 'description'
  | 'label'
  | 'taskStatus'
  | 'model'
  | 'effort'
  | 'lastRequest'
  | 'contextWindowSize'
  | 'tokenCount'
  | 'columns'
>

/** The model families in match order: a model shows the first it holds. */
const FAMILIES = ['fable', 'opus', 'sonnet', 'haiku']

/** The status marks ahead of the title; any other status shows its word. */
const MARKS: Partial<Record<RowAgent['taskStatus'], string>> = {
  running: '',
  completed: '✓ ',
}

/** The row width when the surface does not measure it. */
const COLUMNS = 80

/** The highest cool, warm and hot values of the context window fill in %. */
const FILL_BANDS = [49, 69, 84] as const

/** The highest cool, warm and hot values of the token count. */
const TOKEN_BANDS = [100000, 200000, 300000] as const

/**
 * The token count from which the row shows the fire alarm. The value is a
 * visual marker only and stays until a new context range is set.
 * statusline-command.sh, two folders above this mod, holds the same value as
 * `fire_tokens`: change the two together.
 */
const FIRE_TOKENS = 385000

/**
 * Formats the row body, or undefined for an agent with no model or no
 * context window: `[✓ ]<agent>: <assignment> | [<model>·<effort>] |
 * <pct>% [🔥]<tok>k[🔥] | <activity>`.
 */
export const formatRow = (
  agent: RowAgent,
  palette: Palette,
): string | undefined => {
  const { model, contextWindowSize: window = 0, taskStatus } = agent
  if (!model || window <= 0) return undefined
  const paint = (color: string, text: string): string =>
    `${color}${text}${palette.reset}`
  const pct = Math.round((agent.tokenCount * 100) / window)
  const thousands = Math.round((agent.tokenCount / 1000) * 10) / 10
  const family = FAMILIES.find(name => model.includes(name)) ?? model
  const effortInForce = agent.effort ?? agent.lastRequest?.effort
  const effort = effortInForce === undefined ? '' : `·${effortInForce}`
  const mark = MARKS[taskStatus] ?? `${taskStatus} `
  const markColor =
    taskStatus === 'completed' ? palette.statusOkColor : palette.boldYellow
  const description = flatten(agent.description)
  const label = flatten(agent.label)
  const title = formatTitle(flatten(agent.type), description)
  const alarm = agent.tokenCount >= FIRE_TOKENS
  const fire = alarm ? '🔥' : ''
  const tokenColor = alarm
    ? palette.tempFire
    : grade(agent.tokenCount, TOKEN_BANDS, palette)
  const plain =
    `${mark}${title} | [${family}${effort}] | ` +
    `${pct}% ${fire}${thousands}k${fire} | `
  const activity = cut(
    label === description ? '' : label,
    (agent.columns ?? COLUMNS) - [...plain].length - 2,
  )
  const separator = paint(palette.normalWhite, ' | ')
  return (
    (mark && paint(markColor, mark)) +
    paint(palette.titleColor, title) +
    separator +
    paint(palette.normalWhite, `[${family}`) +
    (effort && paint(palette.boldYellow, effort)) +
    paint(palette.normalWhite, ']') +
    separator +
    paint(grade(pct, FILL_BANDS, palette), `${pct}%`) +
    ` ${fire}` +
    paint(tokenColor, `${thousands}k`) +
    fire +
    (activity && separator + paint(palette.normalWhite, activity))
  )
}

/** Replaces each tab and line break with a space: the row is one line. */
const flatten = (text: string): string => text.replace(/[\t\n\r]/g, ' ')

/**
 * Formats `<agent>: <assignment>` with the agent named once. An empty type
 * takes the agent from a `<name>: ` prefix of the description.
 */
const formatTitle = (type: string, description: string): string => {
  const colon = description.indexOf(': ')
  const agent = type || (colon < 0 ? '' : description.slice(0, colon))
  if (!agent) return description
  const prefix = `${agent}: `
  const assignment = description.startsWith(prefix)
    ? description.slice(prefix.length)
    : description
  return assignment ? `${prefix}${assignment}` : agent
}

/**
 * Cuts text to `room` code points and ends the cut text with an ellipsis.
 * It returns an empty string when the text does not fit and `room` is 1 or
 * less.
 */
const cut = (text: string, room: number): string => {
  const points = [...text]
  if (points.length <= room) return text
  return room > 1 ? `${points.slice(0, room - 1).join('')}…` : ''
}

/**
 * Picks the temperature colour of a value. A value above the hot band takes
 * the crit colour.
 */
const grade = (
  value: number,
  [cool, warm, hot]: readonly [number, number, number],
  palette: Palette,
): string => {
  if (value <= cool) return palette.tempCool
  if (value <= warm) return palette.tempWarm
  return value <= hot ? palette.tempHot : palette.tempCrit
}
