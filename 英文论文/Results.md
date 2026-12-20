Temporal continuity of ensemble reactivation gates cross-modal transfer

> Drafting plan: five main figures across eight Results sections.
> C = main figure; S = supplementary; numbers follow the current captions (`图注.md`, `英文论文/图注345S123.md`, `英文论文/图注S4.md`).

| # | Section | Panels | Core claim |
|---|---|---|---|
| 1 | Temporal continuity is required for cross-modal transfer | Fig 1A–C (+ S1A–G) | The Transfer cohort showed a first-block advantage over naive mice; the 7d gap cohort did not |
| 2 | The light cue reactivates more of the auditory ensemble in the Transfer cohort than in the 7d gap cohort | Fig 1D–L (+ S1H) | Reactivation of the learned ensemble tracks transfer success, especially on hit trials |
| 3 | Cross-modal cue decoding is stronger in the Transfer cohort than in the 7d gap cohort | Fig 2A–E | The decoder trained on learned audio–water trials shows a larger cue-evoked increase in P(cued) in the Transfer cohort than in the 7d gap cohort |
| 4 | Trial-to-trial divergence links reactivation and early performance | Fig 3A–J (+ S4C) | Stronger ensemble reactivation accompanies lower divergence in the first transfer block, and lower divergence correlates with higher hit rates |
| 5 | Layer 5 response heterogeneity correlates with learning speed | Fig 4A–D (+ S4A, S4B) | Heterogeneity correlates with learning speed; MOp2/3 reactivation also shows a positive association, whereas divergence is not significantly related |
| 6 | Prior learning reshapes connectivity and speeds transfer in a recurrent network | Fig 4E–J (+ S2, S3) | The model illustrates how changes in synaptic weights could link layer 5 response heterogeneity to faster learning |
| 7 | Inhibition of the learned audio–water ensemble impairs early light–water performance | Fig 5A–C | cFos-targeted inhibition impairs early light–water performance |
| 8 | Thalamic inhibition reduces layer 5 RH and learning speed | Fig 5D–K (+ S4D, S4E) | Learning slowed and layer 5 RH decreased; neither first-block nor recall hit rates differed significantly between groups |

---

# 1. Temporal continuity is required for cross-modal transfer

We asked whether mice trained to lick for water in response to an audio cue could apply the same rule when a light replaced the audio cue. In the auditory task (Task A), we paired an audio cue with water in head-fixed mice. We scored a trial as a hit if the mouse licked the spout during a response window and as a miss otherwise (Figures 1A(i) and S1A(ii)). Mice began the light–water task (Task B) 12 hours (Transfer cohort) or 7 days (7d gap cohort) after reaching criterion on the auditory task (Figure 1A(iii)). The naive cohort learned the light–water association as its first task (Figure S1A(i)).

Early in auditory training, mice typically began licking after water delivery. With training, they began licking soon after audio cue onset, in anticipation of water (Figure 1A(ii)). In the first block of the light–water task, mice previously trained on the audio-task were more likely than naive mice to lick between light onset and water delivery (Figure S1G).

During light–water training, mice in the Transfer cohort had higher hit rates than mice in either the naive or the 7d gap cohort (Figure 1B). This difference was already apparent in the first-block hit rate, our measure of early performance (Figure 1C). First-block hit rates did not differ significantly between the naive and 7d gap cohorts. We estimated learning speed from the slope of a sigmoid fitted to each mouse’s trial outcomes (Figure S1B). Mice in the Transfer cohort learned the light–water association faster than naive mice. Learning speed in the 7d gap cohort was intermediate and did not differ significantly from that in either of the other cohorts (Figure 1C). Thus, the Transfer cohort showed an advantage over naive mice in both early performance and learning speed.

