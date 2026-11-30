# Figure 4 | Cortical response heterogeneity and transfer learning

**A**, Definition of response heterogeneity (RH) as the standard deviation of responses across cells at a given time after cue onset. The upper and lower rows illustrate low and high RH, respectively, with individual response traces and the corresponding distributions of z scores.

**B**, Representative light-water transfer block. The histogram shows the distribution of per-cell response z scores at 1 s after cue onset for cells with scores between -1 and 1 (RH = 0.41). The three-dimensional heat map shows single-trial z-scored responses from 0 to 2 s after cue onset, with cells ordered by their response at 1 s.

**C**, Per-mouse sigmoid learning slope versus RH in the transfer cohort, separately for MOp2/3 (left) and MOp5 (right). Slopes were obtained by maximum-likelihood fitting of individual-trial light-water outcomes, with lower asymptote fixed at 0 and upper asymptote at 1. RH was calculated across cells at cue +1 s using the selected pre-ceiling sessions. Points denote individual mice (n = 8 per layer); grey lines are linear fits. Two-sided Spearman correlations were used: MOp2/3, ρ = 0.643, p = 0.096; MOp5, ρ = 0.738, p = 0.0458.

**D**, RH in MOp2/3 and MOp5 for the naïve, 12 h, and 7 d cohorts. Sample sizes in that order are 13, 8, and 6 mice for MOp2/3 and 10, 8, and 6 for MOp5. Bars show mean ± SEM. The upper panel compares naïve and 12 h mice, and the lower panel compares 12 h and 7 d mice. Cohorts were compared within each layer using ANOVA-based multiple comparisons conducted separately for each panel. An asterisk denotes $p < 0.05$.

**E**, Architecture of the sparse recurrent neural network (RNN). The schematic shows an upper layer (L2) and a lower layer (L5), each containing 64 excitatory and 16 inhibitory neurons, with approximately 2% connectivity.

**F**, Simulated L5 responses in the initial training unit for Cue A or Cue B. The three heat maps show naïve responses to Cue A, naïve responses to Cue B, and responses to Cue B after Cue A pretraining. Values are median responses across trials at the first two decision iterations. Cells are sorted separately in each heat map by the integral of their response over the displayed iterations.

**G**, Connection-weight variability and Cue B response heterogeneity in the model. The upper panel shows the standard deviation of E→E, E→I, I→E, and I→I weights in naïve networks and after Cue A pretraining, before formal Cue B training. The lower panel compares RH during Cue B learning in naïve and transfer networks for excitatory (E) and inhibitory (I) populations in L2/3 and L5. Bars show mean ± SEM across 50 simulated mice per condition. Comparisons are within each connection or cell class.

**H**, Simulated Cue B learning in naïve networks and networks pretrained on Cue A (Transfer). Points show block-wise mean hit rate ± SEM across 50 simulated mice per condition. Curves show group-level sigmoid fits. The bracket marks the group effect across blocks 1–7 from a linear mixed-effects model with block and group as fixed effects and a random intercept for each simulated mouse ($p < 0.001$).

**I**, Proposed explanation for faster Cue B learning after Cue A pretraining. The schematic links a broader distribution of connection weights to more differentiated L5 responses, less interference from other cells, and a more direct learning trajectory towards the Cue B target.

# Figure 5 | Effects of cortical and thalamic inhibition on transfer learning

**A**, Activity-dependent tagging and chemogenetic inhibition of MOp neurons in cFos-CreER mice. Tamoxifen (TM) was paired with audio-water training in the experimental group and given in the home cage in controls. Intraperitoneal clozapine-N-oxide (CNO) was administered for light-water transfer to inhibit the tagged ensemble in the experimental group. The representative section shows DIO-hM4D(Gi)-mCherry expression in red and DAPI staining in blue. Scale bar, 200 µm.

**B**, Light-water learning over blocks 1–7 after cFos-targeted MOp inhibition (n = 3 mice) or in controls (n = 9). Points show block-wise mean hit rate ± SEM. The group effect was tested using a linear mixed-effects model with block and group as fixed effects and a random intercept for mouse ($p = 0.00141$).

**C**, Blocks to 50% hit rate for the mice in B. The first crossing of 50% was estimated by linear interpolation between adjacent blocks. Mice that remained below criterion throughout were assigned one block beyond their last scored block. Bars show mean ± SEM. The asterisk denotes the two-sided Wilcoxon rank-sum test ($p = 0.0182$).

**D**, Experimental design for combining MOp calcium imaging with chemogenetic thalamic inhibition. Green marks GCaMP6f expression in MOp, and red marks hM4D(Gi)-mCherry expression in the thalamus.

**E**, Light-water learning in Control (n = 22 mice) and thalamus-inhibited (TH, n = 12) groups. Points show block-wise mean hit rate ± SEM. The group effect over blocks 1–7 was tested using the linear mixed-effects model described in B ($p = 0.00214$).

**F**, Learning speed (top) and blocks to 50% hit rate (bottom) in Control (n = 22 mice) and TH (n = 12) groups. Learning speed is the per-mouse slope from a penalized sigmoid fit to trial outcomes with the lower asymptote fixed at zero. Blocks to 50% were estimated as in C. Bars show mean ± SEM. Two-sided Wilcoxon rank-sum tests gave $p = 0.00262$ for learning speed and $p = 0.0432$ for blocks to 50%.

**G**, RH in MOp2/3 and MOp5 during light-water transfer. For each cell, median trial responses at 1 s after cue onset were averaged across eligible sessions before the first block with 100% hit rate. RH was calculated per mouse and layer as the standard deviation across cells with averaged z scores between -1 and 1. Bars show mean ± SEM (Control n = 8, TH n = 5). Two-sided Wilcoxon rank-sum tests gave $p = 0.622$ in MOp2/3 and $p = 0.0295$ in MOp5.

**H**, Schematic of post-hoc teaching in the model. Simulated thalamic inhibition halves the teaching signal relative to the control condition. The diagram depicts weaker Hebbian strengthening under the reduced signal.

**I**, Simulated Cue B learning under the control and reduced teaching signals in H. Points show block-wise mean hit rate ± SEM across 50 simulated mice per condition. Curves show group-level sigmoid fits with slopes of 2.029 for Control and 0.432 for TH inhibited. The bracket marks the group effect over blocks 1–7 from the linear mixed-effects model described in B ($p < 0.001$).

**J**, Model Cue B RH in excitatory (E) and inhibitory (I) populations in L2/3 (top) and L5 (bottom). Bars show mean ± SEM across 50 simulated mice per condition. Two-sided Wilcoxon rank-sum tests comparing Control with TH inhibited gave $p = 0.617$ and $p = 0.139$ for L2/3 E and I, respectively, and $p < 0.001$ and $p = 0.964$ for L5 E and I, respectively.

**K**, Proposed layer-specific mechanisms of cross-modal transfer. Left, reactivation of the learned audio-water ensemble in MOp2/3 during 12 h transfer is proposed to stabilize responses across light-water trials and support a high first-block hit rate. Naïve and 7 d transfer conditions are depicted with greater trial-to-trial divergence and lower first-block hit rates. Right, thalamic modulation is proposed to promote greater response heterogeneity across MOp5 cells and faster learning. Naïve and TH-inhibited conditions are depicted with more uniform cell responses and slower learning.
