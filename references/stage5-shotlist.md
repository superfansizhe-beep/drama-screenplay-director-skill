# 阶段 5 · 输出 shot list（11 列）

## 做什么

把 coverage.csv（含阶段 4 回填的机位侧）汇总成行业标准 11 列 shot list，**按故事序输出**（拍摄序是阶段 6 的事）：
1. 镜号 = 场号+字母（12A/12B/12C）——镜号是全片通行的名字（含剪辑），**永远故事序**，行序可重排而镜号不动
2. 逐 setup 一行（coverage 一行 ↔ shot list 一行，不多不少）
3. 回填 coverage 没有的列（角度/镜头/主体/器材/估时/备注），按下方映射表
4. 词表来源：Storyflow「What Goes On a Shot List: The Eleven Columns」原文（2026-10 抓取）

**11 列**（原文顺序）：镜号 · 场号 · 景别 · 角度 · 运动 · 镜头 · 主体 · 描述 · 器材 · 预计时长(分钟) · 备注与状态

### 列数据来源映射（跨阶段接口）

| 列 | 来源 | 说明 |
|---|---|---|
| 1 镜号 | 生成 | `<场号><大写字母>`，场内按 coverage 行序编 A/B/C |
| 2 场号 | coverage.scene_id | |
| 3 景别 | coverage.景别 | 七级词表 EST/WS/MW/MS/MCU/CU/ECU（原文：极全→特写；「扫一眼这列就知道 coverage 平不平」） |
| 4 角度 | **回填** | 词表 平视/高/低/OTS/POV/Dutch（原文第 4 列）；阶段 3 若把 OTS/POV 填进了景别列，迁移到此列 |
| 5 运动 | coverage.镜头运动 | 词表 固定/推/拉/摇/俯仰/移/跟/手持/稳定器/摇臂/变焦（阶段 3 六值 ∪ 原文九值） |
| 6 镜头 | **回填** | 焦段+定焦/变焦（影响租机与连续性，源原文） |
| 7 主体 | **回填** | 谁在画里——这列让清单可按演员档期排序（源原文，阶段 6 依赖） |
| 8 描述 | coverage.依据+beat 描述 | 一行；源标准：「不是改写剧本动作行，是 6am 能认出这个镜头」 |
| 9 器材 | **回填** | 基础套装之外（源：租赁时必填） |
| 10 预计时长(分钟) | **回填** | ⚠️ **装机+拍摄分钟，与 coverage.时长秒（银幕时长）量纲不同，不可换算**；阶段 6 按场地求和成日程（源原文） |
| 11 备注与状态 | **回填**（初值：待拍） | 阶段 4 的机位侧/越轴登记并入此列（11 列词表无轴线列，进备注） |

## 产物契约　策略：声明式（11 列 schema 从 Storyflow 类型定义/词表抽取；单元格值由映射 + 回填生成）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| shotlist.csv | CSV，首行为表头（列名与顺序固定，见下），一行一 setup，故事序 | 表头固定 11 列：`镜号,场号,景别,角度,运动,镜头,主体,描述,器材,预计时长分钟,备注与状态`；数据行必填 1–7、10 列（源口径：1–5 短片底线，+6/7/10 可排期——阶段 6 要排期故 6/7/10 必填）；8/9/11 可空（8 源文「helpful, not required」；9 租赁时填；11 拍摄前写连续性提醒、拍摄中记状态） | 执行者按映射生成 + 回填 + 导演确认 |

契约注记：**首行为表头**；字段内容不含逗号（同阶段 2/3 约定）。

## 验收

- 层级　Structural 为主；原文的「扫景别列看 coverage 平不平」做降级转换（见 ⑦）
- 判据·命令覆盖（Structural）　① 表头恰为固定 11 列名与顺序 ② 每行 NF=11 ③ 镜号唯一 ④ 镜号 = 场号+纯大写字母后缀（scene-first）⑤ 必填列 1–7、10 非空 ⑥ 景别 ∈ 七级词表、角度 ∈ 六值词表、运动 ∈ 十一值词表、时长为正数（分钟，可小数）⑦ **行数 == coverage.csv setup 行数**（两表逐行对应）⑧ 每场 setup>1 时景别去重 ≥2，否则输出 `WARN flat coverage`——**降级转换**：原判据是 Semantic「coverage 平不平」，转为计数 WARN 不阻塞；转换依据：源原文称该列可「instantly see whether the coverage is flat」，全同景别即 flat 的必要条件；转不动的部分（场景调度合理性）仍归 ⑨
- 判据·人工确认（Semantic）　⑨ 描述通过「6am 测试」（源标准原文）⑩ 第 6/9 列按需回填的取值合理（焦段/器材与场面匹配）——取值正确性无可自动命令
- 门禁　Advisory（WARN 不改退出码；Blocking 只留给不可逆操作）
- 命令　`bash scripts/shotlist-check.sh coverage.csv shotlist.csv`（仓库真实文件，文档内嵌全文同源，**十场景**实跑取证）→ `PASS <n> shots, <m> setups` 退出码 0
- 证据　shotlist.csv + ⑨⑩ 人工确认记录 + WARN 输出原文（如有）

### scripts/shotlist-check.sh（实现 ①–⑧，已实跑取证；下方为与仓库文件同源的全文）

```bash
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
```

## ⚠️ 与教程的差异

教程/常见模板会说「照自己的习惯设几列就行」「把镜头按拍摄顺序列出来」。源原文实际是：**所有 shot list 工具都是同一张 11 列底表的不同意见**，且两序分工明确——编号永远故事序，行序到阶段 6 才变拍摄序；「只存在故事序的清单，AD 得在早上 6 点脑内重排，shoot hours 就是这么消失的」。
差距怎么补：本阶段锁故事序 + 镜号不变，拍摄序交给阶段 6 重排行——两版并存，而不是一版到底。

## ⚠️ 这步最容易卡

第 10 列估时最没依据：新手按「感觉」填，阶段 6 求和后整个日程失真。源只说了「估时按场地求和=日程、跳过它当天必超时」，**没给估时方法**——这是工具链与教程共同的空白。

## 卡住了怎么办

估时拿不准 → 按装机复杂度分三档起估（固定机位小改 ~10min / 换机位换灯 ~25min / 大调度 ≥45min），**此档位表为本 skill 推断、非实查源**，首日实拍后用实际数据回填校准；主体/镜头回填拿不准 → 先按 breakdown 的 CAST 行填主体、镜头留「待定」并把该清单标「未可排期」，交导演/摄影确认后才进阶段 6。
