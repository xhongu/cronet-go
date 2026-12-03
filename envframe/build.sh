#!/usr/bin/env bash
# 编 env-frame（--net cronet）用的 libcronet.so，只编 Linux x64。在仓库根目录跑：envframe/build.sh
# 会套 envframe-cronet.patch（自定义根证书当用户安装的、固定代理（含账号密码）、没有 ICU 时的 Latin-1 转换、功能开关、Referer 位置、空值请求头），
# 产出 ./libcronet.so（不进版本控制）。16 核第一次约 5 分钟。
set -euo pipefail
cd "$(dirname "$0")/.."
git submodule update --init --depth 1
PATCH="$PWD/envframe/envframe-cronet.patch"
if git -C naiveproxy apply --check "$PATCH" 2>/dev/null; then
  git -C naiveproxy apply "$PATCH"
elif git -C naiveproxy apply --reverse --check "$PATCH" 2>/dev/null; then
  echo "envframe-cronet.patch 已经套过"
else
  echo "envframe-cronet.patch 套不上（版本不同？）" >&2
  exit 1
fi
# CI 也做这一步：重新生成 sysroot 的 keyring
rm -f ./naiveproxy/src/build/linux/sysroot_scripts/keyring.gpg
GPG_TTY=/dev/null ./naiveproxy/src/build/linux/sysroot_scripts/generate_keyring.sh
go run ./cmd/build-naive --target=linux/amd64 build
cp naiveproxy/src/out/cronet-linux-x64/libcronet.so ./libcronet.so
echo "完成：$PWD/libcronet.so"
