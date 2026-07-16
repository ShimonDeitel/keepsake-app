from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGB", (SIZE, SIZE), "#0E1D16")
draw = ImageDraw.Draw(img)

cx, cy = SIZE // 2, SIZE // 2 + 30

# Gift box body: large rounded rectangle filling ~70% of tile.
box_w, box_h = 700, 560
bx0, by0 = cx - box_w // 2, cy - box_h // 2 + 40
bx1, by1 = bx0 + box_w, by0 + box_h
draw.rounded_rectangle([bx0, by0, bx1, by1], radius=36, fill="#C93544")

# Lid (slightly wider band across the top of the box).
lid_h = 110
draw.rounded_rectangle([bx0 - 30, by0 - 40, bx1 + 30, by0 + lid_h], radius=28, fill="#E04B58")

# Vertical ribbon.
ribbon_w = 90
draw.rectangle([cx - ribbon_w // 2, by0 - 40, cx + ribbon_w // 2, by1], fill="#D4AF52")

# Horizontal ribbon (on the lid only).
draw.rectangle([bx0 - 30, by0 + 20, bx1 + 30, by0 + 20 + 90], fill="#D4AF52")

# Bow: two rounded loops + center knot.
bow_y = by0 - 40
draw.ellipse([cx - 170, bow_y - 150, cx - 10, bow_y + 10], fill="#E8C468")
draw.ellipse([cx + 10, bow_y - 150, cx + 170, bow_y + 10], fill="#E8C468")
draw.ellipse([cx - 110, bow_y - 110, cx - 20, bow_y - 20], fill="#0E1D16")
draw.ellipse([cx + 20, bow_y - 110, cx + 110, bow_y - 20], fill="#0E1D16")
draw.ellipse([cx - 50, bow_y - 50, cx + 50, bow_y + 30], fill="#D4AF52")

img.save("/tmp/keepsake_icon.png")
print("saved")
