from libqtile import bar, layout, qtile, widget
from libqtile.log_utils import logger
from libqtile.config import Click, Drag, Group, Key, Match, Screen
from libqtile.lazy import lazy
from libqtile.utils import guess_terminal
import os

mod = "mod4"
terminal = guess_terminal()
# alacritty_xonsh_cmd = "alacritty -e uv run --with=xonsh --with=xontrib-fish-completer --with=xontrib-zoxide --with=notify-py --with=tokenize-output --with=xontrib-dotdot xonsh"
alacritty_xonsh_cmd = "alacritty -e /home/yourname/xonsh_venv/bin/python -m xonsh"


def test_func(_):
    logger.critical(os.getenv("PATH", "placeholder"))


def show_bar_and_cmd(qtile):
    bar = qtile.current_screen.top
    if not bar.is_show():
        bar.show(True)
    qtile.cmd_spawncmd()


def focus_and_fullscreen(qtile):
    grp = qtile.current_group
    if len(grp.windows) == 1:
        w = grp.windows[0]
        w.focus(warp=False)
        w.toggle_fullscreen()
    else:
        qtile.notify("Multiple windows present; not toggling.")


# helper to move a window to the next screen
def move_to_next_screen(qtile):
    win = qtile.current_window
    if not win:
        return
    scrs = qtile.screens
    cur = qtile.current_screen.index
    nxt = (cur + 1) % len(scrs)
    # use the window’s toscreen to actually move it
    win.toscreen(nxt)
    win.focus(warp=True)

    # now manually warp the pointer to the center of that window
    try:
        # win.window is the low-level XWindow with warp_pointer()
        w = win.window
        w.warp_pointer(win.width // 2, win.height // 2)
        logger.debug("Warped pointer to %s@%s", win.width // 2, win.height // 2)
    except Exception as e:
        logger.error("Pointer warp failed: %s", e)


keys = [
    # Focus on the app of the screen (mostly used to enter fullscreen in games)
    Key([mod, "shift"], "f", lazy.function(focus_and_fullscreen)),
    # Move focused window to the next monitor
    Key(
        [mod, "shift"],
        "n",
        lazy.function(move_to_next_screen),
        desc="Move window and cursor to the next monitor",
    ),  # Switch between windows
    Key([mod], "comma", lazy.next_screen(), desc="Focus next monitor"),
    Key(
        [],
        "XF86MonBrightnessUp",
        lazy.spawn("brightnessctl set 10%+"),
        desc="Increase screen brightness by 10%",
    ),
    Key(
        [],
        "XF86MonBrightnessDown",
        lazy.spawn("brightnessctl set 10%-"),
        desc="Decrease screen brightness by 10%",
    ),
    Key([mod], "h", lazy.layout.left(), desc="Move focus to left"),
    Key(
        [], "Print", lazy.spawn("flameshot gui"), desc="Screenshot (flameshot)"
    ),  # laptop
    # catches your special key (Meta+Shift+S)
    Key(
        [mod, "shift"], "s", lazy.spawn("flameshot gui"), desc="Screenshot (flameshot)"
    ),  # desktop, should work on the laptop as well
    Key([mod], "l", lazy.layout.right(), desc="Move focus to right"),
    Key([mod], "j", lazy.layout.down(), desc="Move focus down"),
    Key([mod], "k", lazy.layout.up(), desc="Move focus up"),
    # Key([mod], "space", lazy.layout.next(), desc="Move window focus to other window"),
    # Move windows between left/right columns or move up/down in current stack.
    # Moving out of range in Columns layout will create new column.
    Key(
        [mod, "shift"], "h", lazy.layout.shuffle_left(), desc="Move window to the left"
    ),
    Key(
        [mod, "shift"],
        "l",
        lazy.layout.shuffle_right(),
        desc="Move window to the right",
    ),
    Key([mod, "shift"], "j", lazy.layout.shuffle_down(), desc="Move window down"),
    Key([mod, "shift"], "k", lazy.layout.shuffle_up(), desc="Move window up"),
    # Grow windows. If current window is on the edge of screen and direction
    # will be to screen edge - window would shrink.
    Key([mod, "control"], "h", lazy.layout.grow_left(), desc="Grow window to the left"),
    Key(
        [mod, "control"], "l", lazy.layout.grow_right(), desc="Grow window to the right"
    ),
    Key([mod, "control"], "j", lazy.layout.grow_down(), desc="Grow window down"),
    Key([mod, "control"], "k", lazy.layout.grow_up(), desc="Grow window up"),
    Key([mod], "n", lazy.layout.normalize(), desc="Reset all window sizes"),
    # Key(
    #     [mod, "shift"],
    #     "Return",
    #     lazy.layout.toggle_split(),
    #     desc="Toggle between split and unsplit sides of stack",
    # ),
    Key(
        [mod],
        "Return",
        lazy.spawn(alacritty_xonsh_cmd),
        desc="Launch terminal",
    ),
    # Toggle between different layouts as defined below
    # Key([mod], "Tab", lazy.next_layout(), desc="Toggle between layouts"),
    Key([mod], "q", lazy.window.kill(), desc="Kill focused window"),
    Key([mod], "f", lazy.hide_show_bar("top")),
    Key(  # perhaps this has its uses, but currently, to me its useless
        [mod],
        "t",
        lazy.window.toggle_floating(),
        desc="Toggle floating on the focused window",
    ),
    Key([mod, "control"], "r", lazy.reload_config(), desc="Reload the config"),
    Key(
        [mod],
        "r",
        lazy.function(show_bar_and_cmd),
        desc="Spawn a command using a prompt widget",
    ),
    Key([mod], "d", lazy.spawn("rofi -show drun")),
    Key([mod], "s", lazy.spawn("rofi -show run")),
    # Key([mod], "s", lazy.function(test_func)),
    Key([], "F8", lazy.spawn("pamixer -i 10 &")),
    Key([], "F7", lazy.spawn("pamixer -d 10 &")),
    Key([], "XF86AudioMute", lazy.spawn("pamixer -t &")),
    Key([mod], "space", lazy.widget["keyboardlayout"].next_keyboard()),
]

# Add key bindings to switch VTs in Wayland.
# We can't check qtile.core.name in default config as it is loaded before qtile is started
# We therefore defer the check until the key binding is run by using .when(func=...)
for vt in range(1, 8):
    keys.append(
        Key(
            ["control", "mod1"],
            f"f{vt}",
            lazy.core.change_vt(vt).when(func=lambda: qtile.core.name == "wayland"),
            desc=f"Switch to VT{vt}",
        )
    )


groups = [
    Group(
        "1",
        spawn=[alacritty_xonsh_cmd],
        screen_affinity=0,
    ),
    Group("2"),
    Group("3", spawn=["brave"], screen_affinity=1),
    Group("4"),
    Group("5"),
    Group("6", spawn=["Telegram"], screen_affinity=1),
    Group("7"),
    Group("8"),
    Group("9", spawn=["spotify"], screen_affinity=0),
]

for i in groups:
    keys.extend(
        [
            # mod + group number = switch to group
            Key(
                [mod],
                i.name,
                lazy.group[i.name].toscreen(),
                desc=f"Switch to group {i.name}",
            ),
            # mod + shift + group number = switch to & move focused window to group
            Key(
                [mod, "shift"],
                i.name,
                lazy.window.togroup(i.name, switch_group=True),
                desc=f"Switch to & move focused window to group {i.name}",
            ),
            # Or, use below if you prefer not to switch to that group.
            # # mod + shift + group number = move focused window to group
            # Key([mod, "shift"], i.name, lazy.window.togroup(i.name),
            #     desc="move focused window to group {}".format(i.name)),
        ]
    )

layout_settings = {
    "border_width": 2,
    "border_focus": "#565a5b",
    "margin": 15,
}
layouts = [
    layout.MonadTall(**layout_settings),
    layout.Bsp(**layout_settings),
    layout.Columns(**layout_settings),
    layout.Floating(**layout_settings),
    layout.Matrix(**layout_settings),
    layout.Max(**layout_settings),
    layout.Plasma(**layout_settings),
    layout.RatioTile(**layout_settings),
    layout.ScreenSplit(**layout_settings),
    layout.Slice(**layout_settings),
    layout.Spiral(**layout_settings),
    layout.Stack(**layout_settings),
    layout.Tile(**layout_settings),
    layout.TreeTab(**layout_settings),
    layout.VerticalTile(**layout_settings),
    layout.MonadThreeCol(**layout_settings),
    layout.MonadWide(**layout_settings),
    layout.Zoomy(**layout_settings),
]

widget_defaults = dict(
    font="JetBrains Mono",
    fontsize=14,
    padding=3,
)
extension_defaults = widget_defaults.copy()


# Qtile sets screens from right to left, meaning the first screen in the list is the main one (I usually have it on the right)
screens = [
    Screen(
        top=bar.Bar(
            [
                # widget.CurrentLayout(),
                widget.GroupBox(),
                widget.Prompt(),
                widget.WindowName(),
                widget.Chord(
                    chords_colors={
                        "launch": ("#ff0000", "#ffffff"),
                    },
                    name_transform=lambda name: name.upper(),
                ),
                # NB Systray is incompatible with Wayland, consider using StatusNotifier instead
                # widget.StatusNotifier(),
                widget.Systray(),
                widget.PulseVolume(fmt="Vol: {}"),
                widget.KeyboardLayout(
                    # Regular
                    # configured_keyboards=["us", "ru"],
                    # display_map={"us": "EN", "ru": "RU"},
                    # Regular with serbian
                    configured_keyboards=["us", "ru", "rs(latin)"],
                    display_map={"us": "EN", "ru": "RU", "rs(latin)": "RS"},
                    # For learning serbian
                    # TODO... fix why russian is broken here
                    # configured_keyboards=["rs(latin)", "us"],
                    # display_map={"rs(latin)": "RS", "us": "EN"},
                    update_interval=1,
                ),
                widget.Clock(format="%Y-%m-%d %a %I:%M %p"),
            ],
            24,
            # border_width=[2, 0, 2, 0],  # Draw top and bottom borders
            # border_color=["ff00ff", "000000", "ff00ff", "000000"]  # Borders are magenta
        ),
        # You can uncomment this variable if you see that on X11 floating resize/moving is laggy
        # By default we handle these events delayed to already improve performance, however your system might still be struggling
        # This variable is set to None (no cap) by default, but you can set it to 60 to indicate that you limit it to 60 events per second
        # x11_drag_polling_rate = 60,
    ),
    Screen(
        top=bar.Bar(
            [
                # widget.CurrentLayout(),
                widget.GroupBox(),
                widget.Prompt(),
                widget.WindowName(),
                widget.Chord(
                    chords_colors={
                        "launch": ("#ff0000", "#ffffff"),
                    },
                    name_transform=lambda name: name.upper(),
                ),
                widget.PulseVolume(fmt="Vol: {}"),
                widget.KeyboardLayout(
                    configured_keyboards=["us", "ru", "rs(latin)"],
                    display_map={"us": "EN", "ru": "RU", "rs(latin)": "RS"},
                    update_interval=1,
                ),
                widget.Clock(format="%Y-%m-%d %a %I:%M %p"),
            ],
            24,
            # border_width=[2, 0, 2, 0],  # Draw top and bottom borders
            # border_color=["ff00ff", "000000", "ff00ff", "000000"]  # Borders are magenta
        ),
        # You can uncomment this variable if you see that on X11 floating resize/moving is laggy
        # By default we handle these events delayed to already improve performance, however your system might still be struggling
        # This variable is set to None (no cap) by default, but you can set it to 60 to indicate that you limit it to 60 events per second
        # x11_drag_polling_rate = 60,
    ),
]

# Drag floating layouts.
mouse = [
    Drag(
        [mod],
        "Button1",
        lazy.window.set_position_floating(),
        start=lazy.window.get_position(),
    ),
    Drag(
        [mod], "Button3", lazy.window.set_size_floating(), start=lazy.window.get_size()
    ),
    Click([mod], "Button2", lazy.window.bring_to_front()),
]

dgroups_key_binder = None
dgroups_app_rules = []  # type: list
follow_mouse_focus = True
bring_front_click = False
floats_kept_above = True
cursor_warp = False
floating_layout = layout.Floating(
    float_rules=[
        # Run the utility of `xprop` to see the wm class and name of an X client.
        *layout.Floating.default_float_rules,
        Match(wm_class="confirmreset"),  # gitk
        Match(wm_class="makebranch"),  # gitk
        Match(wm_class="maketag"),  # gitk
        Match(wm_class="ssh-askpass"),  # ssh-askpass
        Match(title="branchdialog"),  # gitk
        Match(title="pinentry"),  # GPG key password entry
    ]
)
auto_fullscreen = True
focus_on_window_activation = "smart"
reconfigure_screens = True

# If things like steam games want to auto-minimize themselves when losing
# focus, should we respect this or not?
auto_minimize = True

# When using the Wayland backend, this can be used to configure input devices.
wl_input_rules = None

# xcursor theme (string or None) and size (integer) for Wayland backend
wl_xcursor_theme = None
wl_xcursor_size = 24

# XXX: Gasp! We're lying here. In fact, nobody really uses or cares about this
# string besides java UI toolkits; you can see several discussions on the
# mailing lists, GitHub issues, and other WM documentation that suggest setting
# this string if your java app doesn't work correctly. We may as well just lie
# and say that we're a working one by default.
#
# We choose LG3D to maximize irony: it is a 3D non-reparenting WM written in
# java that happens to be on java's whitelist.
wmname = "LG3D"
