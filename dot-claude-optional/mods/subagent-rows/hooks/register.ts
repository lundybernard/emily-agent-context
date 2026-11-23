import type { Register } from 'claude-code'

import { parsePalette } from './palette'
import { formatRow } from './row'

export const register: Register = on => {
  on(
    'ui.render',
    { component: 'AgentRow', props: { kind: 'local_agent' } },
    async ($, e, next) => {
      const home = (await $.env.get('HOME')) ?? ''
      const theme = await $.fs
        .read(`${home}/.claude/.statusline-theme`)
        .catch(() => '')
      const body = formatRow(e.props, parsePalette(theme))
      return body === undefined
        ? next(e)
        : next({ ...e, props: { ...e.props, body } })
    },
  )
}
