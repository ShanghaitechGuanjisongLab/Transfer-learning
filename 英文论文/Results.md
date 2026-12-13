Temporal continuity of ensemble reactivation gates cross-modal transfer

> Drafting plan — five main figures split into nine Results sections.
> C = main figure; S = supplementary; numbers follow the current captions (`图注.md`, `英文论文/图注345S123.md`, `英文论文/图注S4.md`).

| # | Section | Panels | Core claim |
|---|---|---|---|
| 1 | Temporal continuity is required for cross-modal transfer | Fig 1A–C (+ S1A–G) | Learning in one modality benefits learning in another 12hours later, but not 7days later; the benefit is visible from the first block |
| 2 | The learned ensemble is reactivated after 12h, not after 7d | Fig 1D–L (+ S1H) | Reactivation of the learned ensemble tracks transfer success, especially on hit trials |
| 3 | Learning installs a cued population code that the transfer cue reads out through reactivated neurons | Fig 2A–F | The cue-state decoder gains strength with learning and its weights sit on reactivated cells |
| 4 | Trial-to-trial divergence links reactivation and early performance | Fig 3A–G (+ S4C) | Stronger ensemble reactivation accompanies lower divergence in the first transfer block, and lower divergence correlates with higher hit rates |
| 5 | Layer 5 response heterogeneity correlates with learning speed | Fig 4A–D (+ S4A, S4B) | Heterogeneity correlates with learning speed; MOp2/3 reactivation also shows a positive association, whereas divergence is not significantly related |
| 6 | Connection Weight variability generates heterogeneity and speeds transfer (model) | Fig 4E–I | A sparse recurrent network reproduces the heterogeneity–learning link |
| 7 | Inhibition of the learned audio–water ensemble impairs early light–water performance | Fig 5A–C | cFos-targeted inhibition impairs early light–water performance |
| 8 | Thalamic inhibition lowers heterogeneity and slows learning | Fig 5D–J | Thalamic inhibition leaves reactivation and early performance statistically unchanged (underpowered) but flattens L5 heterogeneity; a teaching-signal model reproduces the effect |
| 9 | A layer-specific framework for cross-modal transfer | Fig 5K | Reactivation in L2/3 and heterogeneity in L5 are the two factors that jointly determine transfer |

---

# 1. Temporal continuity is required for cross-modal transfer

To determine whether the benefit of one learning experience can carry over to a different sensory modality — and, if so, for how long — we used a cross-modal transfer paradigm in head-fixed mice: animals first learned an audio–water association (Task A) and were then, after a variable delay, trained on a light–water association (Task B, the transfer task) (Figure 1A, i and iii). Two cohorts learned Task A and were then moved to Task B either 12hours (12h cohort) or 7days (7d cohort) later, without any further Task A training, and a third, naive cohort learned the light–water association for the first time. Because the two tasks shared the same response but not the cue, Task B gave two independent measures of the earlier learning: the hit rate in its first block, reflecting how much had carried over across modalities before any feedback from the new contingency, and learning speed, estimated from the slope of the learning curve. We therefore asked how both measures changed with the interval between tasks. Single-trial lick rasters illustrate the behavioral change that defines a hit: at the start of learning, licking was sparse and began after water delivery, whereas after learning mice licked in anticipation of water, immediately after cue onset (Figure 1A(ii); Figure S1A for the naive and reverse-transfer designs).

Learning curves differed across the cohorts (Figure 1B). Mice transferred after 12h started well above the naive cohort and stayed above it throughout the first blocks, whereas mice transferred after 7d were indistinguishable from naive mice. The same contrast held in the very first block, before any feedback from the new contingency: first-block hit rate was 0.565 in the 12h cohort against 0.193 in naive mice, and fell back to 0.133 after 7d, no different from naive mice (Figure 1C). Learning speed, quantified as the slope k of a sigmoid fitted to individual trial outcomes, was also higher after 12h than in naive mice, and the 7d cohort lay between the two, not significantly different from either (Figure 1C). Thus, the transfer advantage after 12h extended from first-block performance to subsequent learning speed.

