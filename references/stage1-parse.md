# 阶段 1 · 剧本解析标准化

## 做什么

把输入剧本转成结构化场景 JSON，后续所有阶段只读这份 JSON，不再回头碰原文。
支持三种输入，按可解析性排序：

1. `.fountain`（首选，纯文本，Fountain 规范原文定义的语法）
2. `.fdx`（Final Draft XML，经 screenplay-js 转换）
3. PDF（经 featherweight 转 .fountain）
   （.docx 输入无实查转换工具，遇 Word 稿先请用户导出 PDF 或 Fountain，此缺口已记录）

## 产物契约　策略：声明式（从 Fountain 语法规范抽取）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| scenes.json | JSON 数组（顶层 `[{...}, ...]`） | scene_id（原文场号）、int_ext、location、day_night、characters[]、action、dialogue[] | 解析器 |

## 工具（实查于 npm，本机未实跑——见缺口）

```bash
npm install fountain-js          # Fountain → AST（npm 命中，文档级确认）
npm install @bantam-hq/featherweight  # PDF → Fountain/FDX/JSON（npm 命中，描述原文即 PDF）
# screenplay-js：Fountain 解析 + FDX → Fountain 转换（npm 命中，文档级确认）
```

## 验收

- 层级　Structural
- 判据　scenes.json 为非空数组且含全部必填字段；场次数 == 原文场次数；每场 int_ext ∈ {INT, EXT, EST, INT./EXT, INT/EXT, I/E}（Fountain 规范列出的全部写法）
- 命令　`node -e "const s=require('./scenes.json'); if(!Array.isArray(s)||!s.length){console.error('FAIL: not a non-empty array');process.exit(1)} const miss=s.filter(x=>!(x.scene_id&&x.int_ext&&x.location)); if(miss.length){console.error('FAIL: missing fields in',miss.length,'scenes');process.exit(1)} const bad=s.filter(x=>!['INT','EXT','EST','INT./EXT','INT/EXT','I/E'].includes(x.int_ext)); if(bad.length){console.error('FAIL: bad int_ext',bad.map(x=>x.scene_id));process.exit(1)} console.log('PASS',s.length,'scenes')"` → 输出 `PASS <n> scenes` 且退出码 0（失败时退出码 1）
- 门禁　Advisory（Blocking 留给不可逆操作；本阶段可重跑）
- 证据　scenes.json + 场次数比对记录

## ⚠️ 与教程的差异

教程会说「在 Final Draft 里建剧本、用它的 scene locking」。开源链实际从 Fountain 起步，Final Draft 是转换目标而非起点；没有 fdx 时整条流水线照样跑。
差距怎么补：PDF 输入先过 featherweight 转 Fountain（该工具能力仅限 PDF，docx 见上方缺口注记），转换失败的残留记入缺口清单。

## ⚠️ 这步最容易卡

中文剧本的场号常写成「第一场」而非数字、且无 INT/EXT 英文标记——Fountain 规范默认识别 `INT./EXT.` 开头行，中文剧本全不命中，解析出 0 场。

## 卡住了怎么办

先跑 `node` 手写 3 行最小 Fountain 样例验证解析器本身；解析器正常而中文剧本不命中 → 写预处理正则把「场」标题行规范化为 `INT. 地点 - 时间`，转换依据记入产物元数据。
