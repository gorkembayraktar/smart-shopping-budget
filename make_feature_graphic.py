from PIL import Image, ImageDraw, ImageFilter

# Create base canvas (1024x500) with brand color (Deep Purple)
bg_color = (48, 25, 84) # Deep purple
canvas = Image.new('RGB', (1024, 500), bg_color)
draw = ImageDraw.Draw(canvas)

# Let's add a subtle background pattern or gradient
for i in range(500):
    r = int(48 + (70-48) * (i/500))
    g = int(25 + (35-25) * (i/500))
    b = int(84 + (120-84) * (i/500))
    draw.line([(0, i), (1024, i)], fill=(r,g,b))

try:
    img1 = Image.open('resim_1.png').convert("RGBA")
    img2 = Image.open('resim_2.png').convert("RGBA")
    
    # Target height for screenshots: 400px (leaves 50px margin top/bottom)
    def resize_with_ratio(img, target_height):
        aspect = img.width / img.height
        new_width = int(target_height * aspect)
        return img.resize((new_width, target_height), Image.Resampling.LANCZOS)

    img1_resized = resize_with_ratio(img1, 400)
    img2_resized = resize_with_ratio(img2, 400)

    # Calculate positions to center them nicely side-by-side
    total_width = img1_resized.width + img2_resized.width + 40 # 40px spacing
    start_x = (1024 - total_width) // 2
    y_pos = 50

    # Draw shadow helper
    def draw_shadow(canvas, x, y, w, h):
        shadow = Image.new('RGBA', canvas.size, (0,0,0,0))
        s_draw = ImageDraw.Draw(shadow)
        s_draw.rectangle([x-5, y-5, x+w+5, y+h+5], fill=(0,0,0,80))
        shadow = shadow.filter(ImageFilter.GaussianBlur(10))
        canvas.paste(shadow, (0,0), shadow)

    draw_shadow(canvas, start_x, y_pos, img1_resized.width, 400)
    draw_shadow(canvas, start_x + img1_resized.width + 40, y_pos, img2_resized.width, 400)

    canvas.paste(img1_resized, (start_x, y_pos), img1_resized)
    canvas.paste(img2_resized, (start_x + img1_resized.width + 40, y_pos), img2_resized)

    # If the main icon is there, let's add it somewhere subtle
    icon = Image.open('play_store_icon_512.png').convert("RGBA")
    icon = icon.resize((150, 150), Image.Resampling.LANCZOS)
    canvas.paste(icon, (50, 175), icon) # Put on the left side

except Exception as e:
    print(f"Error processing images: {e}")

canvas.save('play_store_feature_graphic_1024x500.png')
print("Successfully created play_store_feature_graphic_1024x500.png")
