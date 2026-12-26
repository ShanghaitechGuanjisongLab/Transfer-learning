Temporal continuity of ensemble reuse gates cross-modal transfer

> Drafting plan: five main figures across eight Results sections.
> C = main figure; S = supplementary; numbers follow the current captions (`图注.md`, `英文论文/图注345S123.md`, `英文论文/图注S4.md`).

| # | Section | Panels | Core claim |
|---|---|---|---|
| 1 | Temporal continuity is required for cross-modal transfer | Fig 1A–C (+ S1A–G, S1I) | The Transfer cohort showed a first-block advantage over naive mice; the 7d gap cohort did not |
| 2 | The light cue reactivates more of the auditory ensemble in the Transfer cohort than in the 7d gap cohort | Fig 1D–L (+ S1H) | Reactivation of the learned ensemble tracks transfer success, especially on hit trials |
| 3 | Cross-modal cue decoding is stronger in the Transfer cohort than in the 7d gap cohort | Fig 2A–E | The decoder trained on learned audio–water trials shows a larger cue-evoked increase in P(cued) in the Transfer cohort than in the 7d gap cohort |
| 4 | Trial-to-trial divergence links reactivation and early performance | Fig 3A–J (+ S4C) | Stronger ensemble reactivation accompanies lower divergence in the first transfer block, and lower divergence correlates with higher hit rates |
| 5 | Layer 5 response heterogeneity correlates with learning speed | Fig 4A–D (+ S4A, S4B) | Heterogeneity correlates with learning speed; MOp2/3 reactivation also shows a positive association, whereas divergence is not significantly related |
| 6 | Prior learning reshapes connectivity and speeds transfer in a recurrent network | Fig 4E–J (+ S2, S3) | The model illustrates how changes in synaptic weights could link layer 5 response heterogeneity to faster learning |
| 7 | Inhibition of the learned audio–water ensemble impairs early light–water performance | Fig 5A–C | cFos-targeted inhibition impairs early light–water performance |
| 8 | Thalamic inhibition reduces layer 5 RH and learning speed | Fig 5D–K (+ S4D, S4E) | Learning slowed and layer 5 RH decreased; neither first-block nor recall hit rates differed significantly between groups |

---

# 1. Temporal continuity is required for cross-modal transfer

We asked whether mice that had learned to lick for water in response to a sound could apply the same rule when a light replaced the sound (Figures 1A(i) and S1A(ii)). Mice began visual training either soon after learning the auditory task (Transfer cohort) or after a longer break (7d gap cohort; Figure 1A(iii)). Naive mice learned the visual task first (Figure S1A(i)).

In the delayed task, the example mouse began licking sooner after sound onset as auditory training progressed (Figure 1A(ii)). In the first light–water block of the undelayed task, mice with prior auditory training were more likely than naive mice to lick before water delivery (Figure S1G).

During light–water training, mice in the Transfer cohort had higher hit rates than mice in either the naive or the 7d gap cohort (Figure 1B). The advantage was evident in the first block, whereas first-block hit rates did not differ significantly between the naive and 7d gap cohorts (Figure 1C). The Transfer cohort also learned the light–water association faster than naive mice. Learning speed in the 7d gap cohort was intermediate and did not differ significantly from that in either of the other cohorts (Figures 1C and S1B).

In the delayed visual task, mice with prior auditory training also had higher hit rates than naive mice (Figure S1I). Among mice with prior auditory training, we detected no significant difference between the delayed and undelayed tasks in hit rates or in the number of blocks needed to reach the hit-rate threshold (Figures S1C and S1D, top). Estimated learning speed was nevertheless higher in the undelayed task (Figure S1D, bottom). All mice in that task eventually performed without misses, whereas many in the delayed task continued to miss trials late in training. These persistent misses may have lowered the estimated learning speed in the delayed task.

Transfer also occurred when we reversed the order of the tasks (Figure S1A(iii)). Mice that had recently learned the light–water association had a higher first-block hit rate in the auditory task and reached the hit-rate threshold in fewer blocks than naive mice (Figures S1E and S1F). Together, these findings suggest that training in one sensory modality can accelerate learning in another when both tasks involve the same action and reward.

# 2. The light cue reactivates more of the auditory ensemble in the Transfer cohort than in the 7d gap cohort

We tracked the same neurons across days in the tongue region of primary motor cortex (MOp) to ask whether the light reactivated neurons that had responded to the sound (Figures 1A(iv) and S1H).

Some neurons developed responses to the sound during auditory training and responded again to the light in the first transfer block (Figure 1D). In both cohorts, only a small fraction of imaged neurons responded to the learned auditory cue (the learned-active ensemble; Figure 1E). The light reactivated a larger fraction of this ensemble in the Transfer cohort than in the 7d gap cohort (Figure 1F).

