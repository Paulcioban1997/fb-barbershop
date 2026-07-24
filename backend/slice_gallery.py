from pathlib import Path

from PIL import Image

root = Path(r"C:\Python-Projects\Projet FB_Barbershop")
source = root / "assets" / "gallery" / "Galerie de coupes.png"
out_dir = root / "frontend" / "assets" / "images" / "gallery"
out_dir.mkdir(parents=True, exist_ok=True)

img = Image.open(source).convert("RGB")

# Manual crop boxes per haircut image in the source board.
# Format: (x1, y1, x2, y2)
# Wider boxes are used to reduce zoom and show more of each cut.
boxes = [
    (56, 148, 340, 378),    # 01 Faux Hawk
    (344, 148, 628, 378),   # 02 Degrade bas
    (632, 148, 916, 378),   # 03 Spiky
    (920, 148, 1204, 378),  # 04 Ligne courbee
    (1208, 148, 1492, 378), # 05 Afro taper
    (56, 458, 340, 688),    # 06 Pompadour
    (344, 458, 628, 688),   # 07 Texture destructuree
    (632, 458, 916, 688),   # 08 Crop francais
    (936, 458, 1220, 688),  # 09 Side part (decale a droite pour differencier du 06)
    (1208, 458, 1492, 688), # 10 Buzz cut
    (56, 752, 340, 968),    # 11 Design courbe
    (344, 752, 628, 968),   # 12 Degrade barbe
    (632, 752, 916, 968),   # 13 Haut rayure
    (930, 752, 1214, 968),  # 14 Skin fade (angle distinct du 13)
    (1208, 752, 1492, 968), # 15 Ligne horizontale
]

for index, (x1, y1, x2, y2) in enumerate(boxes, start=1):
    crop = img.crop((x1, y1, x2, y2))
    out = out_dir / f"haircut_{index:02d}.png"
    crop.save(out, format="PNG", optimize=True)

print(f"done: generated {len(boxes)} gallery images")
