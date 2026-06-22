# Setup
E = @.env
A = aliases
$UID = $(id -u).strip()
$GID = $(id -g).strip()

# Source venv
source-bash ~/xonsh_venv/bin/activate

# CONFIG
$XONSH_COLOR_STYLE = 'rrt'
$PROMPT = '{BOLD_GREEN}{user}@{hostname}{BOLD_BLUE} {cwd}{branch_color}{curr_branch: {}}{RESET}{RED}{last_return_code_if_nonzero:[{BOLD_INTENSE_RED}{}{RED}]}{RESET}{BOLD_BLUE}:{RESET} '
$rcfile = '~/.config/xonsh/rc.xsh'
$rcdir = '~/.config/xonsh'
# CONFIG
$EDITOR = 'hx'
$VISUAL = 'hx'
$NIXPKGS_ALLOW_UNFREE = 1


# Installing and loading xontribs
xontrib load coreutils zoxide zoxide_init_cache fish_completer

# Auto-caching of rc files

# CMD Durations
# def _setup_cmd_durations():
# 	"""Show long running commands durations in prompt with option to send notification when terminal is not focused. """

# 	import functools
# 	import subprocess as sp

# 	from xonsh.built_ins import XSH as xsh

# 	LONG_DURATION = xsh.env.get("XONTRIB_CD_LONG_DURATION", 5)  # seconds
# 	TRIGGER_NOTIFICATION = xsh.env.get("XONTRIB_CD_TRIGGER_NOTIFICATION", True)
# 	NOTIFICATION_APP_NAME = xsh.env.get("XONTRIB_CD_NOTIFICATION_APP_NAME", xsh.env.get("TITLE", "xonsh"))

# 	if isinstance(LONG_DURATION, str):
# 	    LONG_DURATION = int(LONG_DURATION)


# 	def _term_program_mapping() -> dict:
# 	    """The app name doesn't match the $TERMPROGRAM . This is to map equivalent ones in OSX"""
# 	    defaults = {"iterm.app": "iTerm2", "apple_terminal": "Terminal", "vscode": "Code", "pycharm": "PyCharm",
# 	                 "kate": "Kate"}
# 	    maps = xsh.env.get("XONTRIB_CD_TERM_PROGRAM_MAP", defaults)
# 	    return {key.lower(): val for key, val in maps.items()}


# 	@functools.lru_cache()
# 	def _darwin_get_app_name(term_program: str):
# 	    maps = _term_program_mapping()
# 	    return maps.get(term_program.lower(), term_program)


# 	def _warn(*args, **kwargs):
# 	    import logging

# 	    logging.warning(*args, **kwargs)


# 	def secs_to_readable(secs: int):
# 	    """

# 	    Parameters
# 	    ----------
# 	    secs

# 	    >>> secs_to_readable(100)
# 	    '1m40s'
# 	    """
# 	    secs = round(secs)
# 	    readable = ""
# 	    hours, remainder = divmod(secs, 3600)
# 	    minutes, seconds = divmod(remainder, 60)
# 	    if hours:
# 	        readable += str(hours) + "h"
# 	    if hours or minutes:
# 	        readable += str(minutes) + "m"
# 	    if hours or minutes or seconds:
# 	        readable += str(seconds) + "s"
# 	    return readable


# 	def is_system(system: str):
# 	    import platform

# 	    return platform.system() == system


# 	@functools.lru_cache(None)
# 	def is_linux_system():
# 	    return is_system("Linux")


# 	@functools.lru_cache(None)
# 	def is_darwin_system():
# 	    return is_system("Darwin")


# 	def _xdotool_window_id():
# 	    try:
# 	        return sp.check_output(["xdotool", "getactivewindow"]).decode().strip()
# 	    except Exception as ex:
# 	        _warn(f"Failed to send notification {ex}. Make sure that xdotool is installed.")


# 	def _linux_is_app_window_focused():
# 	    winid = xsh.env.get("WINDOWID")
# 	    if not winid:
# 	        _warn(
# 	            "Environment variable $WINDOWID is unset. It should be set by the terminal application on shell startup. "
# 	            "Not able to find active window."
# 	        )
# 	        return False
# 	    curr_winid = _xdotool_window_id()
# 	    return curr_winid == winid


# 	def _darwin_is_app_window_focused():
# 	    out = None
# 	    bundle_id = ""
# 	    term_program = ""

# 	    if bundle_id := xsh.env.get("__CFBundleIdentifier"):
# 	        out = sp.check_output(["lsappinfo", "info", "-bundleid", bundle_id])

# 	    elif term_program := xsh.env.get("TERM_PROGRAM"):
# 	        appname = _darwin_get_app_name(term_program)
# 	        out = sp.check_output(["lsappinfo", "info", "-app", appname])

