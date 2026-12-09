import { expect, test } from 'claude-code/testing'

import { parsePalette } from '../palette'
import type { Palette } from '../palette'

const DEFAULTS: Palette = {
  normalWhite: '\x1b[0;37m',
  boldYellow: '\x1b[1;33m',
  reset: '\x1b[00m',
  tempCool: '\x1b[1;32m',
  tempWarm: '\x1b[1;33m',
  tempHot: '\x1b[38;5;208m',
  tempCrit: '\x1b[1;31m',
  tempFire: '\x1b[1;91m',
  titleColor: '\x1b[1;36m',
  statusOkColor: '\x1b[1;32m',
}

test('parsePalette: an empty theme keeps the default palette', () => {
  const palette = parsePalette('')
  expect(palette).toEqual(DEFAULTS)
})

test('parsePalette: quoted colour assignments override, last one wins', () => {
  const theme = [
    "# temp_hot='\\033[1m' in a comment changes nothing",
    "temp_cool='\\033[1;34m'",
    "temp_cool='\\033[38;5;117m'   # light sky blue",
    "  title_color='\\033[38;5;81m'",
    "reset='\\033[0m'",
    "temp_fire='\\033[38;5;198m'",
    "gauge_fable='\\033[38;5;212m'",
  ].join('\n')

  const palette = parsePalette(theme)

  expect(palette).toEqual({
    ...DEFAULTS,
    tempCool: '\x1b[38;5;117m',
    titleColor: '\x1b[38;5;81m',
    reset: '\x1b[0m',
    tempFire: '\x1b[38;5;198m',
  })
})

test('parsePalette: each shell quote form and escape decodes to ESC', () => {
  const theme = [
    "temp_cool='\\e[34m'",
    'temp_warm="\\033[35m"',
    "temp_hot=$'\\x1b[36m'",
    "temp_crit='\\E[91m'",
  ].join('\n')

  const palette = parsePalette(theme)

  expect(palette).toEqual({
    ...DEFAULTS,
    tempCool: '\x1b[34m',
    tempWarm: '\x1b[35m',
    tempHot: '\x1b[36m',
    tempCrit: '\x1b[91m',
  })
})
