/** The SGR sequences that colour the row. */
export type Palette = {
  normalWhite: string
  boldYellow: string
  reset: string
  tempCool: string
  tempWarm: string
  tempHot: string
  tempCrit: string
  tempFire: string
  titleColor: string
  statusOkColor: string
}

/** The palette of the status line scripts before the theme file applies. */
const DEFAULT_PALETTE: Palette = {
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

/** A shell assignment at the start of a line: `'...'`, `"..."` or `$'...'`. */
const ASSIGNMENT = /^[ \t]*(\w+)=(?:'([^']*)'|"([^"]*)"|\$'([^']*)')/gm

/** The theme file's variable name of each palette colour. */
const THEME_NAMES = new Map<string, keyof Palette>([
  ['normal_white', 'normalWhite'],
  ['bold_yellow', 'boldYellow'],
  ['reset', 'reset'],
  ['temp_cool', 'tempCool'],
  ['temp_warm', 'tempWarm'],
  ['temp_hot', 'tempHot'],
  ['temp_crit', 'tempCrit'],
  ['temp_fire', 'tempFire'],
  ['title_color', 'titleColor'],
  ['status_ok_color', 'statusOkColor'],
])

/** The escapes that printf decodes in a colour: `\NNN`, `\xHH`, `\e`, `\E`. */
const ESCAPE = /\\(?:([0-7]{1,3})|x([0-9A-Fa-f]{1,2})|[eE])/g

/**
 * Applies the colour assignments of a theme file to the default palette.
 * The file is a shell script; only quoted assignments to colour names apply.
 */
export const parsePalette = (theme: string): Palette => {
  const palette = { ...DEFAULT_PALETTE }
  for (const [, name = '', ...values] of theme.matchAll(ASSIGNMENT)) {
    const key = THEME_NAMES.get(name)
    const value = values.find(quoted => quoted !== undefined) ?? ''
    if (key !== undefined) palette[key] = decodeEscapes(value)
  }
  return palette
}

/** Replaces each printf escape with the character that it names. */
const decodeEscapes = (text: string): string =>
  text.replace(ESCAPE, (_, octal?: string, hex?: string) =>
    String.fromCharCode(
      octal !== undefined
        ? parseInt(octal, 8)
        : hex !== undefined
          ? parseInt(hex, 16)
          : 0x1b,
    ),
  )
