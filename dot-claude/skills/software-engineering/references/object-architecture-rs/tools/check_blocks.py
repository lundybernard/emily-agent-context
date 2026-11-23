"""Check that every rust block of the reference files matches the source.

A block matches when its lines, each indented by one depth (0, 4, or 8
spaces, with blank lines left blank), equal one run of lines in one source
file. A block passes with exactly one match. A reference file without a rust
block fails.

Usage: python3 -I tools/check_blocks.py <source-dir> <reference.md>...
"""

from functools import cached_property
from pathlib import Path
from re import DOTALL, MULTILINE, findall
from sys import argv

BLOCK = r'^```rust\n(.*?)^```$'
DEPTHS = (0, 4, 8)


def main(args: list[str]) -> int:
    check = BlockCheck(args[0], args[1:])
    print(check.report)
    return 1 if check.failures else 0


class BlockCheck:
    """Matches the rust blocks of each reference file against the source."""

    def __init__(self, source_dir: str, references: list[str]) -> None:
        self._raw_source_dir = source_dir
        self._raw_references = references

    @property
    def report(self) -> str:
        return '\n'.join([*self._lines, self._summary])

    @property
    def failures(self) -> list[str]:
        return [
            line
            for line in self._lines
                if line.startswith('FAIL')
        ]  # fmt: skip

    @cached_property
    def _lines(self) -> list[str]:
        return [
            line
            for reference in self._references
            for line in reference.lines
        ]  # fmt: skip

    @property
    def _summary(self) -> str:
        return f'{len(self._lines)} checks, {len(self.failures)} failures'

    @property
    def _references(self) -> list['Reference']:
        return [Reference(raw, self._sources) for raw in self._raw_references]

    @cached_property
    def _sources(self) -> list['Source']:
        return [Source(path) for path in self._source_paths]

    @property
    def _source_paths(self) -> list[Path]:
        return sorted(self._source_root.rglob('*.rs'))

    @property
    def _source_root(self) -> Path:
        return Path(self._raw_source_dir)


class Reference:
    """One Markdown reference file and the rust blocks that it holds."""

    def __init__(self, raw_path: str, sources: list['Source']) -> None:
        self._raw_path = raw_path
        self._sources = sources

    @property
    def lines(self) -> list[str]:
        return self._excerpt_lines or [f'FAIL {self._raw_path}: no block']

    @property
    def _excerpt_lines(self) -> list[str]:
        return [excerpt.line for excerpt in self._excerpts]

    @property
    def _excerpts(self) -> list['Excerpt']:
        return [
            Excerpt(f'{self._raw_path} block {number}', block, self._sources)
            for number, block in enumerate(self._blocks, start=1)
        ]

    @property
    def _blocks(self) -> list[str]:
        return findall(BLOCK, self._text, MULTILINE | DOTALL)

    @cached_property
    def _text(self) -> str:
        return Path(self._raw_path).read_text()


class Excerpt:
    """One rust block and the source runs that equal it."""

    def __init__(
        self, label: str, raw_text: str, sources: list['Source']
    ) -> None:
        self._label = label
        self._raw_text = raw_text
        self._sources = sources

    @property
    def line(self) -> str:
        return f'{self._verdict} {self._label}: {self._matches}'

    @property
    def _verdict(self) -> str:
        return 'OK' if len(self._matches) == 1 else 'FAIL'

    @cached_property
    def _matches(self) -> list[str]:
        return [
            f'{match} (indent {depth})'
            for depth in DEPTHS
            for source in self._sources
            for match in source.matches(self._indented(depth))
        ]  # fmt: skip

    def _indented(self, depth: int) -> list[str]:
        return [' ' * depth + line if line else '' for line in self._lines]

    @property
    def _lines(self) -> list[str]:
        return self._raw_text.rstrip('\n').split('\n')


class Source:
    """One source file, read once."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def matches(self, lines: list[str]) -> list[str]:
        return [
            f'{self._path}:{start + 1}-{start + len(lines)}'
            for start in range(len(self._lines) - len(lines) + 1)
                if self._lines[start:start + len(lines)] == lines
        ]  # fmt: skip

    @cached_property
    def _lines(self) -> list[str]:
        return self._path.read_text().split('\n')


if __name__ == '__main__':
    raise SystemExit(main(argv[1:]))
