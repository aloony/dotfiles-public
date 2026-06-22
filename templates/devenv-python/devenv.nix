{pkgs, ...}: {
  packages = with pkgs; [
  ];

  languages.python = {
    enable = true;
    venv.enable = true;
    venv.requirements = builtins.readFile ./requirements.txt;
  };

  dotenv.enable = true;
}
