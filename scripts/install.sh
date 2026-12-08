#!/usr/bin/env sh
# keel 安装脚本（Linux / macOS）
#
# 公开仓库（一行）：
#   curl -fsSL https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.sh | sh
#
# 私有仓库（需要 token；脚本会自动尝试 gh auth token）：
#   T=$(gh auth token)
#   curl -fsSL -H "Authorization: Bearer $T" -H "Accept: application/vnd.github.raw" \
#     https://api.github.com/repos/Flow-Locus/keel/contents/scripts/install.sh | sh -s -- --token "$T"
#
# 环境变量：KEEL_VERSION / KEEL_REPO / KEEL_BIN_DIR / KEEL_BASE_URL / KEEL_TOKEN / GITHUB_TOKEN
# 参数：--token <t>  --version <v>  --repo <owner/name>  --bin-dir <dir>  --dry-run
set -eu

REPO="${KEEL_REPO:-Flow-Locus/keel}"
VERSION="${KEEL_VERSION:-latest}"
BIN_DIR="${KEEL_BIN_DIR:-$HOME/.local/bin}"
BASE_URL="${KEEL_BASE_URL:-}"
TOKEN="${KEEL_TOKEN:-${GITHUB_TOKEN:-}}"
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --token|--version|--repo|--bin-dir)
      opt="$1"; val="${2:-}"
      [ -n "$val" ] || { echo "$opt 需要参数" >&2; exit 2; }
      case "$opt" in
        --token) TOKEN="$val" ;;
        --version) VERSION="$val" ;;
        --repo) REPO="$val" ;;
        --bin-dir) BIN_DIR="$val" ;;
      esac
      shift 2
      ;;
    -h|--help)
      sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "未知参数：$1（支持 --dry-run/--token/--version/--repo/--bin-dir）" >&2; exit 2 ;;
  esac
done

# 没显式给 token 时，装了 gh 就借它的登录态（私有仓库必需）
if [ -z "$TOKEN" ] && command -v gh >/dev/null 2>&1; then
  TOKEN=$(gh auth token 2>/dev/null || true)
fi

if [ -n "${KEEL_TEST_TARGET:-}" ]; then
  # 仅用于脚本自测（非 Linux/macOS 上验证下载计划）
  target="$KEEL_TEST_TARGET"
fi

os=$(uname -s | tr '[:upper:]' '[:lower:]')
arch=$(uname -m)

if [ -z "${target:-}" ]; then
  case "$os" in
    linux) os_part="unknown-linux-gnu" ;;
    darwin) os_part="apple-darwin" ;;
    *) echo "不支持的系统：$os（目前支持 Linux / macOS；Windows 用 install.ps1）" >&2; exit 1 ;;
  esac

  case "$arch" in
    x86_64|amd64) arch_part="x86_64" ;;
    arm64|aarch64) arch_part="aarch64" ;;
    *) echo "不支持的架构：$arch" >&2; exit 1 ;;
  esac

  target="${arch_part}-${os_part}"
fi
asset="keel-cli-${target}.tar.xz"

