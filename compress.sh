#!/bin/bash

echo "=== Kompres media Aurum Maison ==="
echo ""

SRC="assets-original"
OUT="assets-optimized"

mkdir -p "$OUT/atelier" "$OUT/event" "$OUT/bridal"

for folder in atelier event bridal; do
  echo "=========================================="
  echo "  Folder: $folder"
  echo "=========================================="

  [ ! -d "$SRC/$folder" ] && continue

  # ---------- VIDEO ----------
  echo ""
  echo "--- Video ---"
  # Pakai for loop, BUKAN while read
  for f in "$SRC/$folder"/*.mp4 "$SRC/$folder"/*.MP4 \
           "$SRC/$folder"/*.mov "$SRC/$folder"/*.MOV \
           "$SRC/$folder"/*.m4v "$SRC/$folder"/*.M4V; do

    [ -e "$f" ] || continue

    name="${f##*/}"
    name_no_ext="${name%.*}"

    # FIX: macOS pakai stat -f%z, bukan stat -c%s
    size=$(stat -f%z "$f" 2>/dev/null)
    size_mb=$((size / 1000000))

    echo "  → $name (${size_mb} MB)"

    # FIX: tambah -nostdin biar ffmpeg gak makan stdin
    ffmpeg -nostdin -y -i "$f" \
      -vcodec libx264 \
      -crf 28 \
      -preset fast \
      -vf "scale=720:-2" \
      -an \
      "$OUT/$folder/${name_no_ext}.mp4" 2>/dev/null

    if [ -f "$OUT/$folder/${name_no_ext}.mp4" ]; then
      out_size=$(stat -f%z "$OUT/$folder/${name_no_ext}.mp4" 2>/dev/null)
      out_mb=$((out_size / 1000000))
      echo "     ✓ ${size_mb} MB → ${out_mb} MB"
    else
      echo "     ❌ GAGAL convert"
      continue
    fi

    ffmpeg -nostdin -y -i "$f" \
      -ss 00:00:01 \
      -vframes 1 \
      -vf "scale=800:-2" \
      -q:v 3 \
      "$OUT/$folder/${name_no_ext}-thumb.jpg" 2>/dev/null

    if [ -f "$OUT/$folder/${name_no_ext}-thumb.jpg" ]; then
      echo "     ✓ Thumbnail OK"
    fi
  done

  # ---------- FOTO ----------
  echo ""
  echo "--- Foto ---"
  for f in "$SRC/$folder"/*.jpg "$SRC/$folder"/*.JPG \
           "$SRC/$folder"/*.jpeg "$SRC/$folder"/*.JPEG \
           "$SRC/$folder"/*.png "$SRC/$folder"/*.PNG \
           "$SRC/$folder"/*.heic "$SRC/$folder"/*.HEIC; do

    [ -e "$f" ] || continue

    name="${f##*/}"
    name_no_ext="${name%.*}"
    echo "  → $name"

    ffmpeg -nostdin -y -i "$f" \
      -vf "scale='min(1600,iw)':-2" \
      -q:v 3 \
      "$OUT/$folder/${name_no_ext}.jpg" 2>/dev/null

    if [ -f "$OUT/$folder/${name_no_ext}.jpg" ]; then
      echo "     ✓ OK"
    else
      echo "     ❌ GAGAL"
    fi
  done

  echo ""
done

echo "=========================================="
echo "  Selesai!"
echo "=========================================="
echo ""
echo "Ringkasan ukuran:"
echo "  Original:  $(du -sh $SRC 2>/dev/null | cut -f1)"
echo "  Optimized: $(du -sh $OUT 2>/dev/null | cut -f1)"