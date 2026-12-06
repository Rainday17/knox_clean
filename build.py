# 把模块文件打成一个 KernelSU 可安装的 zip。
#
# 文本文件一律转成 LF 再入包。Windows 上的编辑器默认出 CRLF，
# 带 \r 的 shell 脚本在安卓上会直接报语法错。
#
# 用法：python build.py
# 产物：out/knox_clean_<version>.zip，文件名里的版本号取自 module.prop
import hashlib
import sys
import zipfile
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")

root = Path(__file__).resolve().parent
# 入包顺序固定，时间戳固定，这样同样的源文件打出来的 zip 内容相同
FILES = ["module.prop", "customize.sh", "apply.sh", "action.sh"]
FIXED_TIME = (2026, 12, 6, 21, 0, 0)

contents = {}
for name in FILES:
    # 只在入包时规范化行尾，不改源文件
    text = (root / name).read_bytes().decode("utf-8").replace("\r\n", "\n")
    contents[name] = text.encode("utf-8")

version = next(
    line.split("=", 1)[1].strip()
    for line in contents["module.prop"].decode("utf-8").splitlines()
    if line.startswith("version=")
)
out_dir = root / "out"
out_dir.mkdir(exist_ok=True)
out = out_dir / f"knox_clean_{version}.zip"

with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for name in FILES:
        info = zipfile.ZipInfo(name, date_time=FIXED_TIME)
        info.external_attr = 0o100644 << 16  # 普通文件 0644
        info.compress_type = zipfile.ZIP_DEFLATED
        z.writestr(info, contents[name])

data = out.read_bytes()
print(f"{out.name}  {len(data)} bytes  sha256={hashlib.sha256(data).hexdigest()}")
with zipfile.ZipFile(out) as z:
    for info in z.infolist():
        body = z.read(info)
        assert b"\r" not in body, f"{info.filename} 里有 CR"
        print(f"  {info.file_size:>5}  {info.filename}")
