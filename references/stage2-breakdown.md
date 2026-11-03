# 阶段 2 · 场景拆解 breakdown

## 做什么

逐场过一遍 scenes.json，把每场里「需要有人去准备」的元素全部提出来打标（14 类）：
角色 CAST、群演 GROUP、服装 WARDROBE（按角色按场）、道具 PROP、布景陈设 SET、场地 LOCATION（INT/EXT + 日/夜）、声音提示 SOUND、特效 SFX、特殊设备 EQUIPMENT（dolly/drone/gimbal/jib）、车辆 VEHICLE、特技 STUNT、动物 ANIMAL、未成年人 MINOR、连续性物品 CONTINUITY。
拆解是整条流水线的枢纽：预算读它、排序读它、阶段 3 的场面调度也读它——剧本里存在但从没上表的元素，就是后期出事的元素。

## 工具（实查结论）

gh "screenplay breakdown schedule stripboard" 0 命中，npm/pypi 同词 0 相关命中——**无开源拆解工具**；能自动生成一版的 Filmustage / StudioBinder / Celtx 均为闭源 SaaS（源：Storyflow SOP 文档）。
本阶段执行方式 = 关键词表打标 + 逐场复核，见「卡住了怎么办」。

## 产物契约　策略：声明式（元素分类清单来自 pre-production SOP 多源交叉）

| 产物 | 格式 | 必填字段 | 生成者 |
|---|---|---|---|
| breakdown.csv | CSV，一行一元素 | scene_id、element_type（上方 14 类之一）、element_name、备注 | 关键词表打标 + 逐场复核 |

契约注记：**首行为表头**（判据按 `NR>1` 跳过首行，无表头行则首条数据被误跳过）；字段内容不含逗号（元素名含逗号时改用顿号），保证下方 `awk -F,` 判据成立。

## 验收

- 层级　Structural（原「拆解完整度」为 Semantic，降级转换：改为逐场 × 元素类型矩阵检查——转换依据：SOP 源一致要求「逐场逐类打勾，机器不跳场」，矩阵检查可替代人工通读）
- 判据·命令覆盖（Structural）　① 每场至少一行且必含 LOCATION 行（空镜场也成立）② element_type ⊆ 14 类枚举 ③ scene_id 非空、表非空
- 判据·人工确认（Semantic）　④ 非空镜场（stage1 characters[] 非空）须含 CAST 行，空镜豁免、豁免清单随证据提交 ⑤「脚本中出现的类型全部有记录」需对照 action 通读 ⑥ 同一 element_name 跨场次拆为多行（格式约定，抽查）
- 命令　`awk -F, 'BEGIN{n=split("CAST GROUP WARDROBE PROP SET LOCATION SOUND SFX EQUIPMENT VEHICLE STUNT ANIMAL MINOR CONTINUITY",a," "); for(i=1;i<=n;i++) ok[a[i]]=1} NR>1{ if($1==""){print "FAIL empty scene_id"; e=1} if(!($2 in ok)){print "FAIL bad type:",$2; e=1} c[$1]++; if($2=="LOCATION") loc[$1]=1; t[$2]=1 } END{ if(length(c)==0){print "FAIL empty table"; e=1} for(s in c) if(!loc[s]){print "FAIL no LOCATION in scene",s; e=1} print (e?"FAIL":"PASS"), length(c),"scenes,", length(t),"types"; exit e }' breakdown.csv` → `PASS <n> scenes, <n> types` 且退出码 0；任一检查命中则 `FAIL ...` 且退出码 1（`exit e` 生效，三场景已实跑取证）
- 门禁　Advisory（Blocking 只留给不可逆操作；本阶段可重跑）
- 证据　breakdown.csv + 每场元素计数 + 空镜豁免清单 + ④⑤⑥ 人工确认记录

## ⚠️ 与教程的差异

教程会说「用高亮软件在 PDF 上手划元素，人工保证不漏」（StudioBinder 官方教程即此说法）。工具链实际是关键词表自动打标 + 人只做校正——机器不会像凌晨一点的人那样漏掉第 14 场（Storyflow 原文），但机器也不懂「响的手机既是道具、又是声音提示、还是连续性物品」这种一物三类（同源原文），交叉类型要人复核一遍。
差距怎么补：自动打标跑完后，按「每场必含 LOCATION」的矩阵检查兜底，漏场即 FAIL；④⑤ 的语义部分保留人工确认。

## ⚠️ 这步最容易卡

中文剧本的道具/服装出现在动作行的口语描述里（「她攥着那张票」），无高亮标记——纯关键词表打标会漏掉隐性道具，需要把动作行先过一遍角色名与实体名词抽取。

## 卡住了怎么办

先用关键词表跑一版拿基线；隐性元素漏检 → 把每场 action 字段交给逐场人工/模型过一遍，补 PROP / WARDROBE / SOUND 三类的行（出现连续性风险的物品同时补 CONTINUITY），补录来源记入备注列。
