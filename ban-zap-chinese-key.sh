#!/usr/bin/env bash

ESC=$(printf '\033')
RED="${ESC}[31m"
NC="${ESC}[0m"
tmpfile=$(mktemp)

check_file() {
  file="$1"
  result=$(grep -nE 'zap\.[A-Za-z0-9_]+\("[一-龥][^"]*"' "$file")
  if [ -n "$result" ]; then
    echo "$result" | while IFS=: read -r line content; do
      match=$(echo "$content" | sed -n 's/.*\(zap\.[A-Za-z0-9_][^(]*([^)]*"[一-龥][^\"]*"[^)]*)\).*/\1/p')
      if [ -n "$match" ]; then
        if [[ "$match" =~ \"([一-龥][^\"]*)\" ]]; then
          highlight="${match/\"${BASH_REMATCH[1]}\"/\"${RED}${BASH_REMATCH[1]}${NC}\"}"
        else
          highlight="$match"
        fi
        printf "%s:%s\t%s\n" "$file" "$line" "$highlight" >> "$tmpfile"
      fi
    done
  fi
}

# 判断是否有传入文件参数
if [ $# -eq 0 ]; then
  # 没有参数时，查找所有目录下的 go 文件
  find . -type f -name '*.go' | while read -r file; do
    check_file "$file"
  done
else
  # 有参数时，只检查传入的文件
  for file in "$@"; do
    check_file "$file"
  done
fi

if [ -s "$tmpfile" ]; then
  cat "$tmpfile"
  rm "$tmpfile"
  exit 1
else
  rm "$tmpfile"
  exit 0
fi
