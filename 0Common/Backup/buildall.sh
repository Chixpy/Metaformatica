#!/bin/bash

pushd "$(dirname "$0")" > /dev/null || exit 1

FALLOS=()

while read -r script_path; do
  echo ""
  echo ===================================
  echo Executing: $script_path
  echo ===================================

  script_dir=$(dirname "$script_path")

  pushd "$script_dir" > /dev/null
  bash "./$(basename "$script_path")"
  STATUS=$?
  popd > /dev/null

  if [ $STATUS -ne 0 ]; then
    FALLOS+=("$script_dir")
  fi
done < <(find . -type f -name "build.sh" | sort)

echo ""

if [ ${#FALLOS[@]} -eq 0 ]; then
  echo "[OK] ¡All compiled!"
else
  echo "[ERROR] ${#FALLOS[@]} programs with errors"
  echo ""
  printf ' - %s\n' "${FALLOS[@]}"
fi

popd > /dev/null

[ ${#FALLOS[@]} -eq 0 ]