Two control experiments (Figure S1) show that this transfer does not depend on the exact cue–water timing and is not specific to the audio-to-light direction. When the response window was extended so that water arrived 2.5s after cue onset instead of 1s, the learning curves and first-block hit rates were comparable (Figure S1C), although learning speed was higher in the undelayed group, at 2.12 versus 0.82 per block (Figure S1D). The reverse direction transferred as well. During audio–water training, mice that had learned light–water 12h earlier had a higher first-block hit rate (85.4% versus 53.8%) and reached criterion in fewer blocks (1.02 versus 1.17) than naive mice (Figures S1E and S1F). In the first block of the undelayed light–water task, licking between cue onset and water delivery was more frequent in previously trained mice than in naive mice (Figure S1G). Together with the verification of the imaging site (Figure S1H), these controls indicate that the learned association supports transfer across cue timings and sensory directions.

Two versions of the task were used in this study. In the conventional delayed version, water delivery required a lick within the response window that followed the delay; mice previously trained with an auditory cue outperformed mice learning the light–water task for the first time, demonstrating a transfer advantage under conditions comparable to those of earlier studies. Because many mice trained in this version plateaued below a 100% hit rate, calcium imaging was performed with an undelayed version, in which water was delivered 1s after cue onset on every trial regardless of licking. Hit and miss trials then shared the same cue and water schedule, allowing calcium signals to be aligned to water delivery and compared across trials that differed in licking. Because all imaged mice reached 100%, they shared a common endpoint that limited the influence of plateau height on estimates of learning speed.

# 2. The learned ensemble is reactivated after 12h, but not after 7d

To identify which neurons are associated with the transfer advantage, we injected AAV2/9-hSyn-GCaMP6f-WPRE into the primary motor cortex (MOp) and used two-photon calcium imaging to record neural activity while mice performed all phases of the undelayed task (Figure 1A(iv)). The imaging site fell within the tongue representation of MOp delineated by microstimulation and projection mapping (Figure S1H). Two representative neurons, followed across all four phases, illustrate this: a tone response appeared once the tone predicted water, and the same neurons responded again when the light cue was presented for the first time (Figure 1D). We defined a neuron as learned-active if its response 1s after cue onset in the last audio–water block exceeded its pre-cue baseline by more than 3SD, and asked whether that response reappeared in the transfer block.

Learned-active neurons formed a small subset of the imaged population in both cohorts (Figure 1E). Comparing the learned-active and transfer-active populations showed that roughly one in seven learned-active neurons was reactivated after 12h, but only about one in sixty after 7d (Figure 1F).

The reactivation was functionally relevant. Averaged across the learned ensemble, the response evoked by the light cue in the transfer block was clear in the 12h cohort and much weaker after 7d (Figures 1G and 1H), and within the 12h cohort it was larger on hit than on miss trials (Figure 1G). Quantified as a reactivation rate — the probability that a learned-active neuron responded again 1s after cue onset in the transfer block — reactivation was higher on hit than on miss trials (Figure 1I), and higher 12h than 7d after the first task (Figure 1J). Reactivation rate and behavior were linked across animals: mice whose learned ensemble was reactivated more strongly also performed better over the whole transfer block (Figure 1K). Figure 1L summarizes the logic of these experiments: the same population code is re-expressed when the transfer task follows the first within 12h, and this re-expression fades over days.

Together, these experiments establish the two observations that the rest of the study has to explain: a behavioral benefit that decays with the interval between tasks, and a cellular correlate — reactivation of the learned ensemble — that decays in parallel and covaries with the behavior of individual animals.

# 3. Learning establishes a cued population code that the transfer cue reads out through reactivated neurons