Mice with prior auditory training also outperformed naive mice in the delayed visual task. Among mice with prior auditory training, hit rates did not differ significantly between the undelayed and delayed tasks during light–water learning (Figure S1C). The two groups reached a 50% hit rate in a similar number of blocks (Figure S1D, top). Estimated learning speed was nevertheless higher in the undelayed task (Figure S1D, bottom). All mice in the undelayed task reached a 100% hit rate, whereas many in the delayed task plateaued below 100%. Because the sigmoid’s upper asymptote was fixed at 100%, persistent misses late in training likely flattened the fitted curves and lowered the estimates of learning speed in the delayed task.

Transfer also occurred when we reversed the order of the tasks (Figure S1A(iii)). Compared with naive mice, mice that had learned the light–water association 12 hours earlier had a higher first-block hit rate in the auditory task and reached the hit-rate threshold in fewer blocks (Figures S1E and S1F). Together, these findings suggest that training in one sensory modality can accelerate learning in another when both tasks involve the same action and reward.

# 2. The light cue reactivates more of the auditory ensemble in the Transfer cohort than in the 7d gap cohort

We next asked whether the light reactivated neurons in primary motor cortex (MOp) that had responded to the audio cue. We used two-photon calcium imaging to track GCaMP6f-expressing neurons in the tongue region of MOp across days (Figures 1A(iv) and S1H).

Some neurons developed responses to the audio cue during auditory training and responded again to the light in the first transfer block (Figure 1D). We classified neurons as learned-active if their response at the end of the response window in the last audio–water block exceeded a threshold based on their own pre-cue activity (see Methods). A small fraction of imaged neurons met this criterion in each cohort: 511 of 5107 imaged neurons in the Transfer cohort and 290 of 3523 in the 7d gap cohort. Of these, 482 and 290 neurons, respectively, were imaged in all three phases and are shown in Figure 1E. In the first transfer block, 212 neurons in the Transfer cohort and 47 in the 7d gap cohort were transfer-active, including 76 and 5 learned-active neurons, respectively (Figure 1F). Thus, a larger fraction of the learned ensemble responded to the light in the Transfer cohort.

In the Transfer cohort, the mean response of learned-active neurons to the light was larger on hit trials than on miss trials (Figure 1G). When we included all trials, the mean response was larger in the Transfer cohort than in the 7d gap cohort (Figure 1H). We next asked whether the fraction of neurons reactivated by the light also varied with performance. For each mouse, we defined the reactivation rate as the fraction of learned-active neurons that met the same activity criterion in the first light–water block. Reactivation rates were higher on hit trials than on miss trials in the Transfer cohort (Figure 1I) and higher in the Transfer cohort than in the 7d gap cohort (Figure 1J).

Within the Transfer cohort, mice with higher reactivation rates also had higher first-block hit rates (Figure 1K). These findings link reactivation of the auditory ensemble to the early performance advantage in this cohort (Figure 1L). The Transfer cohort outperformed naive mice in both early performance and learning speed. In the 7d gap cohort, the light reactivated a smaller fraction of the auditory ensemble in MOp, and we detected no advantage over naive mice on either measure.

# 3. Cross-modal cue decoding is stronger in the Transfer cohort than in the 7d gap cohort

We asked whether a decoder trained to distinguish pre-cue (base) from post-cue (cued) activity on auditory trials could also distinguish these states when the cue was a light. For each mouse, we trained two logistic classifiers with LASSO regularisation, one on naive audio-only trials and the other on learned audio–water trials (Figure 2A). Each trial contributed two population vectors, one averaged over the 1.5s before cue onset and the other over the 1.5s after cue onset. We used five-fold cross-validation within the training block. To test a different block, we fitted the decoder to all trials in its training block.

In the learned audio–water block, both decoders assigned a higher probability to the cued state, P(cued), after cue onset. At +1s, mean P(cued) exceeded the training-label shuffle range for both decoders and was higher for the decoder trained on learned audio–water trials than for the one trained on naive audio-only trials (0.925 versus 0.721, n=15 mice, linear mixed-effects model, p=4.59×10⁻⁷; Figure 2B, left).

