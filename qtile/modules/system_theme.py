import os
import random
import subprocess


class SystemTheme:
    @staticmethod
    def apply_theme(wallpaper_path: str | None):
        if wallpaper_path is not None:
            SystemTheme._set_wallpaper(wallpaper_path)
            SystemTheme._set_system_theme(wallpaper_path)

    @staticmethod
    def choose_random_wallpaper(wallpaper_dir: str) -> str | None:
        wallpaper_dir = os.path.expanduser(wallpaper_dir)
        files = [
            os.path.join(wallpaper_dir, f)
            for f in os.listdir(wallpaper_dir)
            if os.path.isfile(os.path.join(wallpaper_dir, f))
        ]

        if files:
            return random.choice(files)
        else:
            return None

    @staticmethod
    def _set_system_theme(wallpaper_path: str):
        cmd = """
            wallust run --check-contrast
        """
        subprocess.run([*cmd.split(), wallpaper_path])

    @staticmethod
    def _set_wallpaper(wallpaper_path: str):
        cmd = """
            nitrogen --set-zoom-fill
        """
        subprocess.run([*cmd.split(), wallpaper_path])
