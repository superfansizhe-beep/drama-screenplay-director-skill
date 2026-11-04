#!/bin/bash
# shotlist-check.sh — 阶段5 shot list 结构检查（判据①-⑧, ⑧为WARN不阻塞）
# 用法: bash scripts/shotlist-check.sh coverage.csv shotlist.csv
# 退出码 0=通过(可含WARN) 1=任一硬检查失败
# 判据⑨⑩(描述6am测试/取值合理性)为人工确认, 见 references/stage5-shotlist.md
set -u
awk -F, '
FNR==NR{ if(FNR>1) setups++; next }
FNR==1{ if($0!="镜号,场号,景别,角度,运动,镜头,主体,描述,器材,预计时长分钟,备注与状态"){print "FAIL bad header"; e=1} next }
{
  if(NF!=11){print "FAIL row",FNR,"has",NF,"cols (need 11)"; e=1; next}
  n++
  if($1==""){print "FAIL empty shot number row",FNR; e=1}
  if($1 in seen){print "FAIL dup shot number:",$1; e=1} seen[$1]=1
  if(index($1,$2)!=1 || substr($1,length($2)+1)!~/^[A-Z]+$/){print "FAIL shot number not scene-first:",$1; e=1}
  for(i=1;i<=7;i++) if($i==""){print "FAIL empty required col",i,"row",FNR; e=1}
  if($10==""){print "FAIL empty required col 10 row",FNR; e=1}
  if($3!~/^(EST|WS|MW|MS|MCU|CU|ECU)$/){print "FAIL bad size:",$3; e=1}
  if($4!~/^(平视|高|低|OTS|POV|Dutch)$/){print "FAIL bad angle:",$4; e=1}
  if($5!~/^(固定|推|拉|摇|俯仰|移|跟|手持|稳定器|摇臂|变焦)$/){print "FAIL bad movement:",$5; e=1}
  if($10!~/^[0-9]+([.][0-9]+)?$/ || $10+0<=0){print "FAIL bad est time:",$10; e=1}
  cnt[$2]++; key=$2 SUBSEP $3; usz[key]=1
}
END{
  if(n==0){print "FAIL empty shotlist"; e=1}
  if(n!=setups){print "FAIL row count:",n,"shots vs",setups,"coverage setups"; e=1}
  for(k in usz){ split(k,a,SUBSEP); d[a[1]]++ }
  for(s in cnt) if(cnt[s]>1 && d[s]<2) print "WARN flat coverage in scene",s
  print (e?"FAIL":"PASS"), n+0, "shots,", setups+0, "setups"
  exit e
}' "$1" "$2"
