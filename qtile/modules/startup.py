from libqtile import hook, qtile
from modules.system_theme import SystemTheme

wallpaper_path = SystemTheme.choose_random_wallpaper("~/Walls")


@hook.subscribe.startup
def hide_bar():
    qtile.hide_show_bar("all")


@hook.subscribe.startup
def set_wallpaper():
    SystemTheme.apply_theme(wallpaper_path)


# Moves browser to the second (1) screen. Rewrite this better later
@hook.subscribe.startup_complete
def autostart():
    qtile.groups_map["3"].toscreen(1)
