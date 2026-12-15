#!/usr/bin/env bash
# Kiểm tra PR chỉ sửa file trong vùng của người làm (xem docs/OWNERSHIP.md).
# Claude và Codex cùng dùng một tài khoản GitHub, nên phân biệt theo tên nhánh:
#   codex/*  : chỉ được sửa vùng của Codex
#   claude/* : không được sửa vùng của Codex, trừ PR đổi hợp đồng (có sửa Contracts/Version.luau)
#   nhánh khác (của Tuán): chỉ cảnh báo
set -euo pipefail

BRANCH="${HEAD_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
BASE="${BASE_REF:-origin/main}"

CHANGED="$(git diff --name-only "$BASE"...HEAD)"
if [ -z "$CHANGED" ]; then
	echo "Không có file nào thay đổi."
	exit 0
fi

# Vùng của Codex
is_codex_zone() {
	case "$1" in
	assets/maps/*) return 1 ;;
	assets/* | src/Shared/Data/* | tools/* | docs/demos/X*) return 0 ;;
	*) return 1 ;;
	esac
}
# File cả hai bên được thêm dòng
is_shared_file() {
	case "$1" in
	docs/contract-requests.md | docs/DEVLOG.md) return 0 ;;
	*) return 1 ;;
	esac
}
# Chỉ Tuán sửa
is_tuan_zone() {
	case "$1" in
	assets/maps/*) return 0 ;;
	*) return 1 ;;
	esac
}

violations=()
contract_change=false
if echo "$CHANGED" | grep -qx "src/Shared/Contracts/Version.luau"; then
	contract_change=true
fi

while IFS= read -r file; do
	[ -z "$file" ] && continue
	# File giữ thư mục trống (.gitkeep, init.meta.json của Folder), ai thêm cũng được.
	case "$file" in */.gitkeep | */init.meta.json) continue ;; esac
	if is_shared_file "$file"; then
		continue
	fi
	case "$BRANCH" in
	codex/*)
		if ! is_codex_zone "$file"; then
			violations+=("$file (ngoài vùng Codex)")
		fi
		;;
	claude/*)
		if is_tuan_zone "$file"; then
			violations+=("$file (map chỉ Tuán sửa)")
		elif is_codex_zone "$file" && [ "$contract_change" != true ]; then
			violations+=("$file (vùng Codex; chỉ được sửa trong PR đổi hợp đồng)")
		fi
		;;
	*)
		echo "Nhánh $BRANCH không thuộc claude/ hay codex/: chỉ liệt kê, không chặn."
		echo "$CHANGED"
		exit 0
		;;
	esac
done <<<"$CHANGED"

if [ "${#violations[@]}" -gt 0 ]; then
	echo "::error::Nhánh $BRANCH sửa file ngoài vùng được phép (xem docs/OWNERSHIP.md):"
	printf '  - %s\n' "${violations[@]}"
	exit 1
fi

echo "Nhánh $BRANCH chỉ sửa file trong vùng được phép ($(echo "$CHANGED" | wc -l | tr -d ' ') file)."
