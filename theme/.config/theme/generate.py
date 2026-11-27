#!/usr/bin/env python3
"""Regenerate the bat, delta and Windows Terminal themes.

Palettes are read from the nvim plugins so all tools share the same colours.
Catppuccin ships its own bat/delta themes, so only its terminal schemes are generated here.
"""
import json
import os
import pathlib
import subprocess
import tempfile
import uuid

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
PACK = pathlib.Path.home() / '.local/share/nvim/site/pack/core/opt'
BAT_DIR = ROOT / 'bat/.config/bat/themes'
GIT_DIR = ROOT / 'git'


def dump_palettes():
    with tempfile.NamedTemporaryFile(suffix='.json') as tmp:
        rtp = ','.join(str(PACK / p) for p in ('gruvbox-material', 'everforest', 'nvim'))
        subprocess.run(
            ['nvim', '--headless', '-u', 'NONE', '--cmd', f'set rtp+={rtp}',
             '+luafile ' + str(HERE / 'dump_palettes.lua'), '+qa'],
            check=True, env={**os.environ, 'PALETTE_OUT': tmp.name},
        )
        return json.load(open(tmp.name))


def mix(fg, bg, ratio):
    f = [int(fg[1:][i:i + 2], 16) for i in (0, 2, 4)]
    b = [int(bg[1:][i:i + 2], 16) for i in (0, 2, 4)]
    return '#' + ''.join('%02x' % round(x * ratio + y * (1 - ratio)) for x, y in zip(f, b))


def roles(name, p):
    c = {k: v[0] for k, v in p.items()}
    if name.startswith('gruvbox'):
        r = {
            'fg': c['fg0'], 'diff_red': c['bg_diff_red'], 'diff_green': c['bg_diff_green'],
            'vis_purple': c['bg_visual_purple'], 'vis_blue': c['bg_visual_blue'],
            'vis_green': c['bg_visual_green'], 'vis_yellow': c['bg_visual_yellow'],
        }
    else:
        r = {
            'fg': c['fg'], 'diff_red': c['bg_red'], 'diff_green': c['bg_green'],
            'vis_purple': c['bg_purple'], 'vis_blue': c['bg_blue'],
            'vis_green': c['bg_green'], 'vis_yellow': c['bg_yellow'],
        }
    r.update(
        bg=c['bg0'], bg_dim=c['bg_dim'], line=c['bg1'], sel=c['bg3'], guide=c['bg5'],
        grey=c['grey1'], grey2=c['grey2'], red=c['red'], green=c['green'], blue=c['blue'],
        orange=c['orange'], purple=c['purple'], aqua=c['aqua'], yellow=c['yellow'],
    )
    r['minus_emph'] = mix(r['red'], r['bg'], 0.35)
    r['plus_emph'] = mix(r['green'], r['bg'], 0.35)
    return r


def render(template, values):
    for k, v in values.items():
        template = template.replace(f'@{k}@', v)
    return template


def terminal_scheme(name, c, light):
    # Dark schemes use a raised background as ANSI black; light schemes swap so text stays readable
    black, bright_black, white, bright_white = (
        (c['fg'], c['grey'], c['sel'], c['guide']) if light else (c['sel'], c['grey'], c['grey2'], c['fg'])
    )
    return {
        'name': name, 'background': c['bg'], 'foreground': c['fg'], 'cursorColor': c['fg'],
        'selectionBackground': c['sel'],
        'black': black, 'brightBlack': bright_black, 'white': white, 'brightWhite': bright_white,
        'red': c['red'], 'brightRed': c['red'], 'green': c['green'], 'brightGreen': c['green'],
        'yellow': c['yellow'], 'brightYellow': c['yellow'], 'blue': c['blue'], 'brightBlue': c['blue'],
        'purple': c['purple'], 'brightPurple': c['purple'], 'cyan': c['aqua'], 'brightCyan': c['aqua'],
    }


def catppuccin_scheme(name, p):
    return terminal_scheme(name, {
        'bg': p['base'], 'fg': p['text'], 'sel': p['surface1'], 'grey': p['surface2'],
        'grey2': p['subtext1'], 'guide': p['subtext0'], 'red': p['red'], 'green': p['green'],
        'yellow': p['yellow'], 'blue': p['blue'], 'purple': p['pink'], 'aqua': p['teal'],
    }, name == 'catppuccin-latte') | {
        'cursorColor': p['rosewater'], 'selectionBackground': p['surface2'],
        'black': p['surface1'], 'brightBlack': p['surface2'],
        'white': p['subtext1'], 'brightWhite': p['subtext0'],
    }


def main():
    bat_tpl = (HERE / 'template.tmTheme').read_text()
    delta_tpl = (HERE / 'template.gitconfig').read_text()
    delta = {'gruvbox-material': [], 'everforest': []}
    terminal = []

    for name, palette in sorted(dump_palettes().items()):
        if name.startswith('catppuccin'):
            terminal.append(catppuccin_scheme(name, palette))
            continue
        family = 'gruvbox-material' if name.startswith('gruvbox') else 'everforest'
        mode = 'light' if '-light' in name else 'dark'
        values = roles(name, palette)
        values.update(
            name=name, mode=mode,
            title=name.replace('-', ' ').title(),
            author=family.replace('-', ' ').title(),
            uuid=str(uuid.uuid5(uuid.NAMESPACE_DNS, name)),
        )
        (BAT_DIR / f'{name}.tmTheme').write_text(render(bat_tpl, values))
        delta[family].append(render(delta_tpl, values))
        terminal.append(terminal_scheme(name, values, mode == 'light'))

    for family, blocks in delta.items():
        (GIT_DIR / f'{family}.gitconfig').write_text('\n'.join(blocks))
    (ROOT / 'windows-terminal/schemes.json').write_text(json.dumps(terminal, indent=4) + '\n')


if __name__ == '__main__':
    main()
