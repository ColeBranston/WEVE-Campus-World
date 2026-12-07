"""Rebuild weve_campus from the three building mods next to it.

weve_campus holds no building code of its own: buildings/<id>/ is a copy of each building mod's Lua files and
data, and textures/ is the union of their textures. Run this after changing any of the three mods:

    python weve_campus/tools/sync.py
"""
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent          # .../mods/weve_campus
MODS = HERE.parent
BUILDINGS = {"aceb": "amit_chakma_engineering", "seb": "spencer_engineering", "teb": "thompson_engineering"}
FILES = ["init.lua", "weve.lua", "weve_furniture.lua", "weve_poi.lua", "debug_render.lua", "poi_content.lua",
         "weve_decor.lua", "aceb_data.lua", "seb_data.lua", "seb_finishes.lua", "teb_data.lua", "teb_room_signs.lua", "teb_plan_doors.lua"]

shutil.rmtree(HERE / "buildings", ignore_errors=True)
shutil.rmtree(HERE / "textures", ignore_errors=True)
(HERE / "textures").mkdir()
seen = {}
for bid, mod in BUILDINGS.items():
    src, dst = MODS / mod, HERE / "buildings" / bid
    dst.mkdir(parents=True)
    for f in FILES:
        if (src / f).exists():
            shutil.copy2(src / f, dst / f)
    for t in sorted((src / "textures").glob("*.png")):
        data = t.read_bytes()
        if t.name in seen and seen[t.name] != data:
            raise SystemExit(f"texture {t.name} differs between building mods")
        seen[t.name] = data
        (HERE / "textures" / t.name).write_bytes(data)
print(f"weve_campus: {len(BUILDINGS)} buildings, {len(seen)} textures")