In the Transfer cohort, mean P(cued) at +1s after light onset exceeded the shuffle range for the decoder trained on learned audio–water trials (0.673) but remained within it for the naive audio-only decoder (0.620; Figure 2B, middle). In the 7d gap cohort, both means fell within the shuffle range (Figure 2B, right).

For the decoder trained on learned audio–water trials, we compared the change in P(cued) from 1s before to 1s after cue onset, ΔP(cued), across the three test conditions (Figure 2C). Mean ΔP(cued) was larger on held-out audio–water trials than on light–water trials in the Transfer cohort (0.751 versus 0.384, p<0.001). On light–water trials, mean ΔP(cued) was larger in the Transfer cohort than in the 7d gap cohort (0.384 versus 0.080, p=0.002).

We also examined the weights of decoders fitted separately to learned audio–water trials in the Transfer cohort. Positive weights favoured the cued class and negative weights favoured the base class. Mean absolute weights were larger for cued-preferring neurons than for base-preferring neurons (Figure 2D). Together, these results suggest that the light cue evoked a population response resembling the learned auditory cue response in the Transfer cohort, with weaker evidence for this shared code in the 7d gap cohort (Figure 2E).

# 4. Trial-to-trial divergence links reactivation and early performance

In the Transfer cohort, the light cue reactivated part of the learned audio–water ensemble (Figure 1F), and the decoder trained on learned auditory trials assigned a higher P(cued) after light onset (Figure 2B, middle). Reactivation rate is defined relative to the ensemble active during a previously learned task. Because naive mice began with light–water training, we needed a population measure that could be calculated in the first light–water block of both the naive and Transfer cohorts.

Shared trial-to-trial fluctuations in cortical populations often decline after stimulus onset (Churchland et al., 2010), and low-dimensional cortical population trajectories become more reproducible across trials with motor learning (Makino et al., 2017). We therefore measured trial-to-trial divergence, which quantifies the spread of single-trial population responses relative to the magnitude of the mean response vector (see Methods). For the same mean population response, lower trial-to-trial variability corresponds to lower divergence (Figure 3A).

We first asked whether reactivation accompanied a more repeatable response to the transfer cue. In the first light–water block of the Transfer cohort, reactivation rate and divergence were negatively correlated across mice (Figure 3C). We then used divergence to compare the repeatability of light-evoked population responses across cohorts.

In vivo imaging of immediate early gene expression has revealed layer-specific memory traces in the neocortex (Xie et al., 2014). To examine how response repeatability varied by layer, we measured divergence separately in layers 2/3 and 5, alternating between imaging planes 250 µm apart (Figure 3B). To ask whether learning tightened the population constraint, we compared the first AudioOnly block with the last non-recall Learned Audio–Water block. Divergence decreased significantly in both MOp2/3 and MOp5 after mice learned the audio–water task (Figure 3E). The lower divergence indicates greater trial-to-trial stability and a more constrained population state space after learning.

We next asked whether this constraint extended to a new cue. Compared with the Naive Light group, the Transfer group showed lower divergence in MOp2/3 during the first light–water block, whereas MOp5 did not differ significantly (Figure 3F, top). This layer-specific effect suggests that the constraint associated with the learned audio–water task was strongest in MOp2/3, which may play a more important role in forming the memory trace. The effect depended on the transfer interval. In the Gap 7d group, divergence did not differ significantly from Naive Light in either layer (Figure 3F, bottom). Direct comparison of the Transfer and Gap 7d groups again showed a significant difference in MOp2/3 but not in MOp5 (Figure 3G). The lower MOp2/3 divergence in the Transfer group accompanied its better early performance (Figure 1C).

Finally, we asked whether divergence also contracted during continued learning of the light–water task. In both the Transfer and Gap 7d groups, divergence was significantly lower in the first Final block than in the first Transfer block in both layers (Figure 3H). Thus, divergence contraction was not specific to the audio–water task or to the initial transfer stage. It also emerged during later learning of the light–water task.