In the Transfer cohort, learned-active neurons responded more strongly to the light on hit trials than on miss trials (Figure 1G). Across hit and miss trials, their mean response was larger in the Transfer cohort than in the 7d gap cohort (Figure 1H). Reactivation rates showed the same pattern: a larger fraction of the ensemble responded on hits than on misses (Figure 1I) and in the Transfer cohort than in the 7d gap cohort (Figure 1J).

Within the Transfer cohort, mice with higher reactivation rates also had higher first-block hit rates (Figure 1K). Thus, the early performance advantage after recent auditory learning was associated with stronger reactivation of the auditory ensemble (Figure 1L).

# 3. Cross-modal cue decoding is stronger in the Transfer cohort than in the 7d gap cohort

Could the pattern of activity that distinguished the cued state from baseline on auditory trials also identify the cued state when the cue was a light? We compared decoders trained on naive audio-only trials and on learned audio–water trials (Figure 2A).

In the learned audio–water block, the probability assigned to the cued state, P(cued), rose after sound onset for both decoders. At the time of water delivery, both means exceeded the shuffle range, and the decoder trained on learned audio–water trials gave the higher estimate (Figure 2B, left).

When the cue switched to light, only the decoder trained on learned audio–water trials exceeded the shuffle range in the Transfer cohort (Figure 2B, middle). In the 7d gap cohort, both means fell within the shuffle range (Figure 2B, right).

For the decoder trained on learned audio–water trials, the cue-evoked increase in P(cued) was larger on held-out auditory trials than on visual trials in the Transfer cohort. On visual trials, the increase was larger in the Transfer cohort than in the 7d gap cohort (Figure 2C).

In the Transfer cohort, neurons favouring the cued state had larger mean absolute decoder weights than neurons favouring baseline (Figure 2D). Together, these findings suggest that the light recruited activity related to the shared cue–water association soon after auditory learning. The weaker cross-modal readout after a longer break does not establish that the auditory memory was lost (Figure 2E).

# 4. Trial-to-trial divergence links reactivation and early performance

Reactivation and cross-modal decoding both depend on an earlier auditory experience (Figures 1F and 2B). To compare the Transfer cohort with mice learning the visual task for the first time without prior auditory training, we asked how consistently the population responded to the light across trials.

Shared fluctuations in cortical activity often decline after stimulus onset (Churchland et al., 2010), and population trajectories become more reproducible with motor learning (Makino et al., 2017). We used trial-to-trial divergence to assess response consistency: for a given mean response, lower divergence indicates greater consistency (Figure 3A). Because memory traces can differ across cortical layers (Xie et al., 2014), we examined layers 2/3 and 5 separately (Figure 3B).

Across light–water blocks, higher hit rates accompanied lower divergence in both the naive and Transfer cohorts (Figure 3C). We observed the same inverse relationship during auditory learning (Figure S4C). In the first light–water block, mice in the Transfer cohort with stronger reactivation of the auditory ensemble showed lower divergence (Figure 3D). Excluding neurons active during the learned auditory task increased divergence in both layers (Figure 3G). These neurons thus contributed to the consistency of the response to the new cue.

Divergence was lower in both MOp2/3 and MOp5 in the last learned audio–water block before transfer than in the first audio-only block (Figure 3E). This increased trial-to-trial stability suggests that auditory learning constrained the range of population responses to the sound.

Did this constraint extend to a new cue? In the first light–water block, the Transfer group showed lower divergence than the Naive Light group in MOp2/3 but not in MOp5 (Figure 3F, top). The Gap 7d and Naive Light groups did not differ significantly in either layer (Figure 3F, bottom). Divergence was also lower in the Transfer group than in the Gap 7d group in MOp2/3, with no significant difference in MOp5 (Figure 3H). The lower MOp2/3 divergence accompanied better early performance (Figure 1C) and stronger reactivation of the auditory ensemble (Figure 1J), consistent with a role for MOp2/3 in expressing the memory trace during transfer.

In both the Transfer and Gap 7d groups, divergence fell in both layers from the first Transfer block to the first Final block (Figure 3I). Thus, population responses became more constrained as performance improved in both tasks. Some of the response consistency acquired during auditory learning may persist when the cue switches to light (Figure 3J).

# 5. Layer 5 response heterogeneity correlates with learning speed

The Transfer cohort showed an advantage in both early performance and learning speed (Figures 1B and 1C). Mice with stronger reactivation in layer 2/3 learned faster, whereas we detected no significant association in layer 5 (Figure S4A). First-block divergence, pooled across layers, did not correlate significantly with learning speed (Figure S4B).

Equally reproducible population responses can arise when neurons respond similarly or when a subset responds much more strongly than the rest. We therefore asked whether learning speed tracked the variation in response strength across neurons, which we call response heterogeneity (RH; Figures 4A and 4B).

Within the Transfer cohort, mice with higher RH learned the light–water association faster. This relationship was evident in both layers (Figure 4C).

