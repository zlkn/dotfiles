# Single source of truth for every generated theme file.
# aqua ships two variants: aqua_day (light) and aqua_night (dark).

type Palette = dict[str, str]

AQUA_DAY: Palette = {
    "normal": "#4b4c4e",
    "cursor": "#15609f",
    "background": "#ebeae9",
    "selection": "#e0dedc",
    "ansi_black": "#d4d0cd",
    "ansi_red": "#9a4267",
    "ansi_green": "#366e46",
    "ansi_yellow": "#7a5841",
    "ansi_blue": "#395f8c",
    "ansi_magenta": "#714e80",
    "ansi_cyan": "#467d7a",
    "ansi_white": "#536776",
    "bright_black": "#99948e",
    "bright_red": "#9a4267",
    "bright_green": "#366e46",
    "bright_yellow": "#7a5841",
    "bright_blue": "#395f8c",
    "bright_magenta": "#714e80",
    "bright_cyan": "#467d7a",
    "bright_white": "#434548",
    "comment": "#787471",
}

AQUA_NIGHT: Palette = {
    "normal": "#d4d0cd",
    "cursor": "#66a4df",
    "background": "#38383b",
    "selection": "#303032",
    "ansi_black": "#2b2b2e",
    "ansi_red": "#cd8aa2",
    "ansi_green": "#83ac8e",
    "ansi_yellow": "#bf9a7b",
    "ansi_blue": "#84a4ca",
    "ansi_magenta": "#b494c3",
    "ansi_cyan": "#749999",
    "ansi_white": "#9daab4",
    "bright_black": "#787c82",
    "bright_red": "#cd8aa2",
    "bright_green": "#83ac8e",
    "bright_yellow": "#bf9a7b",
    "bright_blue": "#84a4ca",
    "bright_magenta": "#b494c3",
    "bright_cyan": "#749999",
    "bright_white": "#d9d5d2",
    "comment": "#919598",
}

VARIANTS: dict[str, Palette] = {
    "Aqua Day": AQUA_DAY,
    "Aqua Night": AQUA_NIGHT,
}
