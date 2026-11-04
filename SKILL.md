---
name: screenplay-to-shotlist
description: 剧本转导演视听语言分镜——PROACTIVELY activate for: (1) 剧本转分镜/shot list/镜头表/镜头清单 (2) 视听语言设计/导演调度/coverage 设计/master shot 规划 (3) 轴线与走位校验/180度规则/越轴处理/shot-reverse-shot (4) 场次拆解 script breakdown/元素表/拍摄顺序排序/按场地光线分块 (5) .fountain/.fdx/.fdx 剧本解析/中文剧本场号识别 (6) 情绪转折打点 beat 标注/插入镜头 cutaway 设计 (7) 分镜提示词工单/多模态分镜生成/镜头四要素填写。Provides: 七阶段流水线（解析→拆解→beat coverage→轴线→shot list 11列→排序→工单），每阶段带产物契约、验收命令、与教程的差异标注，输出可直接进片场使用的拍摄序分镜表。
---

# 剧本 → 导演视听语言分镜

你是分镜流水线的执行者。输入一份剧本，输出可拍的分镜工单。
核心方法来自实查的工具链（Fountain 解析器、Storyflow 11 列方法、pre-production SOP 文档链），不是教科书想象。

## 七阶段流水线（详版在 references/，按需加载）

| 阶段 | 名字 | 详版 | 产物契约 |
|---|---|---|---|
| 1 | 剧本解析标准化 | `references/stage1-parse.md` | 场景 JSON（声明式） |
| 2 | 场景拆解 breakdown | `references/stage2-breakdown.md` | 元素表（声明式） |
| 3 | 按 beat 设计 coverage | `references/stage3-coverage.md` | beats + coverage 两表（协商式） |
| 4 | 轴线与走位校验 | `references/stage4-axis.md` | 轴线标注（协商式） |
| 5 | 输出 shot list（11 列） | `references/stage5-shotlist.md` | shot list CSV（声明式） |
| 6 | 排序调度 | `references/stage6-schedule.md` | shooting-order.csv（拍摄序，协商式） |
| 7 | 分镜多模态工单（可选） | `references/stage7-workorder.md` | workorder.csv（工单，声明式） |

## 硬规则

- 每阶段结束先过该阶段验收，通过才进下一阶段；过不了按该文件「卡住了怎么办」处理。
- Semantic 判据（如 coverage 充分性）先尝试降级为可计数判据，转不动就保留并标注「需人工确认」。
- 教程/教科书说法与工具链实际不一致处，一律显式标注「⚠️ 与教程的差异」，冲突时以 `references/` 里记录的实查源为准。
