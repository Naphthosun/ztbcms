#!/bin/sh
# 从仓库根目录执行 sh tp6/tests/makefile_test.sh，全程使用临时目录。
set -eu

root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$root/Makefile" "$work/"
cd "$work"

# 同名文件不应使 make 跳过命令。启动和删除安装目录只做预演。
touch main serve clean clean-install
make -n main | grep -q 'Hello ZTBCMS'
make -n serve | grep -Fq -- '-t ./tp6/public/ ./tp6/public/router.php'
make -n clean-install | grep -q 'tp6/app/install'

# 全新检出时 runtime 可能还不存在。
make clean
runtime=tp6/runtime
mkdir -p "$runtime"/cache/a/b/c/d "$runtime"/admin/temp "$runtime"/schema
mkdir -p "$runtime"/storage/cache "$runtime"/session "$runtime"/install "$runtime"/admin/log outside
touch "$runtime"/route.php "$runtime"/cache/a/b/c/d/deep.php
touch "$runtime"/cache/.gitignore "$runtime"/admin/temp/view.php "$runtime/schema/table data.bin"
touch "$runtime"/storage/cache/data.php "$runtime"/session/user.php "$runtime"/admin/log/debug.php "$runtime"/cron.lock
touch "$runtime"/install/install_state.json outside/keep.php
ln -s "$work/outside" "$runtime/cache/link"

make clean
for file in route.php cache/a/b/c/d/deep.php admin/temp/view.php "schema/table data.bin"; do
    [ ! -e "$runtime/$file" ] || { echo "未清理缓存 $file" >&2; exit 1; }
done
for file in cache/.gitignore storage/cache/data.php session/user.php admin/log/debug.php cron.lock install/install_state.json; do
    [ -f "$runtime/$file" ] || { echo "误删文件 $file" >&2; exit 1; }
done
test -f outside/keep.php
echo 'Makefile 测试通过'
