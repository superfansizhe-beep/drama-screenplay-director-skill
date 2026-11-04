# 阶段 6 · 排序调度

## 做什么

把阶段 5 输出的**故事序 shot list**，按**拍摄序**重排成日调度单：
1. 从 shotlist 出发，按场地/光线/档期把 setup 分组成**拍摄组**（group）：每组内按镜号顺序，组间按「场地 → 光线 → 演员档期」排
2. 每组汇总第 10 列 **预计时长**（装机+拍摄分钟）→ 组总时长
3. 输出 schedule：组清单（组名/场地/总时长/镜号清单）+ 全片拍摄序

## 产物契约　策略：声明式（来源：Storyflow 两序分工原文）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| shooting-order.csv | CSV，首行表头 `group,loc,total,shots`，按拍摄组输出 | 组名 · 场地 · 组总时长(分钟) · 镜号清单（`;` 分隔）· 组依据（场地/光线/档期） | 执行者按分组生成 + 导演确认 |

## 验收

- 层级　Structural（来源/重排本身可机器执行；组装排班属于组织性判断，属 Process/人工区，见下）
- 判据·命令覆盖（Structural）　① shooting-order 表（CSV，首行表头 `group,loc,total,shots`）非空 ② 所有 shotlist 镜号被恰好安排一次（无遗漏、无重复）③ 各组总时长 == 组内镜号对应的预计时长之和（汇总准确）④ 总时长 == shotlist 全表预计时长之和（全局汇总一致）
- 判据·人工确认（Process/语义边界）　⑤ 组边界依据（场地/光线/档期）的优先级判断——「按哪条光线/哪组演员先排」是导演决策，工具只做确定性检查
- 门禁　Advisory（排班冲突（时段重叠）属导演判断，不在此阶段判）
- 命令　`bash scripts/schedule-check.sh shotlist.csv shooting-order.csv`（仓库真实文件，文档内嵌全文同源，**五场景**实跑取证）→ 退出码 0/1
- 证据　shooting-order.csv + ⑤ 人工确认记录

## ⚠️ 与教程的差异

教程通常把「shot list」本身说成「拍摄顺序表」。源原文分工是：**写 shot list 用故事序（镜号仍故事序 12A/12B），排拍摄序是另一回事**；阶段 6 的职责就是把故事序清单翻译成拍摄序分组，而不是把 shot list 当最终文件。

## ⚠️ 这步最容易卡

组装判断（哪块拍摄组先排）的冲突检查——同一演员跨组、同场地光线冲突——无自动工具（源：StudioBinder「drag into order」「banner for company moves & meal breaks」是人做），人工拍板。

## 卡住了怎么办

冲突/档期冲突 → 保留当前分组，把冲突组标「待排定」+ 理由进备注，阶段 6 产物可带待定项（命令不判待定项）；总时长与汇总冲突 → FAIL，修正预计时长后重跑。

---

**脚本** `scripts/schedule-check.sh`（shotlist.csv + shooting-order.csv → check）：

```bash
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
```
