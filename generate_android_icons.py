import os
from collections import deque
from PIL import Image

base_dir = r"d:\Duo"
icon_path = os.path.join(base_dir, "duo_logo_pack", "PNG", "02_App_Icon.png")
res_dir = os.path.join(base_dir, "mobile", "android", "app", "src", "main", "res")

src_icon = Image.open(icon_path).convert("RGBA")

# Flood-fill outer warm-ivory margin outside the dark green squircle to transparent
# so Android launcher icons have clean transparent corners.
w, h = src_icon.size
px = src_icon.load()
visited = set()
q = deque([(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)])
for pt in q:
    visited.add(pt)

while q:
    x, y = q.popleft()
    r, g, b, a = px[x, y]
    # Warm ivory outer background is bright (R,G,B > 220)
    if r > 220 and g > 215 and b > 200:
        px[x, y] = (r, g, b, 0)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in visited:
                visited.add((nx, ny))
                q.append((nx, ny))

# Crop to bounding box of the squircle
bbox = src_icon.getbbox()
if bbox:
    src_icon = src_icon.crop(bbox)

# Mipmap densities and standard icon sizes
densities = {
    "mipmap-mdpi": (48, 108),
    "mipmap-hdpi": (72, 162),
    "mipmap-xhdpi": (96, 216),
    "mipmap-xxhdpi": (144, 324),
    "mipmap-xxxhdpi": (192, 432),
}

for folder, (std_size, adapt_size) in densities.items():
    folder_path = os.path.join(res_dir, folder)
    os.makedirs(folder_path, exist_ok=True)

    # 1. Adaptive Foreground Icons (safe zone ~66% of adapt_size)
    fg = Image.new("RGBA", (adapt_size, adapt_size), (0, 0, 0, 0))
    target_icon_size = int(adapt_size * 0.66)
    resized_icon = src_icon.resize((target_icon_size, target_icon_size), Image.Resampling.LANCZOS)
    offset = ((adapt_size - target_icon_size) // 2, (adapt_size - target_icon_size) // 2)
    fg.paste(resized_icon, offset, resized_icon)
    fg.save(os.path.join(folder_path, "ic_launcher_foreground.png"), "PNG")

    # 2. Standard Legacy Launcher Icon
    legacy = src_icon.resize((std_size, std_size), Image.Resampling.LANCZOS)
    legacy.save(os.path.join(folder_path, "ic_launcher.png"), "PNG")

    # 3. Round Launcher Icon
    round_icon = src_icon.resize((std_size, std_size), Image.Resampling.LANCZOS)
    round_icon.save(os.path.join(folder_path, "ic_launcher_round.png"), "PNG")
    print(f"Generated {folder}: std={std_size}x{std_size}, adapt={adapt_size}x{adapt_size}")

# 4. Native Splash Image (drawable/launch_image.png)
drawable_dir = os.path.join(res_dir, "drawable")
os.makedirs(drawable_dir, exist_ok=True)
splash_img = src_icon.resize((240, 240), Image.Resampling.LANCZOS)
splash_img.save(os.path.join(drawable_dir, "launch_image.png"), "PNG")
print("Generated drawable/launch_image.png (240x240)")
print("Android icon generation completed successfully.")
