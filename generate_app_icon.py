from PIL import Image, ImageDraw
import math
import os

def create_app_icon(size=1024):
    img = Image.new('RGBA', (size, size), (255, 255, 255, 255))
    draw = ImageDraw.Draw(img)

    corner_radius = int(size * 0.225)
    mask = Image.new('L', (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle([(0, 0), (size - 1, size - 1)], radius=corner_radius, fill=255)

    for y in range(size):
        for x in range(size):
            if mask.getpixel((x, y)) == 0:
                continue
            ratio = y / size
            r = int(245 + (232 - 245) * ratio)
            g = int(247 + (236 - 247) * ratio)
            b = int(250 + (240 - 250) * ratio)
            img.putpixel((x, y), (r, g, b, 255))

    center = size // 2
    outer_radius = int(size * 0.42)
    inner_radius = int(size * 0.32)
    ring_width = outer_radius - inner_radius

    for angle_deg in range(-45, 226):
        angle_rad = math.radians(angle_deg)
        progress = (angle_deg + 45) / 270

        for r in range(inner_radius, outer_radius + 1):
            ratio_in_ring = (r - inner_radius) / ring_width if ring_width > 0 else 0

            x = center + int(r * math.cos(angle_rad))
            y = center + int(r * math.sin(angle_rad))

            if not (0 <= x < size and 0 <= y < size):
                continue
            if mask.getpixel((x, y)) == 0:
                continue

            blue_r = int(74 + (53 - 74) * (progress * 0.6 + ratio_in_ring * 0.4))
            blue_g = int(144 + (122 - 144) * (progress * 0.6 + ratio_in_ring * 0.4))
            blue_b = int(226 + (189 - 226) * (progress * 0.6 + ratio_in_ring * 0.4))

            img.putpixel((x, y), (blue_r, blue_g, blue_b, 255))

    clock_radius = int(size * 0.12)
    clock_line_width = max(int(size * 0.018), 3)
    clock_color = (40, 40, 40, 255)

    draw.ellipse(
        [(center - clock_radius, center - clock_radius),
         (center + clock_radius, center + clock_radius)],
        outline=clock_color,
        width=clock_line_width
    )

    hour_length = int(clock_radius * 0.55)
    minute_length = int(clock_radius * 0.75)

    hour_angle = math.radians(-150)
    hour_x = center + int(hour_length * math.cos(hour_angle))
    hour_y = center + int(hour_length * math.sin(hour_angle))
    draw.line([(center, center), (hour_x, hour_y)], fill=clock_color, width=clock_line_width + 2)

    minute_angle = math.radians(-60)
    minute_x = center + int(minute_length * math.cos(minute_angle))
    minute_y = center + int(minute_length * math.sin(minute_angle))
    draw.line([(center, center), (minute_x, minute_y)], fill=clock_color, width=clock_line_width)

    dot_radius = max(clock_line_width + 1, 4)
    draw.ellipse(
        [(center - dot_radius, center - dot_radius),
         (center + dot_radius, center + dot_radius)],
        fill=clock_color
    )

    final = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    final.paste(img, (0, 0), mask)

    return final

if __name__ == '__main__':
    base_dir = '/Users/lian/Xcode/Xiuxi'

    print('正在生成 1024x1024 源图...')
    icon_1024 = create_app_icon(1024)
    icon_1024.save(os.path.join(base_dir, 'AppIcon_1024.png'), 'PNG')
    print(f'✓ 已生成 AppIcon_1024.png')

    sizes = {
        'icon_16x16.png': 16,
        'icon_16x16@2x.png': 32,
        'icon_32x32.png': 32,
        'icon_32x32@2x.png': 64,
        'icon_128x128.png': 128,
        'icon_128x128@2x.png': 256,
        'icon_256x256.png': 256,
        'icon_256x256@2x.png': 512,
        'icon_512x512.png': 512,
        'icon_512x512@2x.png': 1024,
    }

    spec_iconset_dir = os.path.join(base_dir, '.trae/specs/11-redesign-icon-popover-ring-ui/AppIcon.iconset')
    os.makedirs(spec_iconset_dir, exist_ok=True)

    print('\n生成 .trae/specs/11-redesign-icon-popover-ring-ui/AppIcon.iconset/ 图标:')
    for filename, size in sizes.items():
        resized = icon_1024.resize((size, size), Image.LANCZOS)
        filepath = os.path.join(spec_iconset_dir, filename)
        resized.save(filepath, 'PNG')
        print(f'  ✓ {filename} ({size}x{size})')

    main_iconset_dir = os.path.join(base_dir, 'AppIcon.iconset')
    os.makedirs(main_iconset_dir, exist_ok=True)

    print('\n更新 AppIcon.iconset/ 图标:')
    for filename, size in sizes.items():
        resized = icon_1024.resize((size, size), Image.LANCZOS)
        filepath = os.path.join(main_iconset_dir, filename)
        resized.save(filepath, 'PNG')
        print(f'  ✓ {filename} ({size}x{size})')

    print('\n所有图标文件已成功生成！')