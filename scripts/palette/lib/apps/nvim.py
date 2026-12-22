from palettes import Palette
from ..render import write

NVIM_LUA_DIR = "vim/.config/nvim/lua"

# language=lua
PALETTE_LUA = """\
-- !!! Generated do not edit manually !!!
local palette = {
    variant = "${variant}",
    normal = "${normal}",
    cursor = "${cursor}",
    background = "${background}",
    selection = "${selection}",
    comment = "${comment}",
    ansi = {
        black   = "${ansi_black}",
        red     = "${ansi_red}",
        green   = "${ansi_green}",
        yellow  = "${ansi_yellow}",
        blue    = "${ansi_blue}",
        magenta = "${ansi_magenta}",
        cyan    = "${ansi_cyan}",
        white   = "${ansi_white}",
    },
    brights = {
        black   = "${bright_black}",
        red     = "${bright_red}",
        green   = "${bright_green}",
        yellow  = "${bright_yellow}",
        blue    = "${bright_blue}",
        magenta = "${bright_magenta}",
        cyan    = "${bright_cyan}",
        white   = "${bright_white}",
    },
}
return palette
"""


def generate(variant: str, palette: Palette) -> None:
    write(
        f"{NVIM_LUA_DIR}/palette_{variant.lower().replace(' ', '_')}.lua",
        PALETTE_LUA,
        variant.lower().replace(" ", ""),
        palette,
    )
