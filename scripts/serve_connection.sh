#!/usr/bin/env bash

# BashDrop — simple HTTP upload handler (learning/demo)
# - Serves `web/index.html` on GET
# - Accepts multipart/form-data POST to `/upload` and saves uploaded files to `runtime/uploads`
# - Ensures unique filenames by appending ` (n)` when needed to avoid collisions
# Note: Designed for demo/learning purposes; not production-ready.

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WEB_ROOT="$ROOT_DIR/web"
UPLOAD_DIR="$ROOT_DIR/runtime/uploads"
mkdir -p "$UPLOAD_DIR"

unique_filename() {
  local dir="$1"
  local name="$2"
  if [[ ! -e "$dir/$name" ]]; then
    echo "$name"; return
  fi
  base="${name%.*}"; ext="${name##*.}"
  [[ "$base" == "$ext" ]] && ext=""
  i=1
  while true; do
    if [[ -n "$ext" ]]; then new="$base ($i).$ext"; else new="$base ($i)"; fi
    [[ ! -e "$dir/$new" ]] && echo "$new" && return
    ((i++))
  done
}

# Read the request line
read request

filename="uploaded.file"  # default filename if none provided
content_length=0

# Read request headers and capture Content-Length; also detect inline filename (if present)
while IFS= read -r line; do
  [[ "$line" == $'\r' ]] && break
  if [[ "$line" =~ Content-Length:\ ([0-9]+) ]]; then
    content_length=${BASH_REMATCH[1]}
  fi
  if [[ "$line" =~ filename=\"([^\"]+)\" ]]; then
    filename="${BASH_REMATCH[1]}"
  fi
done

if [[ "$request" == POST*upload* ]] && [[ $content_length -gt 0 ]]; then
  tmpfile=$(mktemp)
  head -c "$content_length" > "$tmpfile"

  # Try to extract filename from multipart body (binary-safe)
  fn=$(grep -a -o 'filename="[^\"]*"' "$tmpfile" | head -n1 | sed -e 's/filename="//' -e 's/"$//')
  if [[ -n "$fn" ]]; then filename="$fn"; fi

  safe_name=$(unique_filename "$UPLOAD_DIR" "$filename")

  # Extract the file content between multipart headers and boundary in a binary-safe way
  perl -0777 -e 'my $out=shift; local $/; my $s=<>; if ($s=~/Content-Disposition:.*?filename="([^\"]+)".*?\r\n\r\n(.*?)(?:\r\n--|\z)/s){ open my $fh, ">:raw", $out or die $!; print $fh $2; close $fh; }' "$UPLOAD_DIR/$safe_name" "$tmpfile"
  >&2 echo "[INFO] Saved uploaded file: $safe_name"
  rm -f "$tmpfile"

  echo -e "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\n\r\nFile uploaded: $safe_name"
else
  echo -e "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\n\r\n"
  cat "$WEB_ROOT/index.html"
fi
