#!/usr/bin/env python3
"""Imports Art/ into Shared/JunoArt.xcassets (compiled into both the Juno app and
the JunoMessages extension) under the names the app asks for (see
Juno/Design/ArtLibrary.swift). Re-run any time art changes.

  Art/photos/crossing_<city>.jpg         -> stamp-<city>
  Art/photos/crossing_<city>_friend.jpg  -> stamp-<city>-friend
  Art/faces/<colour>-<n>.png             -> face-<colour>-<n>  (the 24 OnlyBills 3D faces;
                                            plus face-<name> aliases taken from
                                            Art/manifest.json "friends")
  Art/textures/paper_cream.jpg           -> paper
  Art/props/prop_<x>.png                 -> prop-<x>
  Art/icons/app_icon_globe_a.png         -> AppIcon (alpha flattened)

Anything missing keeps its generated placeholder. Uses macOS `sips` to resize.
"""
import json, os, re, shutil, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "Art")
CAT = os.path.join(ROOT, "Juno", "Resources", "Assets.xcassets")   # app icon only
OUT = os.path.join(ROOT, "Shared", "JunoArt.xcassets")

def sips_resize(src, dst, size, fmt):
    subprocess.run(["sips", "-Z", str(size), "-s", "format", fmt, src, "--out", dst],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def imageset(name, src, size):
    folder = os.path.join(OUT, f"{name}.imageset")
    shutil.rmtree(folder, ignore_errors=True)
    os.makedirs(folder)
    ext = "png" if src.lower().endswith(".png") else "jpg"
    fname = f"{name}.{ext}"
    sips_resize(src, os.path.join(folder, fname), size, "png" if ext == "png" else "jpeg")
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump({"images": [{"filename": fname, "idiom": "universal"}],
                   "info": {"author": "xcode", "version": 1}}, f, indent=2)
    return name

def main():
    if not os.path.isdir(ART):
        print("No Art/ folder, nothing to import"); return
    os.makedirs(OUT, exist_ok=True)
    done = []
    photos = os.path.join(ART, "photos")
    for f in sorted(os.listdir(photos)) if os.path.isdir(photos) else []:
        m = re.match(r"crossing_([a-z]+)(_friend)?\.(jpg|jpeg|png)$", f)
        if m:
            done.append(imageset(f"stamp-{m.group(1)}" + ("-friend" if m.group(2) else ""), os.path.join(photos, f), 768))
    faces = os.path.join(ART, "faces")
    for f in sorted(os.listdir(faces)) if os.path.isdir(faces) else []:
        m = re.match(r"([a-z]+-[0-9])\.png$", f)
        if m:
            done.append(imageset(f"face-{m.group(1)}", os.path.join(faces, f), 240))
    # Per-person aliases from the manifest (the source of truth): face-you, face-maya, ...
    manifest = os.path.join(ART, "manifest.json")
    if os.path.exists(manifest):
        with open(manifest) as f:
            people = json.load(f).get("friends", [])
        for p in people:
            face = p.get("face")
            if face and os.path.exists(os.path.join(ART, face)):
                done.append(imageset(f"face-{p['name'].lower()}", os.path.join(ART, face), 240))
    paper = os.path.join(ART, "textures", "paper_cream.jpg")
    if os.path.exists(paper):
        done.append(imageset("paper", paper, 1200))
    props = os.path.join(ART, "props")
    for f in sorted(os.listdir(props)) if os.path.isdir(props) else []:
        m = re.match(r"prop_([a-z]+)\.png$", f)
        if m:
            done.append(imageset(f"prop-{m.group(1)}", os.path.join(props, f), 360))
    icon = os.path.join(ART, "icons", "app_icon_globe_a.png")
    if os.path.exists(icon):
        with tempfile.TemporaryDirectory() as tmp:
            jpg = os.path.join(tmp, "icon.jpg")
            sips_resize(icon, jpg, 1024, "jpeg")       # flattens alpha
            sips_resize(jpg, os.path.join(CAT, "AppIcon.appiconset", "AppIcon.png"), 1024, "png")
        done.append("AppIcon")
    imsg = os.path.join(ART, "icons", "imessage_icon_1024x768.png")
    if os.path.exists(imsg):
        d = os.path.join(OUT, "iMessage App Icon.stickersiconset")
        os.makedirs(d, exist_ok=True)
        specs = [("iphone", "60x45", [2, 3]), ("ipad", "67x50", [2]), ("ipad", "74x55", [2]),
                 ("universal", "27x20", [2, 3]), ("universal", "32x24", [2, 3]), ("ios-marketing", "1024x768", [1])]
        imgs = []
        for idiom, size, scales in specs:
            w, h = map(float, size.split("x"))
            for sc in scales:
                fn = f"icon-{size}@{sc}x.png"
                subprocess.run(["sips", "-z", str(int(h * sc)), str(int(w * sc)), "-s", "format", "png", imsg,
                                "--out", os.path.join(d, fn)], check=True, stdout=subprocess.DEVNULL)
                e = {"filename": fn, "idiom": idiom, "scale": f"{sc}x", "size": size}
                if idiom == "universal":
                    e["platform"] = "ios"
                imgs.append(e)
        with open(os.path.join(d, "Contents.json"), "w") as f:
            json.dump({"images": imgs, "info": {"author": "xcode", "version": 1}}, f, indent=2)
        done.append("iMessage App Icon")
    print(f"Imported {len(done)} assets: " + ", ".join(done))

if __name__ == "__main__":
    main()
