# 阶段 3 · 按 beat 设计 master + coverage

## 做什么

先把每场的动作行按情绪/叙事转折切成 beat（一拍 = 一次意图变化），再为每个 beat 选镜头：
1. 每场先定 **master shot**（能覆盖全场的主镜头，后期剪辑的保底；场级，beat_id 记 `-`）
2. 每个 beat 补 **coverage**（该拍的分切：特写/中景/反打；挂 beat_id）
3. 最后补 **insert / cutaway**（插入与切出镜头，剪辑救场用；场级，beat_id 记 `-`）
输出顺序即依赖顺序：**beats → master → coverage → inserts**——coverage 按 beat 决定，不按场决定（Storyflow 方法论原文）。

## 产物契约　策略：协商式（beat 切分与镜头选择依赖剧本语义 + 导演意图，探测 + 映射）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| beats.csv | CSV，一行一拍，首行为表头 | scene_id、beat_id（全场唯一，如 1-1）、转折描述（谁的意图变了，非空） | 执行者按「意图变化」切分 + 导演二审歧义场 |
| coverage.csv | CSV，一行一 setup，首行为表头 | scene_id、beat_id（COVERAGE 必填对应 beat；MASTER/INSERT 为场级镜头，填 `-`）、shot_type（MASTER/COVERAGE/INSERT）、景别（七级词表 EST/WS/MW/MS/MCU/CU/ECU；OTS/POV 属「角度」，词表见阶段 5 第 4 列）、镜头运动（固定/推/拉/摇/移/跟）、时长秒（正数，**银幕时长**——与阶段 5 第 10 列装机分钟不同量纲，不可换算）、依据 | 执行者按规则生成 + 导演确认 |

契约注记：字段内容不含逗号（含则改用顿号），保证 `awk -F,` 判据成立；两文件首行均为表头（该约定同时规避 awk `NR==FNR` 在首文件为 0 字节时的读串文件陷阱——表头保证文件至少 1 行）。

## 验收

- 层级　Structural（原「coverage 充分性/好不好看」为 Semantic，降级转换为计数比对——转换依据：Storyflow 原文「coverage decisions are per beat rather than per scene」可操作化为「每 beat 至少一个 setup」；镜头**质量**转不动，见 ⑦）
- 判据·命令覆盖（Structural）　① beats.csv 非空且「转折描述」非空（切 beat 这步必须做了）② 每个 beat 至少关联 1 个 COVERAGE/非 `-` setup（差集方向 beats→coverage）③ 每场至少 1 行 MASTER ④ 两表全部必填字段非空（beats 3 字段 + coverage 7 字段）⑤ shot_type ⊆ {MASTER, COVERAGE, INSERT}、时长为正数（数字且 >0）⑥ beat_id 不重复、非 `-` 的 beat 引用必须存在于 beats.csv、coverage 行的 scene_id 与该 beat 归属场一致、`-` 只允许出现在 MASTER/INSERT 行 ⑦ coverage 表非空
- 判据·人工确认（Semantic）　⑧ 景别与镜头运动的选择匹配场面调度与情绪弧线（「三转折的场比页数暗示的要多」需导演判读，无可自动命令）⑨ coverage/beats 的 scene_id ⊆ scenes.json 场号（跨 JSON/CSV 对齐，可脚本化、暂列抽查）
- 命令　`awk -F, 'NR==FNR{ if(FNR>1){ if($1==""||$2==""||$3==""){print "FAIL empty field in beats.csv row",FNR; e=1} else { if($2 in beats){print "FAIL dup beat_id:",$2; e=1} beats[$2]=$1 } } next } FNR>1{ if($1==""||$2==""||$3==""||$4==""||$5==""||$6==""||$7==""){print "FAIL missing field row",FNR; e=1} if($3!="MASTER"&&$3!="COVERAGE"&&$3!="INSERT"){print "FAIL bad shot_type:",$3; e=1} if($6 !~ /^[0-9]+([.][0-9]+)?$/ || $6+0<=0){print "FAIL bad duration:",$6; e=1} if($2=="-" && $3=="COVERAGE"){print "FAIL dash beat_id only for MASTER/INSERT"; e=1} n[$1]++; if($3=="MASTER") m[$1]=1; if($2!="-") seen[$2]=1; if(($2 in beats) && beats[$2]!=$1){print "FAIL beat scene mismatch:",$2; e=1} } END{ if(length(n)==0){print "FAIL empty coverage"; e=1} if(length(beats)==0){print "FAIL no beats cut"; e=1} for(s in n) if(!m[s]){print "FAIL no MASTER in scene",s; e=1} miss=0; for(x in beats) if(!(x in seen)){miss++; print "FAIL beat without setup:",x} for(x in seen) if(!(x in beats)){print "FAIL setup refs unknown beat:",x; e=1} print (e||miss?"FAIL":"PASS"), length(n),"scenes,", length(beats),"beats,", miss,"missing"; exit (e||miss)?1:0 }' beats.csv coverage.csv` → `PASS <n> scenes, <n> beats, 0 missing` 且退出码 0；①–⑦ 任一命中 `FAIL ...` 且退出码 1（`exit (e||miss)?1:0` 在本机 awk 实测两端生效；十五场景取证见文末）
- 门禁　Advisory（coverage 决策权在导演，工具只出草稿）
- 证据　coverage.csv + beats.csv + ⑧⑨ 人工确认记录

## ⚠️ 与教程的差异

教程会说「每场配全景、中景、近景各来一条」（按景别套公式，Studiovity 的 AI 描述亦是 Wide/Medium/Close-up 序列）。Storyflow 实查方法实际是 per-beat：coverage 的决策单位是拍不是场，一场三个情绪转折需要的 setup 数比它页数暗示的多（原文「usually needs more setups than its page count suggests」）——按公式配镜的场，剪辑时会发现转折没镜头接。
差距怎么补：先切 beat 再数镜头，判据 ② 用「每 beat ≥1 setup」卡住公式化配镜。

## ⚠️ 这步最容易卡

中文剧本动作行一逗到底（「她摔门，他愣住，然后笑了」）——一句三个转折，beat 切分粒度没有客观标准，切粗了 coverage 不够、切细了 setup 爆炸。这步是全流水线主观性最高的环节。

## 卡住了怎么办

beat 切分拿不准 → 以「谁的意图变了」为唯一分拍标准先切一版，把一句内含多个意图变化、切法不止一种的场单独列出来交导演二审；镜头选择拿不准 → 按「先定 master 再补 coverage」的保守顺序生成草稿，⑧⑨ 留人工确认，不自行拍板。
