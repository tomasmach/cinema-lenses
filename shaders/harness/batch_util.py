import pathlib
from PIL import ImageDraw, ImageFont
R = pathlib.Path(__file__).parent.parent / "renders"
font = ImageFont.truetype("/usr/share/fonts/liberation/LiberationSans-Regular.ttf", 24)
def label(im, text):
    d = ImageDraw.Draw(im); d.rectangle([0, 0, 24 + d.textlength(text, font), 42], fill=(0, 0, 0)); d.text((12, 6), text, fill=(235, 235, 235), font=font); return im

