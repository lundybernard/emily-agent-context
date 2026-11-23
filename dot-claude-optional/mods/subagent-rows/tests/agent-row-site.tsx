import type { On, RenderPropsOf, RenderSurface } from 'claude-code'
import type { Engine } from 'claude-code/testing'

/** Records the body of each AgentRow that reaches the engine. */
export const engineBodies = (on: On): (string | undefined)[] => {
  const bodies: (string | undefined)[] = []
  on('ui.render', ($, e) => {
    if (e.component === 'AgentRow') bodies.push(e.props.body)
    const { Text } = $.ui.resolve(e)
    return <Text>engine</Text>
  })
  return bodies
}

/** Draws one AgentRow through the mod on a surface. */
export const drawRow = async (
  $: Engine,
  props: RenderPropsOf['AgentRow'],
  surface: RenderSurface = 'terminal',
): Promise<void> => {
  const ui = await $.ui.mount({
    plugin: 'subagent-rows',
    surface,
    component: 'AgentRow',
    requestId: props.id,
    props,
  })
  await ui.unmount()
}