To test whether the transfer task reuses the population representation established by the first task, we trained logistic classifiers with least absolute shrinkage and selection operator (LASSO) regularization on learned audio–water and naive audio-only trials (see Figure 2A and Methods). Each trial contributed two population vectors, one averaged over the 1.5s before cue onset (base class) and one over the 1.5s after cue onset (cued class). For within-block testing, we used five-fold cross-validation and kept both vectors from each trial in the same fold. For transfer testing, we fitted each classifier to all trials in its training block and applied it to the light–water transfer block.

In held-out learned audio–water trials, the probability of the cued class, P(cued), was about 0.2 before cue onset and rose after cue onset (Figure 2B, left). A low P(cued) before cue onset is expected because the population activity at that time belongs to the base class. The subsequent rise indicates that the decoder could distinguish the learned cue response from the preceding baseline. The increase in P(cued) from 1s before to 1s after cue onset was larger for the decoder trained on learned trials than for the decoder trained on naive audio-only trials (Figure 2C).

The decoder trained on learned audio–water trials showed a post-cue rise in P(cued) in the 12h light–water transfer block (Figure 2B, middle). The increase from 1s before to 1s after cue onset was larger for this decoder than for the audio-only decoder (Figure 2C). After 7d, the post-cue increase in P(cued) did not significantly exceed the shuffled baseline for either decoder (Figure 2B, right). These results support reuse of part of the learned population representation during cross-modal transfer, with substantially weaker cross-cue readout after the longer interval.

We examined weights from classifiers fitted separately to learned audio–water trials (see Methods). Negative weights defined base-preferring neurons and positive weights defined cue-preferring neurons. In the 12h cohort, cue-preferring neurons had larger mean absolute weights than base-preferring neurons (Figure 2D). Nearly all learned-active neurons in both cohorts had positive weights, including every neuron reactivated by the light cue (Figure 2E). In the 7d cohort, the learned-active weight distribution shifted toward the base-preferring side, and a smaller fraction of learned-active neurons was reactivated (Figure 2E). These results suggest that a subset of neurons recruited during audio–water learning may contribute to the cross-modal readout when reactivated by the light cue.

Cross-cue readout and ensemble reactivation were stronger after the shorter interval, and the reactivated neurons had weights favoring the cued class. This may suggest that reactivation of the learned ensemble helps the transfer cue engage the population representation established during the first task (Figure 2F).

# 4. Trial-to-trial divergence links reactivation and early performance

After the shorter interval, the light cue reactivated part of the learned audio–water ensemble (Figure 1F), and the decoder trained on learned auditory trials assigned a higher P(cued) after light onset (Figure 2B, middle). Reactivation rate is defined relative to the ensemble active during a previously learned task. Because naive mice began with light–water training, comparing their responses with those of transfer mice required a population measure that could be calculated in the first light–water block of either group.

Shared trial-to-trial fluctuations in cortical populations often decline after stimulus onset (Churchland et al., 2010), and low-dimensional cortical population trajectories become more reproducible across trials with motor learning (Makino et al., 2017). We therefore measured trial-to-trial divergence, which quantifies the spread of single-trial population responses relative to the magnitude of the mean response vector (see Methods). For the same mean population response, lower trial-to-trial variability corresponds to lower divergence (Figure 3A).

We first asked whether reactivation accompanied a more repeatable response to the transfer cue. In the first light–water transfer block, reactivation rate and divergence were negatively correlated across mice (Figure 3C). We then used divergence to compare the repeatability of light-evoked population responses in naive and transfer mice.

In vivo imaging of immediate early gene expression has revealed layer-specific memory traces in the neocortex (Xie et al., 2014). To examine how response repeatability varied by layer, we measured divergence separately in layers 2/3 and 5, alternating between imaging planes 250 µm apart (Figure 3B). Divergence was lower in the learned audio–water block than in the initial audio-only block in both layers (Figure 3E, top). This learning-related decrease supports the use of divergence to quantify the trial-to-trial stability of population responses.

