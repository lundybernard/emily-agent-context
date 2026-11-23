import { expect, test } from 'claude-code/testing'

import { drawRow, engineBodies } from '../agent-row-site'
import { GOLDEN } from './golden'
import { agentRowProps } from './legacy-task'

// The oracle: each case's body equals the row that the reference script
// printed for the same task. parity.sh writes GOLDEN from that script.

const HOME = '/home/oracle'

for (const golden of GOLDEN) {
  test(`parity: ${golden.name}`, async ($, on) => {
    const { theme } = golden
    on('env.get', () => ({ value: HOME }))
    if (theme !== null) on('fs.read', () => ({ value: theme }))
    const bodies = engineBodies(on)

    await drawRow($, agentRowProps(golden))

    expect(bodies).toEqual([golden.content ?? undefined])
  })
}
