import type { RenderPropsOf } from 'claude-code'

type AgentRowProps = RenderPropsOf['AgentRow']

/**
 * One task of the `subagentStatusLine` payload of Claude Code 2.1.322, as the
 * parity cases spell it. The four fields that a case drops are optional.
 */
export type LegacyTask = {
  id: string
  name: string
  type: AgentRowProps['kind']
  status: Extract<AgentRowProps['taskStatus'], AgentRowProps['status']>
  agentType: string
  description: string
  label: string
  model?: string
  effort?: AgentRowProps['effort']
  startTime: number
  cwd: string
  contextWindowSize?: number
  tokenCount?: number
}

/** One parity case: the reference script's input and the row it printed. */
export type Golden = {
  name: string
  columns?: number
  theme: string | null
  task: LegacyTask
  content: string | null
}

/**
 * Maps a legacy task to the AgentRow props that carry the same facts.
 *
 * The legacy `agentType` is `type`, the legacy `type` is `kind`, and the
 * legacy `status` is `taskStatus`. A missing `tokenCount` is 0.
 */
export const agentRowProps = ({ task, columns }: Golden): AgentRowProps => ({
  id: task.id,
  name: task.name,
  description: task.description,
  type: task.agentType,
  kind: task.type,
  status: task.status,
  taskStatus: task.status,
  label: task.label,
  startTime: task.startTime,
  cwd: task.cwd,
  ...(task.model !== undefined && { model: task.model }),
  ...(task.effort !== undefined && { effort: task.effort }),
  ...(task.contextWindowSize !== undefined && {
    contextWindowSize: task.contextWindowSize,
  }),
  tokenCount: task.tokenCount ?? 0,
  tokenSamples: [],
  hasRow: true,
  rowIds: [task.id],
  ...(columns !== undefined && { columns }),
  isHidden: false,
})