Although all three cohorts were performing the light–water task for the first time, layer 2/3 divergence in the first block was lower in the 12h transfer cohort than in both naive mice (Figure 3E, bottom) and the 7d transfer cohort (Figure 3F). The corresponding comparisons in layer 5 showed no significant differences (Figures 3E and 3F). The 12h cohort also showed stronger reactivation of the learned ensemble than the 7d cohort (Figure 1J). This pattern suggests that recent auditory learning can support more reproducible cortical population responses to a new visual cue signaling the same outcome.

To assess the contribution of learned-active neurons to this population measure, we recalculated divergence on the same light–water trials in the 12h cohort after excluding these neurons from the analysis. Divergence increased (Figure 3D). The observed increases exceeded those obtained by randomly excluding the same number of neurons per mouse, suggesting that learned-active neurons contributed to more consistent population responses across transfer trials.

Mice with higher reactivation rates also had higher hit rates in the first transfer block (Figure 1K). Lower divergence accompanied higher hit rates across blocks of both initial light–water learning and light–water transfer in the 12h cohort, analyzed separately (Figure 3G). The same inverse relationship was observed across blocks of audio–water learning (Figure S4C). Thus, the association between lower trial-to-trial divergence and better performance was present in both initial cue learning and cross-modal transfer, supporting divergence as a reproducible population-level correlate of cue-guided learning.

# 5. Layer 5 response heterogeneity correlates with learning speed

We next asked whether a population-level measure derived from calcium imaging varied with the behavioral transfer advantage. Compared with naive mice learning the light–water task directly, mice transferred after 12h learned faster and required fewer blocks to reach a 50% hit rate, whereas transfer after 7d conferred no significant advantage (Figure 1B). Previous work has suggested that differences in how individual neurons respond to the same cue may be related to learning speed.

Divergence measures how repeatable the population response is from trial to trial. It says nothing about how that response is distributed among cells: two populations can be equally reproducible while in one all cells are driven by a similar amount and in the other a small subset is driven far more strongly. We therefore measured response heterogeneity (RH), a statistic defined across cells rather than across trials: the standard deviation, across the imaged cells of a layer, of the response at 1s after cue onset (Figures 4A and 4B). RH describes the shape of the response distribution rather than its size; a block in which every cell responds by a similar amount has RH near zero.

RH was positively correlated with learning speed in both MOp2/3 and MOp5 (Figure 4C), indicating that RH can capture differences in how quickly mice learned the light–water task.

We next compared RH during light–water learning in mice learning the task for the first time and mice transferred after 12h. RH was higher in the transfer group than in the naive group, although the difference reached significance only in layer 5 (Figure 4D, top). This pattern suggests that differences among layer 5 responses may play a greater role in the increase in learning speed after transfer. RH was also lower in the 7d transfer group than in the 12h group, although this difference was not significant (Figure 4D, bottom), consistent with the absence of a significant difference in learning speed between these cohorts.

These observations raised a mechanistic question: how does learning generate differences in the responses of individual neurons? Following an experimental–computational strategy that compared recurrent-network activity with neural population recordings during motor adaptation (Feulner et al., 2025), we used a recurrent network to examine how learning could reshape synaptic connectivity and generate response heterogeneity.

# 6. Prior learning reshapes connectivity and speeds transfer in a recurrent network
We built a sparse, two-layer recurrent network with about 2% initial effective connectivity to ask whether synaptic changes induced by prior learning could account for both effects (Figure 4E). We designed the network architecture and training procedure to mirror the training protocol used in the animal experiments. We based the model's synaptic weight update rules on three-factor learning theory (Frémaux & Gerstner, 2016; Gerstner et al., 2018) (see Figure S2 and Methods).

Learning Cue A reshaped the distribution of connection weights, with many weights reaching the upper bound in all four connection classes (Figure 4F). The standard deviation of the weights increased significantly in three classes: E→E, E→I and I→E (Figure 4H, upper). During Cue B learning, pretrained networks had higher RH in layer 5 excitatory units than naive networks, with lower RH in the other cell populations (Figure 4H, lower). This suggests that a broader distribution of synaptic strengths could contribute to the higher layer 5 RH observed in mice. The Cue B learning curves indicated higher learning speed in pretrained networks, reproducing the behavioral transfer advantage seen in mice (Figure 4I). After pretraining, Cue B activated more layer 5 units and elicited stronger responses over the first two recurrent iterations (Figure 4G). Stronger inhibition of other units could further widen the spread of layer 5 responses.

