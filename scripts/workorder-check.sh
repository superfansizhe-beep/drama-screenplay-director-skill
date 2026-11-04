#!/bin/bash
# workorder-check.sh — 阶段7 多模态工单校验（判据①-④）
# 用法: bash scripts/workorder-check.sh shotlist.csv workorder.csv
# 退出码 0=通过 1=任一检查失败
set -u
awk -F, '
FNR==NR{ if(FNR>1){ n++; sh[$1]=1 } next }
FNR==1{ if($0!="shot_id,frame_source,camera,movement,lens_mm,subject,prompt,model,cost_usd,status"){print "FAIL bad header"; e=1} next }
FNR>1{ m++
  if(NF!=10){print "FAIL row",FNR,"has",NF,"cols (need 10)"; e=1; next}
  if($1==""||$2==""||$7==""){print "FAIL empty required field row",FNR; e=1}
  if($1 in used){print "FAIL dup shot in workorder:",$1; e=1}
  used[$1]=1; wo[$1]=1
}
END{
  if(n==0){print "FAIL empty shotlist"; e=1}
  if(m==0){print "FAIL empty workorder"; e=1}
  if(m!=n){print "FAIL workorder shots",m,"vs shotlist shots",n; e=1}
  for(x in wo) if(!(x in sh)){print "FAIL workorder shot not in shotlist:",x; e=1}
  print (e?"FAIL":"PASS"), m, "workorders"
  exit e
}' "$1" "$2"