To assess how learned-active neurons contributed to response consistency, we recalculated divergence in the first light–water block of the Transfer cohort after excluding these neurons. Using the same trials for both calculations, we found that exclusion increased divergence in both layers 2/3 and 5 (Figure 3D).

Mice with higher reactivation rates also had higher hit rates in the first transfer block (Figure 1K). Across both audio–water and light–water learning, higher hit rates were associated with lower divergence across blocks (Figure 3I and Figure S4C). Thus, the relationship between divergence and behavioral performance was observed across tasks rather than in a single comparison. As learning progressed, behavioral performance improved while the population state space became more constrained.

# 5. Layer 5 response heterogeneity correlates with learning speed

We next asked whether a population-level measure derived from calcium imaging varied with the behavioral transfer advantage. The Transfer cohort learned the light–water association faster than naive mice, whereas the 7d gap cohort showed no significant advantage over naive mice (Figures 1B and 1C). Previous work has suggested that differences in how individual neurons respond to the same cue may be related to learning speed.

Divergence measures how repeatable the population response is from trial to trial. It says nothing about how that response is distributed among cells: two populations can be equally reproducible while in one all cells are driven by a similar amount and in the other a small subset is driven far more strongly. We therefore measured response heterogeneity (RH), a statistic defined across cells rather than across trials: the standard deviation, across the imaged cells of a layer, of the response at 1s after cue onset (Figures 4A and 4B). RH describes the shape of the response distribution rather than its size; a block in which every cell responds by a similar amount has RH near zero.

RH was positively correlated with learning speed in both MOp2/3 and MOp5 (Figure 4C), indicating that RH can capture differences in how quickly mice learned the light–water task.

We compared RH during light–water learning across the naive, Transfer and 7d gap cohorts within each layer (Figure 4D). Mean RH was higher in the Transfer cohort than in naive mice in both layers, but the difference was significant only in layer 5 (0.295 versus 0.207, adjusted p=0.0256). Mean RH was lower in the 7d gap cohort than in the Transfer cohort in both layers, although neither difference was significant. RH also did not differ significantly between the naive and 7d gap cohorts in either layer.

These observations raised a mechanistic question: how does learning generate differences in the responses of individual neurons? Following an experimental–computational strategy that compared recurrent-network activity with neural population recordings during motor adaptation (Feulner et al., 2025), we used a recurrent network to examine how learning could reshape synaptic connectivity and generate response heterogeneity.

# 6. Prior learning reshapes connectivity and speeds transfer in a recurrent network

We built a two-layer recurrent network with about 2% initial effective connectivity to examine how prior learning could influence both layer 5 RH and learning speed (Figure 4E). We based the synaptic update rules on three-factor learning theory (Frémaux & Gerstner, 2016; Gerstner et al., 2018). Naive networks learned Cue B directly, whereas transfer networks first learned Cue A to a block of 100% hits (Figure S2 and Methods).

We used the same manually tuned hyperparameters for both groups. These included the fractions of layer 2/3 units receiving Cue A and Cue B (20% and 10%, respectively, with five units in common), the noise scale (0.05), synaptic weight bounds (−5 to 0.7), the cue learning rate (0.06) and the thresholds for excitatory plasticity (0.3) and hit detection (0.6). We selected the model to reproduce a steeper Cue B learning curve and higher RH in layer 5 excitatory units after pretraining. These two effects were therefore selection criteria, not independent predictions.

The fitted Cue B learning curve was steeper for pretrained than for naive networks (slopes 2.029 versus 1.324; Figure 4F). In the first Cue B block, the mean across layer 5 excitatory units of their trial-median activity was higher in pretrained than in naive networks after the first recurrent update (0.145 versus 0.048; Figure 4G). The heat maps show the initial state and this first update, not the full response used to calculate RH.

