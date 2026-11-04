#!/bin/bash
# schedule-check.sh — 阶段6 拍摄序校验（判据①-④）
# 用法: bash scripts/schedule-check.sh shotlist.csv shooting-order.csv
# 退出码 0=通过 1=任一检查失败
set -u
awk -F, '
FNR==NR{ if(FNR>1){ n++; tot+=$10; sh[$1]=$10; scn[$2]=1 } next }
FNR>1{ m++
  if($3<=0){print "FAIL bad group total:",$3; e=1}
  c=split($4,a,";");
  s=0; cnt=0
  for(i=1;i<=c;i++){ if(a[i]=="") continue; cnt++; if(!(a[i] in sh)){print "FAIL unknown shot:",a[i]; e=1} else s+=sh[a[i]] }
  if($3!=s){print "FAIL group sum:",$3,"vs shots",s; e=1}
  gtot+=$3
  for(i=1;i<=c;i++){ x=a[i]; if(x=="") continue; if(x in assigned){print "FAIL dup assigned:",x; e=1} assigned[x]=1; ac++ }
}
END{
  if(m==0){print "FAIL empty schedule"; e=1}
  if(ac!=n){print "FAIL assigned",ac,"vs shots",n; e=1}
  if(gtot!=tot){print "FAIL global total:",gtot,"vs",tot; e=1}
  print (e?"FAIL":"PASS"), m, "groups,", ac, "assigned of", n;
  exit e
}' "$1" "$2"
