#!/bin/sh
# Runvanta Linux VPS installer. Interactive enrollment uses /dev/tty.
rv_install() (
    set -eu
    umask 077
    PATH=/usr/sbin:/usr/bin:/sbin:/bin
    started=$(date +%s%3N)
    LC_ALL=C
    export PATH LC_ALL
    unset CDPATH PYTHONPATH PYTHONHOME OPENSSL_CONF OPENSSL_MODULES
    fail() { printf '%s\n' "Runvanta: $1" >&2; exit 1; }
    version='v1.1.7'
    repo="https://github.com/servercat/runvanta-install/releases/download/$version"
    zip=runvanta-linux-x64.zip
    [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] || fail 'Linux x86_64 required'
    [ "$(id -u)" = 0 ] || fail 'Run as root, or pipe the installer to sudo sh.'
    [ -d /run/systemd/system ] && [ -f /etc/os-release ] || fail 'systemd required'
    os=$(sed -n 's/^ID=//p' /etc/os-release | tr -d '"')
    ver=$(sed -n 's/^VERSION_ID=//p' /etc/os-release | tr -d '"')
    ca=/etc/ssl/certs/ca-certificates.crt
    python_packages='python3 libpython3-stdlib'
    ip_package=iproute2
    case "$os:$ver" in
      debian:11|debian:12|debian:13|ubuntu:22.04|ubuntu:24.04) ;;
      centos:9)
        ca=/etc/pki/tls/certs/ca-bundle.crt
        python_packages='python3 python3-libs'
        ip_package=iproute ;;
      *) fail 'Supported: Debian 11-13, Ubuntu 22.04/24.04, CentOS Stream 9' ;;
    esac
    mode=migrate
    code=''
    if [ "${1:-}" = --inspect ]; then mode=inspect; shift; set -- --migrate "$@"; fi
    if [ "$#" = 5 ] && [ "$1" = --migrate ] && [ "$2" = --local ] && [ "$4" = --confirm-stale ]; then
        [ "$mode" = migrate ] || fail 'Read-only inspection'
        code=$5
        case "$code" in ''|*[!a-f0-9]*) fail 'Invalid confirmation';; esac
        [ "${#code}" = 24 ] || fail 'Invalid confirmation'
        set -- --migrate --local "$3"
    fi
    for p in /opt/rv-* /etc/rv-* /var/lib/rv-* /var/lib/private/rv-* /etc/systemd/system/rv-*; do
        [ "${1:-}" != --migrate ] || break
        if [ -e "$p" ] || [ -L "$p" ]; then fail 'Existing Runvanta files detected. Nothing replaced.'; fi
    done
    action=install
    if [ "$#" -ge 1 ] && [ "$1" = --migrate ]; then action=migrate;shift; fi
    if [ "$action" = install ] && { [ -e /opt/runvanta ] || [ -L /opt/runvanta ] || [ -e /usr/local/bin/runvanta ] || [ -L /usr/local/bin/runvanta ] || [ -d /opt/rv-ota ]; }; then
        echo 'Existing installation. To migrate, use sudo sh -s -- --migrate. Nothing changed.' >&2
        exit 2
    fi
    [ "$#" = 0 ] || { [ "$#" = 2 ] && [ "$1" = --local ] && [ -d "$2" ]; } || fail 'Unexpected arguments'
    setdir=''
    if [ "$#" = 2 ]; then setdir=$(realpath -- "$2"); fi
    ram=$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
    [ "${ram:-0}" -ge 128 ] || fail '文件安装至少需要 128 MiB 可用内存 / Low RAM'
    missing=''
    if ! /usr/bin/python3 -IBS -c 'import ssl,sqlite3,zlib,sys;sys.exit(sys.version_info<(3,9))' >/dev/null 2>&1; then
        missing=$python_packages
    fi
    command -v openssl >/dev/null 2>&1 || missing="$missing openssl"
    command -v curl >/dev/null 2>&1 || missing="$missing curl"
    if ! command -v useradd >/dev/null 2>&1; then
        if [ "$os" = centos ]; then missing="$missing shadow-utils"; else missing="$missing passwd"; fi
    fi
    command -v ip >/dev/null 2>&1 || missing="$missing $ip_package"
    [ -s "$ca" ] || missing="$missing ca-certificates"
    if [ -n "$missing" ]; then
        [ "$ram" -ge 512 ] || fail "可用内存不足以自动安装依赖 / Need 512 MiB for dependencies:$missing"
        if [ "$os" = centos ]; then
            dnf -y --setopt=install_weak_deps=False --setopt=retries=2 install $missing </dev/null
        else
            export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l
            apt-get -o Acquire::Retries=2 -o DPkg::Lock::Timeout=60 update </dev/null
            apt-get -o DPkg::Lock::Timeout=60 -y --no-install-recommends --no-remove install $missing </dev/null
        fi
        /usr/bin/python3 -IBS -c 'import ssl,sqlite3,zlib,sys;sys.exit(sys.version_info<(3,9))' || fail 'Python 3.9+ with SSL, SQLite and zlib required'
    fi
    tmp=$(mktemp -d /tmp/runvanta.XXXXXXXXXX)
    cleanup() {
        rm -f -- "$tmp/public.pem" "$tmp/linux.json" "$tmp/linux.sig" "$tmp/$zip"
        rmdir -- "$tmp"
    }
    trap cleanup EXIT
    trap 'exit 1' INT TERM HUP
    cd "$tmp"
    printf '%s' '-----BEGIN PUBLIC KEY-----
MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEA2UEZaczKCp5TCDr5Kzd2
hsOrWhgFesnasgsCbcoLOYvOLTuGTGOCn9jtu2W06yRfNHauhPD90kYE2aOsm3Di
Fo0+whSgYGlvSnCDd9gMl6wbDsAP38kVg6WsNv7AiO4c30f4TEEcQc2/4JZdMTNl
83RvY8gBrvjv8sLkbdaipcYoaAQZIZu1hiXec1WskViNN3xrQxfkUHo1erg9Lu+C
myTUunPNrLkICaWEsXk9sP7AKXcywPUUaniq77+F5/hlUI3f4J5RG1Mks7IlENyq
vql/gMfBAmYx1cmDij71pl3oxbvQY5gzc3jD/mo8VMwHSJ1e974P7+zte/7G1njl
dg6i9efgpsod/gB89krhAb3VDA64qhjTXYYbc0S3FNXMzQhnCW8bR7xnrBNK2umS
3OITfRve8TsUjT3K5w+ony6uO1ywtP0+sJrro5r+CHPB9IkKoQGwDCAhlH5MChLB
yVW1smlR7g+0MnAIj9dQEbGgX+1R/VQ3Qyx0wg+AvGYBAgMBAAE=
-----END PUBLIC KEY-----' > public.pem
    fetch() {
        if [ -n "$setdir" ]; then
            cp -- "$setdir/$1" "$1"
        else
            curl -q --proto '=https' --proto-redir '=https' -fLsS --retry 2 --connect-timeout 12 --max-time 300 --max-redirs 5 --max-filesize "$2" "$repo/$1" -o "$1"
        fi
    }
    echo "Runvanta $version | 1/3 核验安装清单 / Checking signed manifest"
    fetch linux.json 131072
    fetch linux.sig 1024
    printf '%s  linux.json\n' '8f90c0e2648b8ff6937097efdf50bf7e5e615f19414d3699f5d2361b0fea90ca' | sha256sum -c - >/dev/null || fail 'Wrong manifest'
    openssl dgst -sha256 -verify public.pem -signature linux.sig linux.json >/dev/null || fail 'Invalid signature'
    sha=$(/usr/bin/python3 -IBS -c '
"""V2 authorizations. The offline root alone can change the approved bytes."""
import subprocess as _sp,hashlib as _hash,json as _json,base64 as _b64, tempfile as _tmp,time as _time, http.client as _http
from pathlib import Path as _Path
def rv_check(ok):
    if not ok: raise ValueError("invalid renewal authority")
def rv_sha(b):
    return _hash.sha256(b).hexdigest()
def rv_dec(s):
    return _b64.b64decode(s,validate=True)
def rv_open(e,k,der=True):
    rv_check(set(e)=={"payload","signature"})
    b=rv_dec(e["payload"])
    with _tmp.TemporaryDirectory() as td:
        base=_Path(td)
        (base/"k").write_bytes(k)
        (base/"s").write_bytes(rv_dec(e["signature"]))
        r=_sp.run(["/usr/bin/openssl","dgst","-sha256","-keyform","DER" if der else "PEM","-verify",str(base/"k"),"-signature",str(base/"s")],input=b,capture_output=True,timeout=8)
        rv_check(r.returncode==0)
    return _json.loads(b),rv_sha(b)
def rv_validate(data,key,at,floor=1,historical=False):
    rv_check(0<len(data)<=65536)
    doc=_json.loads(data)
    rv_check(set(doc)=={"approval","rotation","catalog"})
    g,anchor=rv_open(doc["approval"],key,False)
    rv_check(g["format"]=="runvanta-approval-2" and g["epoch"]>=floor and g["issued"]<=at+600 and g["origin"]=="runvanta.ai")
    k,ref=rv_open(doc["rotation"],rv_dec(g["issuer"]))
    rv_check(k["format"]=="runvanta-rotation-2" and k["approval"]==anchor)
    m,_=rv_open(doc["catalog"],rv_dec(k["public"]))
    rv_check(m["format"]=="runvanta-renewal-2" and m["approval"]==anchor and m["rotation"]==ref)
    rv_check(m["sequence"]==k["sequence"] and m["sequence"]>0 and g["build"]==m["build"] and g["objects"]==m["objects"])
    rv_check(g["issued"]<=k["issued"]==m["issued"]<=at+600 and m["issued"]<m["expires"]==k["expires"]<=m["issued"]+7776000)
    rv_check(historical or at<m["expires"])
    m["epoch"]=g["epoch"]
    return m
def rv_fetch():
    with __import__("contextlib").closing(_http.HTTPSConnection("runvanta.ai",timeout=18)) as conn:
        conn.request("GET","/downloads/ota/v2/catalog.json",headers={"Cache-Control":"no-cache"})
        res=conn.getresponse()
        rv_check(res.status==200)
        return res.read(65537)
def rv_valid(raw,key,role=None):
    m=rv_validate(rv_fetch(),key,int(_time.time()))
    rv_check(rv_sha(raw) in m["objects"].values() if role is None else rv_sha(raw)==m["objects"].get(role))
    return m

import json,sys,time,re
rv_valid(_Path("linux.json").read_bytes(),_Path("public.pem").read_bytes(),"installer")
m=json.load(open("linux.json"))
if not (m["format"]=="runvanta-linux-install-1" and m["version"]==sys.argv[1] and m["arch"]=="x86_64" and m["archive"]==sys.argv[2] and
        m["issued"]-600<=time.time() and m["issued"]<m["expires"]<=m["issued"]+90*86400 and re.fullmatch("[0-9a-f]{64}",m["sha256"])):
    sys.exit("Wrong version, expired release or incorrect system clock")
print(m["sha256"])' "$version" "$zip")
    fetched=$(date +%s%3N)
    echo '2/3 获取 Linux 服务包 / Getting server package'
    fetch "$zip" 100663296
    printf '%s  %s\n' "$sha" "$zip" | sha256sum -c - || fail 'Invalid package'
    checked=$(date +%s%3N)
    echo '3/3 检查环境并安装 / Checking host and installing'
    if [ "$action" = migrate ]; then
        set -- "$mode"
        if [ -n "$code" ]; then set -- "$mode" --confirm-stale "$code"; fi
    else set -- install; fi
    /usr/bin/python3 -IBS -X utf8 "$tmp/$zip" "$@" </dev/null
    if [ "$action" = migrate ]; then exit 0; fi
    ended=$(date +%s%3N)
    printf '清单与环境 %s ms · 下载和校验 %s ms · 安装与自检 %s ms · 脚本合计 %s ms\n' "$((fetched-started))" "$((checked-fetched))" "$((ended-checked))" "$((ended-started))"
    if ( : </dev/tty ) 2>/dev/null; then
        if ! /usr/local/bin/runvanta login; then
            echo '安装文件已保留。请检查上方提示，然后运行 sudo /usr/local/bin/runvanta login。' >&2
            exit 3
        fi
    else
        echo 'No interactive terminal. Continue with sudo /usr/local/bin/runvanta login.'
    fi
)
rv_install "$@"
