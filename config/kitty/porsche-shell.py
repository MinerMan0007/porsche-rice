# Run by porsche.conf: new kitty windows use zsh, if it is installed and you have
# not chosen a shell other than bash. Your login shell is not changed.
import os, pwd, shutil

if shutil.which("zsh") and os.path.basename(pwd.getpwuid(os.getuid()).pw_shell) in ("bash", "sh", ""):
    print("shell zsh")