Before Cue B training, the standard deviation of positive weights was higher after pretraining for E→E, E→I and I→E connections, but not significantly different for I→I connections (Figure 4H, upper). During Cue B learning, pretrained networks had higher RH in layer 5 excitatory units and lower RH in both layer 2/3 populations. The difference in layer 5 inhibitory units was not significant (Figure 4H, lower). Cue A learning shifted the distribution of positive connection weights towards the upper bound in all four connection classes (Figure 4I).

Pretraining strengthened inhibition from layer 2/3 units responsive to both cues onto layer 5 excitatory readout units assigned low target activity, which responded less to Cue B (Figures S3A and S3B). During early Cue B training, pretrained networks had pre-cue reverse updates on fewer trials and showed larger net gains in weights from Cue B-responsive units to readout units assigned high target activity (Figures S3C and S3D). Selective inhibition may increase learning speed during transfer by reducing interference from background activity and preserving cue-specific weight gains (Figure S3E).

We propose that a broader distribution of synaptic weights after Cue A learning helps differentiate the responses of layer 5 units to Cue B. Less interference from other units could then allow the network to reach the learned Cue B state more directly (Figure 4J).

# 7. Inhibition of the learned audio–water ensemble impairs early light–water performance

To test whether the learned audio–water ensemble contributes to early light–water performance, we used activity-dependent tagging and chemogenetic inhibition. After cFos-CreER mice reached criterion on the audio–water task, we used cFos-TRAP to tag MOp neurons active during subsequent audio–water sessions. The tagged neurons expressed hM4D(Gi)-mCherry and were inhibited with clozapine N-oxide (CNO) during light–water training. Control mice received tamoxifen in the home cage, so that no learning-related ensemble was tagged. They received the same CNO treatment (Figure 5A).

Inhibiting the tagged ensemble impaired light–water performance. Hit rates were lower across the light–water task in mice with a silenced MOp ensemble than in controls with the same audio–water history (Figure 5B). Inhibited mice also required more blocks to reach a 50% hit rate (Figure 5C). Because the manipulation was restricted to the cells that had been active during the first task, these experiments link the behavioural benefit to the reactivation of that specific population rather than to a general effect of prior training.

# 8. Thalamic inhibition reduces layer 5 RH and learning speed

We next examined whether perturbing an upstream input to MOp reduced learning speed and whether this reduction was accompanied by lower RH. The posterior thalamus participates in cortico-thalamo-cortical circuits involving motor cortex (Shepherd and Yamawaki, 2021). In rats, inactivation of the posterior thalamic nucleus (PO) attenuated early whisker-evoked field potentials in motor cortex (Casas-Torremocha et al., 2017). The reciprocal projections between PO and MOp (Figure S4D) made the posterior thalamus around PO a candidate for modulating cortical responses during transfer.

We injected AAV2/9-hSyn-hM4D(Gi)-mCherry-WPRE bilaterally into a region of the posterior thalamus centred on PO. We administered CNO before light–water transfer blocks to inhibit this region and recorded MOp calcium activity in a subset of mice during training (Figure 5D). Thalamus-inhibited mice showed poorer light–water performance than controls across training (Figure 5E). They also had lower learning speed and required more blocks to reach a 50% hit rate (Figure 5F).

The injection sites showed hM4D(Gi)-mCherry expression in the posterior thalamus and GCaMP6f expression in MOp (Figure S4E). We next asked whether thalamic inhibition affected performance in the first light–water transfer block or recall of the audio–water task. We detected no significant group difference in either measure (Figure 5G, left and right). Thus, thalamic inhibition did not significantly affect performance in the first light–water transfer block or recall of the audio–water task, although it slowed learning across subsequent light–water blocks.

The reduction in learning speed after thalamic inhibition was accompanied by lower RH in layer 5, with no significant RH difference in layer 2/3 (Figure 5H). Layer 5 was also the only layer in which RH differed significantly between the naive and Transfer cohorts (Figure 4D).

