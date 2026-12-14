#!/usr/bin/env python3
"""让 Updater 的更新源地址可运行时覆盖。

原始代码（packages/apps/Updater/.../misc/Utils.java）：
    String serverUrl = context.getString(R.string.updater_server_url);

改为优先读 persist.infinity.ota.url，没有时回落到内置地址。
这样以后换 OTA 服务器不用重新编译，setprop 即可：

    setprop persist.infinity.ota.url "https://your.host/infinity17/{device}.json"
"""
import sys

path = sys.argv[1]
s = open(path).read()

old = """        String serverUrl = context.getString(R.string.updater_server_url);
"""
new = """        String serverUrl = SystemProperties.get("persist.infinity.ota.url",
                context.getString(R.string.updater_server_url));
"""

if new in s:
    print("already patched")
elif old in s:
    open(path, "w").write(s.replace(old, new, 1))
    print("patched")
else:
    print("pattern not found")
