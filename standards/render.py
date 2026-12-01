#!/usr/bin/env python3
"""Обновление управляемого блока AGENTS.md."""
import argparse
import pathlib
import re

START = b"<!-- defold-standard:begin -->"
END = b"<!-- defold-standard:end -->"
MARKER = re.compile(rb"(?m)^<!-- defold-standard:(begin|end) -->\r?$")


def render(current, standard):
    if b"defold-standard:" in standard or not standard.strip():
        raise ValueError("Некорректный текст общего стандарта")
    block = START + b"\n" + standard.strip(b"\n") + b"\n" + END
    markers = list(MARKER.finditer(current))
    if not markers:
        if current:
            return block + b"\n\n" + current
        return b"# AGENTS.md\n\n" + block + "\n\n## Правила проекта\n".encode()
    if [match[1] for match in markers] != [b"begin", b"end"]:
        raise ValueError("Ожидается ровно одна пара маркеров в правильном порядке")
    return current[:markers[0].start()] + block + (
        b"\r" if markers[1][0].endswith(b"\r") else b""
    ) + current[markers[1].end():]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("agents", type=pathlib.Path)
    parser.add_argument("--standard", type=pathlib.Path,
                        default=pathlib.Path(__file__).with_name("STANDARD.md"))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    current = args.agents.read_bytes() if args.agents.exists() else b""
    expected = render(current, args.standard.read_bytes())
    if args.check:
        if current != expected:
            parser.exit(1, "Обновите управляемый блок из Defold-Visual-Core.\n")
    elif current != expected:
        args.agents.write_bytes(expected)


if __name__ == "__main__":
    main()