# 从 release JSON 里取指定资产的 id 与 sha256 摘要（jq 优先，否则 awk）
# awk 分支同时容忍紧凑与缩进 JSON（curl 给紧凑，gh/api 镜像可能给缩进）
json_asset() { # $1=json $2=asset name → "id<TAB>digest"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$1" | jq -r --arg n "$2" '.assets[] | select(.name == $n) | "\(.id)\t\(.digest // "-")"'
    return 0
  fi
  printf '%s' "$1" | awk -v want="$2" '
    { buf = buf $0 "\n" }
    END {
      re = "\"name\"[ \t]*:[ \t]*\"" want "\""
      if (!match(buf, re)) exit 1
      name_pos = RSTART
      head = substr(buf, 1, name_pos - 1)
      id = "-"
      while (match(head, /"id"[ \t]*:[ \t]*[0-9]+/)) {
        seg = substr(head, RSTART, RLENGTH)
        sub(/.*:[ \t]*/, "", seg)
        id = seg
        head = substr(head, RSTART + RLENGTH)
      }
      # 注意：用 name_pos 而不是 RSTART——上面的循环已经把 RSTART 覆盖了
      tail = substr(buf, name_pos)
      dig = "-"
      if (match(tail, /"digest"[ \t]*:[ \t]*"sha256:[0-9a-f]+"/)) {
        seg = substr(tail, RSTART, RLENGTH)
        sub(/.*sha256:/, "", seg)
        sub(/"$/, "", seg)
        dig = "sha256:" seg
      }
      printf "%s\t%s\n", id, dig
    }'
}

if [ -n "$BASE_URL" ]; then
  base="${BASE_URL%/}"
  if [ "$VERSION" = "latest" ]; then
    url="${base}/${asset}"
  else
    url="${base}/${VERSION}/${asset}"
  fi
  sum_url="${url}.sha256"
  source_desc="镜像/本地：$base"

  echo "keel 安装计划"
  echo "  平台：$os/$arch → $target"
  echo "  版本：$VERSION"
  echo "  来源：$source_desc"
  echo "  产物：$url"
  echo "  目录：$BIN_DIR"
elif [ -n "$TOKEN" ]; then
  echo "keel 安装计划"
  echo "  平台：$os/$arch → $target"
  echo "  版本：$VERSION"
  echo "  来源：GitHub API（token）"
  echo "  仓库：$REPO"
  echo "  目录：$BIN_DIR"
else
  if [ "$VERSION" = "latest" ]; then
    rel="latest/download"
  else
    rel="download/${VERSION}"
  fi
  url="https://github.com/${REPO}/releases/${rel}/${asset}"
  sum_url="${url}.sha256"

  echo "keel 安装计划"
  echo "  平台：$os/$arch → $target"
  echo "  版本：$VERSION"
  echo "  来源：GitHub 公开下载"
  echo "  产物：$url"
  echo "  目录：$BIN_DIR"
fi

if [ "$DRY_RUN" -eq 1 ]; then
  echo "（--dry-run：未下载、未写盘）"
  exit 0
fi

command -v curl >/dev/null 2>&1 || { echo "需要 curl（未找到）" >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "需要 tar（未找到）" >&2; exit 1; }

tmp_dir=$(mktemp -d 2>/dev/null || mktemp -d -t keel)
trap 'rm -rf "$tmp_dir"' EXIT INT TERM

expected=""
if [ -n "$BASE_URL" ]; then
  echo "→ 下载 $asset"
  curl -fsSL "$url" -o "$tmp_dir/$asset" || {
    echo "下载失败：$url" >&2
    exit 1
  }
  if curl -fsSL "$sum_url" -o "$tmp_dir/$asset.sha256" 2>/dev/null; then
    expected=$(awk '{print $1}' "$tmp_dir/$asset.sha256" | head -n1)
  fi
elif [ -n "$TOKEN" ]; then
  api="https://api.github.com/repos/${REPO}/releases/latest"
  [ "$VERSION" = "latest" ] || api="https://api.github.com/repos/${REPO}/releases/tags/${VERSION}"
  rel_json=$(curl -fsSL \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    -H "User-Agent: keel-install" \
    "$api") || {
    echo "取发布信息失败：$api" >&2
    echo "确认仓库名/版本，以及 token 有该仓库的读权限（gh auth token）" >&2
    exit 1
  }
  meta=$(printf '%s' "$rel_json" | json_asset "$asset") || {
    echo "该版本里没有 $asset" >&2
    echo "可用资产：https://github.com/${REPO}/releases" >&2
    exit 1
  }
  asset_id=$(printf '%s' "$meta" | cut -f1)
  digest=$(printf '%s' "$meta" | cut -f2)
  case "$digest" in
    sha256:*) expected="${digest#sha256:}" ;;
  esac

  dl="https://api.github.com/repos/${REPO}/releases/assets/${asset_id}"
  echo "→ 下载 $asset"
  # 不直接 -L 带 Authorization 跟跳转：签名直链不接受第二个鉴权头，先取 Location 再裸下
  redirect=$(curl -sS -o /dev/null -w '%{redirect_url}' \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/octet-stream" \
    -H "User-Agent: keel-install" \
    "$dl" || true)
  if [ -n "$redirect" ]; then
    curl -fsSL "$redirect" -o "$tmp_dir/$asset" || {
      echo "下载失败（签名直链）：$asset_id" >&2
      exit 1
    }
  else
    curl -fsSL \
      -H "Authorization: Bearer $TOKEN" \
      -H "Accept: application/octet-stream" \
      -H "User-Agent: keel-install" \
      "$dl" -o "$tmp_dir/$asset" || {
      echo "下载失败：$dl" >&2
      exit 1
    }
  fi
else
  echo "→ 下载 $asset"
  curl -fsSL "$url" -o "$tmp_dir/$asset" || {
    echo "下载失败：$url" >&2
    echo "若仓库是私有的，请传 --token \"\$(gh auth token)\"（匿名请求会得到 404）" >&2
    exit 1
  }
  if curl -fsSL "$sum_url" -o "$tmp_dir/$asset.sha256" 2>/dev/null; then
    expected=$(awk '{print $1}' "$tmp_dir/$asset.sha256" | head -n1)
  fi
fi

if [ -n "$expected" ]; then
  if command -v sha256sum >/dev/null 2>&1; then
    actual=$(sha256sum "$tmp_dir/$asset" | awk '{print $1}')
  else
    actual=$(shasum -a 256 "$tmp_dir/$asset" | awk '{print $1}')
  fi
  # 个别环境（Git Bash 等）会给二进制模式的摘要加前导 \，比较前去掉
  actual=${actual#\\}
  expected=${expected#\\}
  [ "$expected" = "$actual" ] || { echo "校验和不匹配，已中止（期望 $expected，实际 $actual）" >&2; exit 1; }
  echo "→ 校验和 OK"
else
  echo "· 未取到校验和，跳过校验"
fi

tar -xJf "$tmp_dir/$asset" -C "$tmp_dir"
mkdir -p "$BIN_DIR"
# cargo-dist 产物根目录通常含 keel / keel-eval
found=""
for candidate in "$tmp_dir/keel" "$tmp_dir"/*/keel; do
  [ -f "$candidate" ] && found="$candidate" && break
done
[ -n "$found" ] || { echo "产物里没找到 keel 可执行文件" >&2; exit 1; }
install -m 0755 "$found" "$BIN_DIR/keel"
echo "✓ 已安装到 $BIN_DIR/keel"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "· 提示：把 $BIN_DIR 加入 PATH，例如在 ~/.bashrc 追加：export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

"$BIN_DIR/keel" --version