To model thalamic inhibition, we halved the teaching signal during Cue B training (Figure 5I). Networks receiving the reduced signal learned Cue B more slowly than control networks (fitted slopes 0.432 versus 2.029; Figure 5J). RH was lower in both excitatory and inhibitory units in layer 5, whereas neither population in layer 2/3 showed a significant difference (Figure 5K). This pattern paralleled the layer-specific reduction in RH observed in mice (Figure 5H).

---

# References

Frémaux, N., & Gerstner, W. (2016). Neuromodulated spike-timing-dependent plasticity, and theory of three-factor learning rules. *Frontiers in Neural Circuits, 9*, 85. https://doi.org/10.3389/fncir.2015.00085

Feulner, B., Perich, M. G., Miller, L. E., Clopath, C., & Gallego, J. A. (2025). A neural implementation model of feedback-based motor learning. *Nature Communications, 16*, 1805. https://doi.org/10.1038/s41467-024-54738-5

Gerstner, W., Lehmann, M., Liakoni, V., Corneil, D., & Brea, J. (2018). Eligibility traces and plasticity on behavioral time scales: Experimental support of neoHebbian three-factor learning rules. *Frontiers in Neural Circuits, 12*, 53. https://doi.org/10.3389/fncir.2018.00053

Casas-Torremocha, D., Clascá, F., & Núñez, Á. (2017). Posterior thalamic nucleus modulation of tactile stimuli processing in rat motor and primary somatosensory cortices. *Frontiers in Neural Circuits, 11*, 69. https://doi.org/10.3389/fncir.2017.00069

Chelaru, M. I., & Dragoi, V. (2008). Efficient coding in heterogeneous neuronal populations. *Proceedings of the National Academy of Sciences of the United States of America, 105*(42), 16344–16349. https://doi.org/10.1073/pnas.0807744105

Churchland, M. M., Yu, B. M., Cunningham, J. P., et al. (2010). Stimulus onset quenches neural variability: A widespread cortical phenomenon. *Nature Neuroscience, 13*(3), 369–378. https://doi.org/10.1038/nn.2501

Golub, M. D., Sadtler, P. T., Oby, E. R., et al. (2018). Learning by neural reassociation. *Nature Neuroscience, 21*(4), 607–616. https://doi.org/10.1038/s41593-018-0095-3

Hennig, J. A., Oby, E. R., Golub, M. D., et al. (2021). Learning is shaped by abrupt changes in neural engagement. *Nature Neuroscience, 24*(5), 727–736. https://doi.org/10.1038/s41593-021-00822-8

Makino, H., Ren, C., Liu, H., Kim, A. N., Kondapalli, N., Liu, X., Kuzum, D., & Komiyama, T. (2017). Transformation of cortex-wide emergent properties during motor learning. *Neuron, 94*(4), 880–890.e8. https://doi.org/10.1016/j.neuron.2017.04.015

Sadtler, P. T., Quick, K. M., Golub, M. D., et al. (2014). Neural constraints on learning. *Nature, 512*(7515), 423–426. https://doi.org/10.1038/nature13665

Saxe, A. M., McClelland, J. L., & Ganguli, S. (2014). Exact solutions to the nonlinear dynamics of learning in deep linear neural networks. *International Conference on Learning Representations (ICLR 2014)*. arXiv:1312.6120. https://doi.org/10.48550/arXiv.1312.6120

Shepherd, G. M. G., & Yamawaki, N. (2021). Untangling the cortico-thalamo-cortical loop: Cellular pieces of a knotty circuit puzzle. *Nature Reviews Neuroscience, 22*(7), 389–406. https://doi.org/10.1038/s41583-021-00459-3

Xie, H., Liu, Y., Zhu, Y., Ding, X., Yang, Y., & Guan, J. S. (2014). In vivo imaging of immediate early gene expression reveals layer-specific memory traces in the mammalian brain. *Proceedings of the National Academy of Sciences, 111*(7), 2788–2793. https://doi.org/10.1073/pnas.1316808111
