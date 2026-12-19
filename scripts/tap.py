"""Print the centre of the first on-screen button whose text matches a wanted label."""
import re
import subprocess
import sys

WANTED = [
    "accept & continue", "accept and continue", "use without an account",
    "no thanks", "not now", "got it", "next", "continue", "skip",
]

def dump():
    subprocess.run(["adb", "shell", "uiautomator", "dump", "/sdcard/ui.xml"],
                   capture_output=True)
    out = subprocess.run(["adb", "shell", "cat", "/sdcard/ui.xml"], capture_output=True)
    return out.stdout.decode("utf-8", "ignore")

xml = dump()
best = None
for want in WANTED:
    for m in re.finditer(r'text="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
        if want in m.group(1).lower():
            x = (int(m.group(2)) + int(m.group(4))) // 2
            y = (int(m.group(3)) + int(m.group(5))) // 2
            best = (x, y, m.group(1))
            break
    if best:
        break
if best:
    print(f"{best[0]} {best[1]}")
    print(f"tapping: {best[2]}", file=sys.stderr)
