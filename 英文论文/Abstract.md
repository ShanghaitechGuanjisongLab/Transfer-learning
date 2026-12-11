**Temporal continuity of ensemble reuse gates the cross-modal transfer advantage**

# Abstract

Behaviour can carry over from one learned association to another even when the two use different sensory cues. It is debated what the first task leaves behind that the second can reuse, and how long that substrate remains available. Here we combined across-day two-photon calcium imaging of layers 2/3 and 5 in mouse primary motor cortex with chemogenetic inhibition of activity-tagged ensembles and of the posterior thalamus, in mice transferring from an auditory to a visual cue. Mice trained on an audio–water association acquired a light–water association much faster 12 h later than naive mice, and this advantage was largely attenuated after 7 d. The layer 2/3 ensemble that had encoded the first task was reactivated by the new cue after 12 h but not after 7 d, and inhibiting this tagged ensemble lowered both early performance and learning speed without preventing learning. Trial-to-trial divergence of the population response correlated negatively with early performance, and across-cell response heterogeneity correlated positively with how fast the transfer task was learned. Inhibiting the posterior thalamus left early performance unchanged but lowered this heterogeneity and slowed learning, an effect reproduced by a recurrent network simulation. Together, ensemble reuse gates the cross-modal transfer advantage through two dissociable population-level features: layer 2/3 divergence tracks early performance, and thalamus-regulated layer 5 heterogeneity reflects how fast the new association is acquired.

---

## 与 Chen et al., 2026 摘要的结构对照

| 句 | Chen et al., 2026（221 词 / 10 句） | 本文（8 句） |
|---|---|---|
| 1 | 技能执行时 L2/3 群体表达可重复时空模式 | 行为可跨不同感觉线索迁移 |
| 2 | **"It is debated whether… and whether…"** | **"It is debated what… and how long…"** |
| 3 | **"Here we combined in vivo two-photon calcium imaging and holographic optogenetic stimulation…"** | **"Here we combined across-day two-photon calcium imaging … with chemogenetic inhibition…"** |
| 4 | 刺激 ~20 个 early-onset 神经元诱发类习得动作 | 12 h 组显著快于 naive；7 d 优势大幅削弱 |
| 5 | 诱发活动变异 ↔ 动作变异 | L2/3 习得群体 12 h 被再激活、7 d 不再；抑制该群体 → **早期表现与学习速度同降**（学习仍能进行） |
| 6 | 变异由刺激前初始状态预测 | **divergence 越小 → 早期表现越好**（负相关） |
| 7 | 仅诱发活动不诱发动作 → 活动可内部产生 | across-cell RH 与迁移任务学习速度**正相关**；抑制 PO → **早期表现不变**、RH 下降、学习变慢；RNN 复现 |
| 8 | 脱离任务的鼠：无动作无活动 | **"Together, …"** 结论：两条可分离的**群体水平特征**——L2/3 散度关联早期表现，丘脑调节的 L5 异质性反映习得速度 |
| — | 刺激 late-onset 神经元无效 | （未写入）|
| — | **"Together, …"** 结论 | — |

## 字数

- 结构与 Chen et al., 2026 对齐（8 句）
- 句 6 的相关方向以结果为准：divergence **负相关**（`result.md` §3，ρ = −0.608, p = 2.48 × 10⁻⁵，41 个迁移 block / 11 只鼠）、RH **正相关**（§5，ρ = +0.81）
- 已按行文要求去掉："A second population statistic"（不交代第几个统计量）、"rather than across trials"（避免"而非"对比句）、"its per-mouse value"（不写逐鼠细节）
- ⚠ RNN 已在句 7 尾部保留一句 `an effect reproduced by a recurrent network simulation`；若仍需"网络不放入"，删掉该从句即可（−8 词）
