# Delay 范式方法（草稿）

> 用途：集中书写"延迟范式（delayed task）"相关方法，先按 Fig. 1A(i) 写行为学部分，后续可继续追加延迟范式的成像/分析口径。
>
> 排版：仿 `英文论文/范文.pdf`（Cell Reports）的 STAR Methods —— **一个粗体小节标题 + 连续自然段**，段内不再用 `**Apparatus.**` 这类行内小标题。
>
> 核对状态：文中数值已于 2026-12-05 用延迟数据集实测核对（`TransferLearning.ALDelayed`、`L2A_L_0928`、`A2L_L_0928`、`A2L_A_0928`）。

---

## Behavioral tasks

Head-fixed mice licked a metal spout in response to an auditory or a visual cue. An Arduino Due controlled cue presentation and the water pump, and recorded contacts with the spout through a capacitive sensor. The auditory cue was a 1 s tone (3 kHz, 85 dB) and the visual cue a 1 s blue LED, the same stimuli as in the undelayed task. Each trial began with a randomly chosen 5–10 s waiting period during which the mouse had to withhold licking; a lick restarted this interval. The 1 s cue was then presented (Figure 1A(i)), followed by a 0.5 s delay and a 1 s response window. A trial with at least one lick inside the window was scored as a hit, and the pump delivered 3.6 μl of water at that first lick; trials without a lick in the window were scored as misses. A fixed 20 s inter-trial interval followed each trial.

One day before the first training session, mice received a pretraining session of 40 trials, 20 in which the cue was presented alone without water followed by 20 in which water was delivered without a cue. Training then proceeded in one session per day, each session comprising 100 trials; the first five trials of every session were reinforced irrespective of whether the mouse licked. Water restriction began 36 h before the first session, and mice were first familiarised with the spout and with water delivery. In the transfer cohort, mice were trained on the audio–water task in daily sessions until the hit rate reached a plateau or 100%, and began the light–water task on the next day; in the naive cohort, the light–water association was the first association the mice learned. Mice that did not acquire the association, and sessions that ended prematurely, were excluded from the analysis.

In the undelayed task the cue lasted 200 ms, the response window opened at cue onset and water became available 1 s after cue onset on both hit and miss trials, so that cue and water times were identical across outcomes. The delayed task separates cue offset from reward availability by a 0.5 s delay and makes reward contingent on a lick, and it was used for the behavioural timing comparison (Figures S1C and S1D). Imaging in the delayed cohort followed the same procedures as in the undelayed task; all calcium-imaging analyses reported here used the undelayed task.

---

## 数值核对（实测）

| 项目 | 实测值 | 来源 |
|---|---|---|
| 每会话试次 | 100（`ALDelayed` 全部 27 个光水块均为 100；纯行为队列 97–100，中位数 100） | ✅ |
| cue 时长 | 灯光 1.00 s、声音 1.00 s（`灯光灭`−`灯光亮` / `声音停`−`声音响`） | ✅ |
| 给水潜伏期 | cue→给水 中位数 1.65 s，IQR 1.63–2.51 s（= 窗口内首次舔） | ✅ |
| 给水体积 | 每次 **3.6 μl** | ✅ |
| 等待期 | 回合开始→cue 中位 7.7 s、最小 5.0 s；cue 距最后一个 cue 前舔 ≥ 4.85 s（中位 7.9 s） | ✅ |
| 试次间隔 | cue→下一 cue 中位 30.5 s；cue+2.5 s→下一 cue 中位 29.9 s、最小 25.0 s（⇒ 固定 20 s + 5–10 s 等待期） | ✅ |
| 暖场试次 | 前 **5** 个试次无条件给水（`LightLearnWaterAlways`，位置固定在第 1–5 试次；例：97 命中 + 3 错失 = 100 次给水） | ✅ |
| pre-train 会话 | 40 试次 = **20 纯 cue（无给水）+ 20 纯水（无 cue）**；两类试次零重叠，前 20 为 cue、后 20 为水（`AudioPreTrain`，4 只成像鼠均如此） | ✅ |
| Task A 时长与停止标准 | 达到平台期或 100% 即停（次日转光水）：3–5 个会话（中位 5）；末场 6 只 = 1.00，其余 0.72–0.99 已入平台；2 只未达 0.8（yqn2302 0.72、yqn2351 0.44）属未学会 | ✅ |
| Task A→B 间隔 | 中位 25.5 h（range 22.8–28.2 h）＝次日同一时段，而非 12 h | ✅ |
