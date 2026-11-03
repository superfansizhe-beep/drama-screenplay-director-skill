# 阶段 4 · 轴线与走位校验

## 做什么

为每个两人及以上的场次画出**轴线**（两人连线，想象的界线），检查 coverage.csv 的机位选择，并把走位约束写成给导演的机位建议：
1. 每场标轴线：谁和谁、线在哪（以场内固定物/家具为参照）
2. 检查 shot-reverse-shot（正反打）对：同侧机位、两人画面朝向一致
3. 标注合法越轴手段——**越轴是登记项，不是错误**：同框双人（两人同镜越轴无感）、弧线过渡镜头（摄影机弧线移动跨线）、插入定向缓冲镜头
4. 输出 axis-notes.md：每场轴线（文字）+ 机位侧 + 越轴登记 + 走位建议

**本阶段是全流水线最可能卡住的一步**（货单已声明）：轴线合法性是语义判断，实查无自动工具——gh "director blocking mise-en-scene" 0 命中；npm 三词（film blocking director / mise-en-scene / shot axis 180）实查最接近的命中是名为 mise-en-scene 的网页设计工作室工具（browser preview/export，与轴线校验无关），**0 相关命中**。⑤⑥⑦ 为人工/模型审。

## 产物契约　策略：协商式（轴线位置依赖场面语义与导演意图）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| axis-notes.md | Markdown，每场一节，标题格式 `## <scene_id>`（scene_id 为标题首 token，不含空格与英文逗号，可带后缀标题如 `## 1 教室`） | 每节 4 个字段行：`- 轴线：`、`- 机位侧：`（A/B）、`- 越轴登记：`（无/同框双人/弧线过渡/缓冲镜头）、`- 走位建议：` | 执行者按规则推演 + 导演确认 |

### 契约注记（coverage.csv 增列，两阶段接口）

阶段 3 的 coverage.csv 由本阶段回填第 8 列 `机位侧`（A/B；场级 `-` 行填 `-`）。回填后重跑阶段 3 命令确认不破坏 ①–⑦（其命令只取 $1–$7，第 8 列不影响）。

## 验收

- 层级　**Semantic 为主体**（轴线画得对不对、越轴动机成不成立，需读场面判断——本轮实查无工具可验，降级不成立：没有可数结构量能替代几何判断），Structural 命令仅覆盖结构壳
- 判据·命令覆盖（Structural，①–③）　① 据 breakdown.csv 计 CAST+GROUP 行，**合计 ≥2 人的场次**都 axis-notes 有对应节 ② 每节 4 字段行齐全、标题节不重复 ③ 越轴登记值 ⊆ {无, 同框双人, 弧线过渡, 缓冲镜头}
- 判据·命令覆盖（Structural，**④ 待实现**）　④ 同场正反打对机位侧一致——依赖 coverage.csv 第 8 列，该列在本阶段回填时才存在，脚本化排进步骤 8 联调（此处如实标注，现不声称已验）
- 判据·人工确认（Semantic，主体）　⑤ 轴线画得对（参与者、参照物选对没）⑥ 越轴动机成立（「同框双人可越轴」是否真满足条件）⑦ 走位建议不引入新的穿轴 ⑧ axis-notes 的 scene_id ⊆ scenes.json 场号（跨文件对齐，同阶段 3 判据 ⑨，抽查）——⑤⑥⑦⑧ 无可自动命令，是本阶段的真实验收，随证据标「需人工确认」
- 命令　`bash scripts/axis-check.sh breakdown.csv axis-notes.md`（脚本为仓库真实文件 `scripts/axis-check.sh`，全文亦见下，**七场景**实跑取证）→ 退出码 0/1；门禁 Advisory（轴线判断权在导演，工具只出结构检查）
- 证据　axis-notes.md + ⑤⑥⑦⑧ 人工确认记录 + 非「无」越轴登记的动机原文

### scripts/axis-check.sh（实现 ①②③，已实跑取证；下方为与仓库文件同源的全文）

```bash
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
```

（④ 机位侧一致性：待步骤 8 coverage.csv 回填第 8 列后实现，见上方判据标注。）

## ⚠️ 与教程的差异

教程会说「180 度法则是铁律，越轴就是穿帮」（大量入门教程如此表述）。Wikipedia 180-degree rule 条目与 r/cinematography 实战帖的原文实际是：**同框双人时越轴不被察觉**、可以弧线运动主动跨线、可以用缓冲镜头过渡——越轴走登记流程，动机齐全即为合法选择。
差距怎么补：把越轴做成 axis-notes 的显式登记字段（动机必填），门禁只查「登记了没、值合法没」——照铁律做「见越轴即 FAIL」的门禁，会把《闪灵》式的有意越轴判成错误。

## ⚠️ 这步最容易卡

三人间轴线不唯一：A-B 一条线、B-C 一条线，摄影机在三角站位里换主体就等于换轴——判据 ④ 的两人对检查覆盖不了三人场，三人场机位一致性**本阶段命令查不了**，只能整场交人工。

## 卡住了怎么办

两人场拿不准 → 按「先定谁在画面左谁在右、正反打保持一致」的最小规则回填机位侧，⑤⑦ 留人工；三人场 → axis-notes 每节把轴线拆成「本节拍的主体对」逐拍声明，人工确认时逐拍过；越轴动机说不清 → 登记值退回「无」，疑点追加写在该节 `- 走位建议：` 行末尾，交导演二审。
