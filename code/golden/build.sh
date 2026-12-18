#!/bin/sh
# Renders cowork.html (a mock Claude Cowork session) and pastes it onto the
# screens of the two cuddling images. Output: ../../img/golden/cuddling_cowork_{1,2}.png
set -e
cd "$(dirname "$0")"
out=../../img/golden
prof=$(mktemp -d)
shot()	# class width height file
{
	sed "s|<body>|<body class=\"$1\">|" cowork.html >"$prof/$1.html"
	firefox --headless --no-remote --profile "$prof" --screenshot "$PWD/$4" --window-size="$2,$3" "file://$prof/$1.html" >/dev/null 2>&1
}
shot tv 1000 640 screen_tv.png
shot narrow 790 640 screen_box.png
rm -rf "$prof"

# 1: TV in the bedroom, pink glow; warp onto the screen quad, tint pink
magick screen_tv.png -resize 230x \( +clone -fill '#ff9fd8' -colorize 100 \) -compose multiply -composite -modulate 105 screen_tv_tint.png
w=$(magick identify -format %w screen_tv_tint.png); h=$(magick identify -format %h screen_tv_tint.png)
magick ~/down/cuddling.jpg \( screen_tv_tint.png -alpha set -virtual-pixel transparent \
	+distort Perspective "0,0 41,58  $w,0 256,53  $w,$h 259,190  0,$h 43,197" \) \
	-background none -layers flatten $out/cuddling_cowork_1.png

# 2: meme text box on the wall
magick ~/down/cuddling_2.webp \( screen_box.png -resize 315x255! \) -geometry +248+97 -compose over -composite $out/cuddling_cowork_2.png
rm -f screen_tv_tint.png
rm -f screen_tv.png screen_box.png