The comparison across cohorts revealed a different pattern. Mean RH was higher in the Transfer cohort than in naive mice in both layers, but the difference was significant only in layer 5. The 7d gap cohort did not differ significantly from either of the other cohorts in either layer (Figure 4D).

These observations raised a mechanistic question: how does learning generate differences in the responses of individual neurons? Following an experimental–computational strategy that compared recurrent-network activity with neural population recordings during motor adaptation (Feulner et al., 2025), we used a recurrent network to examine how learning could reshape synaptic connectivity and generate response heterogeneity.

# 6. Prior learning reshapes connectivity and speeds transfer in a recurrent network

We compared networks that learned Cue B directly with networks that first learned Cue A (Figure 4E). The network used synaptic updates based on three-factor learning theory (Frémaux & Gerstner, 2016; Gerstner et al., 2018; Figure S2).

We used the same parameters for both groups and selected the model to reproduce two features after pretraining: faster Cue B learning and higher RH in layer 5 excitatory units. These effects were selection criteria, not independent predictions.

Pretrained networks had higher hit rates than naive networks during early Cue B training (Figure 4F). Stronger responses in layer 5 excitatory units were already evident in the first Cue B block, immediately after the first recurrent update (Figure 4G).

Before Cue B training, positive weights were more variable after pretraining for E→E, E→I and I→E connections. We detected no significant difference for I→I connections (Figure 4H, upper). During Cue B learning, pretrained networks had higher RH in layer 5 excitatory units and lower RH in both layer 2/3 populations. The difference in layer 5 inhibitory units was not significant (Figure 4H, lower). In every connection class, a larger fraction of positive weights lay near the upper bound after pretraining (Figure 4I).

Pretraining strengthened inhibition from layer 2/3 units responsive to both cues onto layer 5 excitatory readout units assigned low target activity, which responded less to Cue B (Figures S3A and S3B). During early Cue B training, pretrained networks had pre-cue reverse updates on fewer trials and showed larger net gains in weights from Cue B-responsive units to readout units assigned high target activity (Figures S3C and S3D). Selective inhibition may increase learning speed during transfer by reducing interference from background activity and preserving cue-specific weight gains (Figure S3E).

We propose that a broader distribution of synaptic weights after Cue A learning helps differentiate the responses of layer 5 units to Cue B. Less interference from other units could then allow the network to reach the learned Cue B state more directly (Figure 4J).

# 7. Inhibition of the learned audio–water ensemble impairs early light–water performance

Does reactivating the auditory ensemble help mice respond to the light? We inhibited MOp neurons tagged during performance of the learned audio–water task and compared these mice with controls tagged in the home cage (Figure 5A).

Despite the same auditory training history, mice with the auditory ensemble inhibited had lower hit rates during early light–water learning (Figure 5B) and took more blocks to reach the hit-rate threshold (Figure 5C). These findings support a role for the previously active MOp ensemble in early performance on the new task.

# 8. Thalamic inhibition reduces layer 5 RH and learning speed

We next examined whether perturbing an upstream input to MOp reduced learning speed and whether this reduction was accompanied by lower RH. The posterior thalamus participates in cortico-thalamo-cortical circuits involving motor cortex (Shepherd and Yamawaki, 2021). In rats, inactivation of the posterior thalamic nucleus (PO) attenuated early whisker-evoked field potentials in motor cortex (Casas-Torremocha et al., 2017). The reciprocal projections between PO and MOp (Figure S4D) made the posterior thalamus around PO a candidate for modulating cortical responses during transfer.

We inhibited the posterior thalamus around PO during light–water transfer (Figure 5D). The injection sites showed hM4D(Gi)-mCherry expression in the posterior thalamus and GCaMP6f expression in MOp (Figure S4E). Compared with mCherry controls, mice with thalamic inhibition had lower hit rates during training (Figure 5E) and learned more slowly (Figure 5F, top). The number of blocks needed to reach a 50% hit rate did not differ significantly between groups (Figure 5F, bottom).

Mice with thalamic inhibition had a lower hit rate than mCherry controls in the first light–water transfer block (Figure 5G, left). We detected no significant group difference during subsequent recall of the learned audio–water task (Figure 5G, right).

Compared with a separate imaging control group, mice with thalamic inhibition had lower RH in layer 5. We detected no significant difference in layer 2/3 (Figure 5H). Layer 5 was also the only layer in which RH differed significantly between the naive and Transfer cohorts (Figure 4D).

We asked whether a weaker teaching signal could reproduce these effects in the network (Figure 5I). Networks receiving the weaker signal learned Cue B more slowly than controls (Figure 5J). RH was lower in both excitatory and inhibitory units in layer 5, whereas neither population in layer 2/3 showed a significant difference (Figure 5K). This pattern paralleled the layer-specific reduction in RH observed in mice (Figure 5H).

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