# 	    if not out:
# 	        _warn(
# 	            "xontrib-cmd-durations: "
# 	            f"Application not found by $__CFBundleIdentifier ({bundle_id}) "
# 	            f"and because $TERM_PROGRAM ({repr(term_program)}) "
# 	            f"not found in $XONTRIB_CD_TERM_PROGRAM_MAP:\n"
# 	            f"({_term_program_mapping()})"
# 	        )
# 	        return False

# 	    return b"(in front)" in out


# 	def is_app_window_focused():
# 	    # https://stackoverflow.com/questions/10266281/obtain-active-window-using-python
# 	    if is_darwin_system():
# 	        return _darwin_is_app_window_focused()

# 	    if is_linux_system():
# 	        return _linux_is_app_window_focused()
# 	    return False


# 	def notify_user(hist, readable: str):
# 	    rtn = hist.rtns[-1]
# 	    cmd = hist.inps[-1]

# 	    if is_app_window_focused():
# 	        return

# 	    from notifypy import Notify

# 	    noti = Notify()
# 	    noti.application_name = xsh.shell.prompt_formatter(NOTIFICATION_APP_NAME)
# 	    noti.title = str(f"{cmd}")
# 	    noti.message = f'{"Failed" if rtn else "Done"} in {readable}'
# 	    noti.send()


# 	def long_cmd_duration():
# 	    history = xsh.history
# 	    if not history.tss:
# 	        return

# 	    start_t, end_t = history.tss[-1]
# 	    interval = end_t - start_t

# 	    if interval > LONG_DURATION:
# 	        readable = secs_to_readable(interval)
# 	        if TRIGGER_NOTIFICATION:
# 	            notify_user(history, readable)
# 	        return readable
# 	    return None


# 	xsh.env["PROMPT_FIELDS"]["long_cmd_duration"] = long_cmd_duration
# _setup_cmd_durations()

# Autoxsh
def _setup_autoxsh():
	import os
	_AUTHORIZED_FILE = os.path.join(__xonsh__.env['XONSH_DATA_DIR'], 'xontrib_autoxsh_authorized.txt')
	_IGNORE_FILE = os.path.join(__xonsh__.env['XONSH_DATA_DIR'], 'xontrib_autoxsh_ignore.txt')

	@events.on_chdir
	def auto_cd(olddir, newdir, **kw):
	    target = os.path.join(newdir, '.autoxsh')
	    target = os.path.expanduser(target)
	    has_envfile = os.path.isfile(target)
	    if not has_envfile:
	        return
	    # Deal with authorization
	    open(_AUTHORIZED_FILE, 'a').close()
	    open(_IGNORE_FILE, 'a').close()
	    # check whether dir is ignored
	    with open(_IGNORE_FILE, 'r') as ignore_file:
	        for line in ignore_file.readlines():
	            if target in line:
	                return
	    # check whether dir is authorized
	    authorized = False
	    with open(_AUTHORIZED_FILE, 'r') as trust_file:
	        for line in trust_file.readlines():
	            if target in line:
	                authorized = True
	                break
	    if not authorized:
	        printx('{YELLOW}Unauthorized ".autoxsh" file found in this directory. Authorize and invoke? (y/n/ignore): {RESET}', end='')
	        to_authorize = input().lower()
	        if "y" in to_authorize:
	            authorized = True
	            with open(_AUTHORIZED_FILE, 'a') as trust_file:
	                trust_file.write('{}\n'.format(target))
	        if "ignore" in to_authorize:
	            with open(_IGNORE_FILE, 'a') as ignore_file:
	                ignore_file.write('{}\n'.format(target))
	    if authorized:
	        source -e @(target)
_setup_autoxsh()

# Direnv
def _setup_direnv():
	import json

	def __direnv():
	    r = $(direnv export json)
	    if r:
	        lines = json.loads(r)
	        with __xonsh__.env.swap(UPDATE_OS_ENVIRON=True):  # workaround for https://github.com/74th/xonsh-direnv/issues/2
	            for k, v in lines.items():
	                if v is None:
	                    del __xonsh__.env[k]
	                else:
	                    __xonsh__.env[k] = v

	@events.on_post_init
	def __direnv_post_init(**kwargs) -> None:
	    __direnv()

	@events.on_chdir
	def __direnv_chdir(olddir: str, newdir: str, **kwargs) -> None:
	    if ${...}.get("DIRENV_DIR") is not None:
	        direnv_dir = pf"{__xonsh__.env.get('DIRENV_DIR').strip('-')}"
	        new = pf"{newdir}".absolute()
	        if not set(direnv_dir.parts).issubset(new.parts):
	            __direnv()
	    else:
	        __direnv()

	@events.on_postcommand
	def __direnv_postcommand(cmd: str, rtn: int, out: str or None, ts: list, **kwargs) -> None:
	    __direnv()

_setup_direnv()


