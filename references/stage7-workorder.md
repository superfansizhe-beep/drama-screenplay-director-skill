# 阶段 7 · 分镜多模态工单（可选）

## 做什么

把阶段 5 的 shot list 转成**多模态工单**（multimodal storyboard order）：每条 setup → 帧工单 = 镜头规格（镜头 / 角度 / 运动 / 焦段 / 主体）+ 可渲染 prompt + 帧来源（AI 生成 / 手绘 / 实拍原片）。源依据：ScreenWeaver MCP（「导演笔记 + shot list → 读场景生成分镜帧」）、Filmustage（AI 分镜帧带 camera+lens）、Boords（脚本→帧+shot list）。

## 产物契约　策略：声明式（工单型 CSV）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| workorder.csv | CSV，首行表头 `shot_id,frame_source,camera,movement,lens_mm,subject,prompt,model,cost_usd,status` | 镜号 / 帧来源 / prompt（必填） | 执行者按 mapping 生成 + AI 渲染/导演确认 |

## 验收

- 层级　Structural 为主；AI 帧质量判断属 Semantic（见下）
- 判据·命令覆盖（Structural）　① workorder 表头固定 10 列 ② 每行 NF=10 且必填（镜号 / 帧来源 / prompt）③ 镜号集合 == shotlist 镜号集合（无漏、无多余）④ workorder 表非空
- 判据·人工确认（Semantic）　⑤ AI 帧质量（6am 测试）：prompt 生成的帧是否真能表达导演意图——无可自动命令
- 门禁　Advisory（AI 成本超预算 → 降级 prompt-only，不在此判）
- 命令　`bash scripts/workorder-check.sh shotlist.csv workorder.csv`（仓库真实文件，文档内嵌全文同源，**五场景**实跑取证）→ 退出码 0/1
- 证据　workorder.csv + ⑤ 人工确认记录

```bash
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
```

## ⚠️ 与教程的差异

教程/传统工序无多模态工单物——源证据（ScreenWeaver/Filmustage/Boords）来自 AI 生态新增路径；「脚本→镜头→帧」这一步，传统导演工作里只有部分（分镜先行时）有。

## ⚠️ 这步最容易卡

AI 成本（每帧生成≈token/算力）与帧内角色一致性：AI 帧经常不保角色一致——这步的代价是把「导演意图」编码进 prompt，模型不保证美术一致。

## 卡住了怎么办

成本超预算/帧质量不行 → 降级为 **prompt-only 工单**（帧来源=手绘/实拍，仅交付 prompt+镜头）；不降级 → 交导演/AI 团队人工出帧。
