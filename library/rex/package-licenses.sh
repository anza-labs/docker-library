#!/bin/sh
# Inventory the final package set, including packages inherited from the base.
set -eu
out=/usr/share/doc/rex-workspace/os-packages.tsv
printf 'package\tversion\tlicense or packaged copyright file\tupstream or package record\n' > "$out"
if command -v dpkg-query >/dev/null; then
    dpkg-query -W -f='${db:Status-Abbrev}\t${Package}\t${Version}\t${source:Package}\t${source:Version}\n' > /tmp/rex-packages
    awk -F '\t' '$1 ~ /^ii/ {print $2 "\t" $3 "\tfile:///usr/share/doc/" $2 "/copyright\thttps://sources.debian.org/src/" $4 "/" $5 "/"}' /tmp/rex-packages >> "$out"
    rm /tmp/rex-packages
elif command -v rpm >/dev/null; then
    rpm -qa --qf '%{NAME}\t%{VERSION}-%{RELEASE}\t%{LICENSE}\t%{URL}\n' >> "$out"
else
    awk 'BEGIN {RS="";FS="\n"} {p=v=l=u=""; for(i=1;i<=NF;i++){k=substr($i,1,2); t=substr($i,3); if(k=="P:")p=t; if(k=="V:")v=t; if(k=="L:")l=t; if(k=="U:")u=t} if(p!="") print p "\t" v "\t" (l?l:"NOASSERTION") "\t" u}' /lib/apk/db/installed >> "$out"
fi
[ "$(wc -l < "$out")" -gt 1 ]
