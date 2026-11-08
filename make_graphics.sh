#!/usr/bin/env bash

set -e

optBigWidth=2000
optSmallWidth=500
fontPath="PressStart2P.ttf"

# download the font if not present
if [[ ! -f "$fontPath" ]]
then
	curl --refer 'dafont.com' 'https://dl.dafont.com/dl/?f=press_start_2p' -o 'font.zip'
	7z e 'font.zip' "$fontPath"
	rm 'font.zip'
fi

# generate qr
qrencode --margin=1 --size=1 "https://openvoid.org" --output "$TEMP/ovqr.png"
magick "$TEMP/ovqr.png" -interpolate integer -filter point -resize "${optBigWidth}x${optBigWidth}" "qr_qr.png"

# middle chunk for landscape
magick "$TEMP/ovqr.png" -gravity north -chop x9 -gravity south -chop x9 "$TEMP/ovqr_chunk_tiny.png"
magick "$TEMP/ovqr_chunk_tiny.png" -interpolate integer -filter point -resize "${optBigWidth}x" "qr_chunk.png"

# determine border for the text as one "pixel" from the enlarged qr code
# since it has a natural one "pixel" white border
qrBaseWidth="$(identify -format '%w' "$TEMP/ovqr.png")"
borderWidth="$((optBigWidth / qrBaseWidth))"
textWidth="$((optBigWidth - borderWidth - borderWidth))"

# generate text
# start too big
# then trim and resize down
# then add border
# then trim border from the top side only
magick -background white -gravity center -font PressStart2P.ttf -fill black \
	-size "$((textWidth + 200))x$((optBigWidth + 200))" label:'OPENVOID.ORG' \
	-trim +repage \
	-resize "${textWidth}x${optBigWidth}" \
	-bordercolor white -border "$borderWidth" \
	"qr_text_no_trim.png"

# magick -background white -gravity center -font PressStart2P.ttf -fill black \
# 	-size "$((optBigWidth + 200))x" label:'join the movement' \
# 	-trim +repage \
# 	-resize "${optBigWidth}x" \
# 	-bordercolor white -border "$borderWidth" \
# 	"images/tagline_text.png"

magick qr_text_no_trim.png \
-define trim:edges=north -trim qr_text_bottom.png

magick qr_text_no_trim.png \
	-rotate 180 \
-define trim:edges=south -trim qr_text_top.png

# join bottom text
magick qr_qr.png qr_text_bottom.png -background white -gravity center -append images/qr_big.png

# create tiny version
magick images/qr_big.png -resize "${optSmallWidth}" images/qr.png

# # slap top text on the big qr
# magick qr_text_top.png images/qr_big.png -background white -gravity center -append images/qr_big.png


magick -background white -gravity center -font PressStart2P.ttf -fill black \
	-size "450x450" label:$'OPEN\nVOID\n.ORG' -trim \
	square_text.png

magick square_text.png -gravity center \
	-background white -extent '500x500' \
	images/open_void_social_card.png

magick square_text.png -gravity center \
	-background white -resize '400x400' +repage \
	-extent '640x480' \
	openvoid_intro_thumbnail.png

magick square_text.png -gravity center \
	-background white -resize '46x46' +repage \
	-extent '48x48' \
	favicon.png

magick -gravity center \
	\( qr_qr.png -trim -resize 'x120' \) \
	\( square_text.png -resize 'x120' \) \
	+smush 8 +repage \
	-resize '286x120^' -extent '296x128' \
	images/etag_296x128.png	

magick -gravity center \
	\( -size "${borderWidth}x${qrBaseWidth}" xc:white \) \
	\( qr_chunk.png -rotate -90 \) \
	\( qr_text_top.png -rotate -90 \) \
	qr_qr.png \
	\( qr_text_bottom.png -rotate -90 \) \
	\( qr_chunk.png -rotate -270 \) \
	\( -size "${borderWidth}x${qrBaseWidth}" xc:white \) \
	+append +repage \
	images/qr_landscape.png

magick -gravity center \
	\( qr_text_top.png -rotate -90 \) \
	qr_qr.png \
	\( qr_text_bottom.png -rotate -90 \) \
	+append +repage \
	images/qr_landscape_2.png

magick montage $(printf 'qr_qr.png%.0s ' {1..12}) -tile 3x4 -geometry +74+74 images/qr_page_print_no_label.png
magick montage $(printf 'images/qr_big.png%.0s ' {1..12}) -tile 3x4 -geometry +74+74 images/qr_page_print.png


# clean up
rm -f "qr_qr.png"
rm -f "qr_text_bottom.png"
rm -f "qr_text_top.png"
rm -f "$TEMP/ovqr.png"
rm -f "square_text.png"
rm -f "qr_chunk.png"
rm -f "qr_text_no_trim.png"
