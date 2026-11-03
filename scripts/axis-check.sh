#!/bin/bash
# axis-check.sh — 阶段4 轴线结构检查（判据①②③）
# 用法: bash scripts/axis-check.sh breakdown.csv axis-notes.md
# 退出码 0=通过 1=任一检查失败
# 判据④(机位侧一致性)依赖 coverage.csv 第8列, 待步骤8联调实现
set -u
awk -F, '
NR==FNR{ if(FNR>1) cast[$1]+=(($2=="CAST"||$2=="GROUP")?1:0); next }
/^## /{ line=$0; sub(/^## /,"",line); sub(/[ \t].*$/,"",line); s=line
        if(s==""){print "FAIL empty heading"; e=1}
        if(s in have){print "FAIL dup section:",s; e=1}
        have[s]=1; cur=s; next }
/^- 轴线：/{ if(cur) ax[cur]=1; next }
/^- 机位侧：/{ if(cur) sd[cur]=1; next }
/^- 越轴登记：/{ if(cur){ wv[cur]=1
        if($0 !~ /：(无|同框双人|弧线过渡|缓冲镜头)([，。（( ]|$)/){print "FAIL bad waiver value in scene",cur; e=1} } next }
/^- 走位建议：/{ if(cur) wlk[cur]=1; next }
END{ for(s in cast) if(cast[s]>=2 && !(s in have)){print "FAIL no axis section for scene",s; e=1}
     for(s in have) if(!(ax[s]&&sd[s]&&wv[s]&&wlk[s])){print "FAIL missing field in scene",s; e=1}
     print (e?"FAIL":"PASS"); exit e }' "$1" "$2"