# Aliases
A['cd'] = 'z'
A['ls'] = 'eza'
def _claude_sandbox(profile, args):
    import os
    # Live state + credentials (never in the repo), one dir per profile.
    state_dir = os.path.expanduser(f'~/.claude-{profile}')
    # Versioned config, two-way synced with the dotfiles working copy.
    profile_dir = os.path.expanduser(f'~/dotfiles/claude/profiles/{profile}')
    # Create as our user, else docker makes the bind mount root-owned.
    os.makedirs(state_dir, exist_ok=True)
    repo = os.path.realpath(args[0] if args else '.')
    # /voice: compose mounts $XDG_RUNTIME_DIR/pulse and sets PULSE_SERVER so the
    # container records the mic via the host's PipeWire pulse socket. Normally
    # set by the desktop session; fall back to /run/user/$UID for bare TTYs.
    xdg_runtime = __xonsh__.env.get('XDG_RUNTIME_DIR') or f'/run/user/{$UID}'
    with __xonsh__.env.swap(CLAUDE_STATE_DIR=state_dir, CLAUDE_PROFILE_DIR=profile_dir, XDG_RUNTIME_DIR=xdg_runtime):
        docker compose -f ~/.local/share/claude-sandbox/docker-compose.yml run --remove-orphans -v @(f'{repo}:/claude') claude
def _claude_work(args):
    _claude_sandbox('work', args)
A['claude-work'] = _claude_work
def _claude_personal(args):
    _claude_sandbox('personal', args)
A['claude-personal'] = _claude_personal
# Git aliases
A['gs'] = 'git status'
A['ga'] = 'git add'
A['gd'] = 'git diff'
A['gc'] = 'git commit -m'
A['gca'] = 'git commit --amend'
A['gpull'] = 'git pull'
A['gpush'] = 'git push'
A['gbranch'] = 'git branch'
A['gblame'] = 'git blame'

def _try(args):
	"""
		Install provided packages from nix into subshell
	"""
	if not args:
		echo No packages were provided
		return 1

	flake = 'nixpkgs/nixos-unstable#'
	cmd = 'nix shell --impure ' \
			+ ' '.join([flake + arg for arg in args]) \
			+ ' --command xonsh'
	print(cmd)
	@(cmd.split())
A['try'] = _try
A['nrs'] = 'sudo nixos-rebuild switch --flake ~/dotfiles/nix#' + $(hostname)
A['dps'] = 'docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Command}}\t{{.Ports}}\t{{.Size}}"'
A['clip'] = 'xclip -selection clipboard'
A['c'] = 'clip'
A['f'] = 'fzf'
A['y'] = 'yank'
A['s'] = 'source'
A['yt'] = 'youtube-tui'
A['rg'] = 'rga'
A['cdt'] = 'cd $(mktemp -d)'
A['dfh'] = 'df -h /'
A['pip'] = 'uv pip'
A['open'] = 'xdg-open'
def yank_from_history() -> list[str]:
	history = $(history)
	if history:
		return $(echo @(history) | f).split()
	else:
		raise RuntimeError("History is empty")
	
def _yank_from_history():
	cmd = yank_from_history()
	echo @(cmd) | clip
A['yfh'] = _yank_from_history

# Doesnt really work that well,
# prefer using yfh + execute by hand
# def _exec_from_history():
# 	cmd = yank_from_history()
# 	@(cmd)
# A['efh'] = _exec_from_history

# The same as efh
# def _sudo_exec_from_history():
# 	cmd = yank_from_history()
# 	sudo xonsh -c @(' '.join(cmd))
# A['sefh'] = _sudo_exec_from_history

def _txr(args):
	if len(args) == 2:
		matched_files = $(rg -l @(args[0]))
		echo "Matched files: "@(matched_files)
		if matched_files:
			echo @(matched_files) | xargs sed -i @(f"s/{args[0]}/{args[1]}/g") 
		else:
			echo "No files were matched"
			return 1
		return 0
	else:
		echo "Pass two arguments"
		return 1
A['txr'] = _txr

def _dlute():
	s = $XDG_DATA_HOME
	mkdir -p @(s)/LuteData
	mkdir -p @(s)/LuteDataBackup
	docker start lute || docker run -d --name lute -p 5001:5001 \
		-v @(s)/LuteData:/lute_data \
		-v @(s)/LuteDataBackup:/lute_backup jzohrab/lute3
A['dlute'] = _dlute

def _dkill(args):
	args = $(docker ps -q).splitlines() if not args else args
	if args:
		docker kill @(args)
	else:
		echo "No containers are running"
		return 1
A['dkill'] = _dkill

def _cut_mp4(args):
	if len(args) != 2:
		echo pass Start and End arguments
		return 1
	start = args[0]
	end = args[1]

	if not `orig.mp4`:
		echo orig.mp4 file does not exist
		return 1

	ffmpeg -ss @(start) -to @(end) -i orig.mp4 -c copy output.mp4

A['cut-mp4'] = _cut_mp4

def _cc(args):
	if len(args) != 1:
		echo provide template name
		return 1
	cp -r ~/.config/templates/@(args[0])/. ./ 
A['cc'] = _cc
	

# TODO: add yank once they fix it in https://github.com/xonsh/xonsh/pull/6159

# Functions

