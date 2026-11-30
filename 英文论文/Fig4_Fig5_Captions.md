# Figure 4 | Layer-specific cortical heterogeneity and its relation to learning in the recurrent network model

**A**, Schematic of the cortical recording configuration and the layer distinction used in the analysis. MOp2/3 and MOp5 denote the superficial and deeper layers examined separately in the response analyses. This panel is schematic and does not report a statistical comparison.

**B**, Representative light-water responses illustrating response heterogeneity (RH). Sessions were selected from the transfer light-water blocks of AudioLightBaseline; pairs were restricted to adequate finite cell coverage and a larger behavioural improvement in the higher-RH pair. The selected representative session is displayed as a three-dimensional heat map of cell-by-time-by-trial activity together with the distribution of z-scored responses at cue +1 s. This panel is illustrative; no inferential statistic is computed for this display.

**C**, Per-mouse sigmoid learning slope versus RH in the transfer cohort, separately for MOp2/3 (left) and MOp5 (right). Slopes were obtained by maximum-likelihood fitting of individual-trial light-water outcomes, with lower asymptote fixed at 0 and upper asymptote at 1. RH was calculated across cells at cue +1 s using the selected pre-ceiling sessions. Points denote individual mice (n = 8 per layer); grey lines are linear fits. Two-sided Spearman correlations were used: MOp2/3, ρ = 0.643, p = 0.096; MOp5, ρ = 0.738, p = 0.0458.

**D**, RH by layer across naïve, 12 h, and 7 d cohorts. Each mouse contributes one value per layer; MOp2/3: n = 13, 8, 6; MOp5: n = 10, 8, 6, respectively. Bars show mean ± SEM. The upper tile compares naïve with 12 h and the lower tile compares 12 h with 7 d. The code uses BarScatterCompare with its default ANOVA/multiple-comparison workflow independently within each tile, with within-layer cohort comparisons and a 0.05 asterisk threshold. No naïve–7 d comparison is made. Colours denote cohort: naïve, pink; 12 h, peach; 7 d, teal.

**E**, Placeholder panel; no data or schematic content is displayed in the current composite figure.

**F**, Model L5 responses during the first formal cue B training unit, displayed for naïve cue A, naïve cue B, and transfer cue B. Heat maps show per-cell response over the first two decision iterations; cells are ordered by response magnitude within each display. These are simulated data, not experimental calcium recordings.

**G**, Model connection-weight variability and response heterogeneity before formal cue B training. Upper tile: SD of E→E, E→I, I→E, and I→I connection weights for naïve versus cue A-pretrained networks. Lower tile: response heterogeneity for MOp2/3 and MOp5 excitatory and inhibitory populations in naïve versus transfer networks. Bars show mean ± SEM over 50 simulated mice per condition. Statistical comparisons follow the shared plotting implementation of the recurrent-network model.

**H**, Model learning curves for cue B in naïve and transfer networks. Transfer networks inherited cue A training before learning cue B; naïve networks learned cue B from scratch. Points show block-wise mean hit rate ± SEM, with group-level sigmoid fits (n = 50 simulated mice per condition). The reported statistic is the group effect in a two-way ANOVA across blocks 1–7, with mouse included as a factor (p < 0.001). Slope comparison by permutation testing was also included in the analysis.

**I**, Schematic summary of the proposed relationship between layer-specific cortical responses, memory reuse, and transfer learning. The diagram is conceptual and does not introduce additional experimental measurements or statistical tests.

# Figure 5 | Inhibitory manipulation of cortical learning and its reproduction in the recurrent network model

**A**, Schematic of the proposed transfer-learning mechanism. A previously learned memory is reused in a new sensory context, supporting initial performance, while subsequent learning establishes a more differentiated network that supports continued improvement. The diagram is conceptual rather than a quantitative display.

**B**, Light-water learning curves for cFos-targeted inhibition versus Control, shown as mean hit rate ± SEM across blocks 1–7. Control mice are those without expression marking; the cFos group comprises marked MOp mice. The analysis includes Control n = 9 and cFos n = 3. The group effect across blocks 1–7 was tested by the implemented two-way ANOVA with session/block and group as fixed effects and mouse as a grouping factor. Points and lines are the observed mean responses, not fitted curves.

**C**, Blocks to 50% hit rate in cFos-targeted versus Control mice. Each mouse contributes one block value calculated from its session-wise light-water performance. Bars show mean ± SEM; the displayed P value is from a two-sided rank-sum test (Control n = 9, cFos n = 3).

**D**, Placeholder panel; no data or schematic content is displayed in the current composite figure.

**E**, Light-water learning curves for thalamus-inhibited (TH) versus Control mice over blocks 1–7. Control includes the full 12-h behavioural cohort; TH combines imaging and behaviour-only chemogenetic-inhibition mice. Points and connecting lines show block-wise mean hit rate ± SEM (Control n = 22, TH n = 12). Group effect was tested by two-way ANOVA with block and group as fixed effects and mouse as a grouping factor, restricted to blocks 1–7 (p = 0.00214).

**F**, Behavioural metrics in TH-inhibited versus Control mice. Upper tile, learning speed from per-trial penalized sigmoid fits with lower asymptote fixed at zero; lower tile, blocks to 50% hit rate from block-wise performance with linear interpolation. Bars show mean ± SEM over mice, without individual points. Two-sided rank-sum tests were used: learning speed, p = 0.00262; blocks to 50%, p = 0.0432 (Control n = 22, TH n = 12). First-block hit rate was calculated in the same script (p = 0.108) but is not displayed.

**G**, RH at cue +1 s by layer in TH-inhibited versus Control transfer light-water sessions. Per-cell median responses were averaged over the selected pre-ceiling sessions, restricted to moderate-response cells; RH is the across-cell SD per mouse per layer. Bars show mean ± SEM (Control n = 8, TH n = 5), with no individual points. Two-sided rank-sum tests were used separately for MOp2/3 and MOp5: MOp2/3, p = 0.622; MOp5, p = 0.0295.

**H**, Placeholder panel; no data or schematic content is displayed in the current composite figure.

**I**, Model cue B learning curves for normal transfer versus simulated thalamic inhibition. The TH-inhibited condition reduces the thalamic teaching-signal scale. Points and error bars show block-wise mean hit rate ± SEM, and curves are group-level sigmoid fits (n = 50 simulated mice per condition). The reported group effect was tested by two-way ANOVA over blocks 1–7, with mouse included as a factor (p < 0.001). The model sigmoid slopes were 2.029 for normal transfer and 0.432 for thalamic inhibition.

**J**, Model RH by layer and cell type in normal transfer versus thalamic-inhibited networks. Separate comparisons are shown for MOp2/3 and MOp5 excitatory (E) and inhibitory (I) populations. Bars show mean ± SEM across 50 simulated mice per condition. Two-sided rank-sum tests were used within each cell-type pair: MOp2/3 E, p = 0.617; MOp2/3 I, p = 0.139; MOp5 E, p < 0.001; MOp5 I, p = 0.964.

**K**, Schematic of the thalamic manipulation and its proposed effect on learning. Thalamic modulation is represented as an input that shapes cortical response differentiation and, consequently, the rate of learning. This panel is illustrative and does not contain an independent statistical test.
