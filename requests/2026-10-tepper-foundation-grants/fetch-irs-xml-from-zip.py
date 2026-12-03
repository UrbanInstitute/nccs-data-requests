import sys, struct, zlib, urllib.request
url, target, out = sys.argv[1], sys.argv[2], sys.argv[3]
def rng(a, b):
    req = urllib.request.Request(url, headers={"Range": f"bytes={a}-{b}", "User-Agent": "curl/8"})
    return urllib.request.urlopen(req, timeout=120).read()
head = urllib.request.urlopen(urllib.request.Request(url, method="HEAD", headers={"User-Agent": "curl/8"}), timeout=120)
size = int(head.headers["Content-Length"]); print("zip size", size)
tail = rng(size - 65536, size - 1)
i = tail.rfind(b"PK\x05\x06")
cd_size, cd_off = struct.unpack("<II", tail[i+12:i+20])
if cd_off == 0xFFFFFFFF or cd_size == 0xFFFFFFFF:
    j = tail.rfind(b"PK\x06\x06"); cd_size, cd_off = struct.unpack("<QQ", tail[j+40:j+56])
print("central dir", cd_off, cd_size)
cd = rng(cd_off, cd_off + cd_size - 1)
p = 0; found = None; n = 0
while p < len(cd) and cd[p:p+4] == b"PK\x01\x02":
    n += 1
    method, = struct.unpack("<H", cd[p+10:p+12]); csz, usz = struct.unpack("<II", cd[p+20:p+28])
    fnl, exl, cml = struct.unpack("<HHH", cd[p+28:p+34]); lho, = struct.unpack("<I", cd[p+42:p+46])
    name = cd[p+46:p+46+fnl].decode()
    if lho == 0xFFFFFFFF:
        ex = cd[p+46+fnl:p+46+fnl+exl]; q = 0
        while q < len(ex):
            hid, hsz = struct.unpack("<HH", ex[q:q+4])
            if hid == 1:
                vals = struct.unpack("<" + "Q" * (hsz // 8), ex[q+4:q+4+hsz]); k = 0
                if usz == 0xFFFFFFFF: usz = vals[k]; k += 1
                if csz == 0xFFFFFFFF: csz = vals[k]; k += 1
                lho = vals[k]
            q += 4 + hsz
    if target in name: found = (name, method, csz, usz, lho); break
    p += 46 + fnl + exl + cml
print("entries scanned", n, "found", found)
name, method, csz, usz, lho = found
lh = rng(lho, lho + 29); fnl, exl = struct.unpack("<HH", lh[26:30])
start = lho + 30 + fnl + exl
raw = rng(start, start + csz - 1)
data = zlib.decompress(raw, -15) if method == 8 else raw
open(out, "wb").write(data); print("wrote", out, len(data), "bytes")