Pretraining strengthened inhibition from layer 2/3 units responsive to both cues onto layer 5 excitatory readout units assigned low target activity, which responded less to Cue B (Figures S3A and S3B). During early Cue B training, pretrained networks had pre-cue reverse updates on fewer trials and showed larger net gains in Cue B input weights to the readout (Figures S3C and S3D). Selective inhibition may increase learning speed during transfer by reducing the interference of stochastic background input and preserving cue-specific weight gains (Figure S3E).

The simulations suggest that a broader distribution of synaptic weights after Cue A pretraining contributes to greater response heterogeneity in layer 5. This differentiation could reduce interference and allow the network to follow a more direct trajectory toward the state reached after learning Cue B (Figure 4J).

# 7. Inhibition of the learned audio–water ensemble impairs early light–water performance

To test whether the learned audio–water ensemble contributes to early light–water performance, we used activity-dependent tagging and chemogenetic inhibition. After cFos-CreER mice reached criterion on the audio–water task, we used cFos-TRAP to tag MOp neurons active during subsequent audio–water sessions. The tagged neurons expressed hM4D(Gi)-mCherry and were inhibited with clozapine N-oxide (CNO) during light–water training. Control mice received tamoxifen in the home cage, so that no learning-related ensemble was tagged. They received the same CNO treatment (Figure 5A).

Inhibiting the tagged ensemble impaired light–water performance. Hit rates were lower across the light–water task in mice with a silenced MOp ensemble than in controls with the same audio–water history (Figure 5B). Inhibited mice also required more blocks to reach a 50% hit rate (Figure 5C). Because the manipulation was restricted to the cells that had been active during the first task, these experiments link the behavioral benefit to the reactivation of that specific population rather than to a general effect of prior training.

# 8. Thalamic inhibition reduces layer 5 RH and learning speed

We next examined whether perturbing an upstream input to MOp reduced learning speed and whether this reduction was accompanied by lower RH.The posterior thalamus participates in cortico-thalamo-cortical circuits involving motor cortex (Shepherd and Yamawaki, 2021). In rats, inactivation of the posterior thalamic nucleus (PO) attenuated early whisker-evoked field potentials in motor cortex (Casas-Torremocha et al., 2017). The reciprocal projections between PO and MOp (Figure S4D) made the posterior thalamus around PO a candidate for modulating cortical responses during transfer.

We injected AAV2/9-hSyn-hM4D(Gi)-mCherry-WPRE bilaterally into a region of the posterior thalamus centered on PO. We administered CNO before light–water transfer blocks to inhibit this region and recorded MOp calcium activity in a subset of mice during training (Figure 5D). Thalamus-inhibited mice showed poorer light–water performance than controls across training (Figure 5E). They also had lower learning speed and required more blocks to reach a 50% hit rate (Figure 5F).

The reduction in learning speed after thalamic inhibition was accompanied by lower RH in layer 5, with no significant RH difference in layer 2/3 (Figure 5G).In the earlier comparison with the 12h transfer cohort, naive mice likewise showed significantly lower RH only in layer 5 (Figure 4D, upper). Together, these findings point to MOp layer 5 as a candidate site through which prior experience may increase learning speed during transfer.

To model the slower learning observed after thalamic inhibition, we halved the teaching signal during Cue B training (Figure 5H). Networks receiving the reduced teaching signal had similar first-block hit rates to control networks but learned Cue B more slowly (Figure 5I). The reduction in RH was evident in both excitatory and inhibitory units in layer 5. Neither population in layer 2/3 showed a significant difference (Figure 5J). This layer-specific pattern was consistent with the reduction in layer 5 RH observed after thalamic inhibition in mice (Figure 5G).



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
