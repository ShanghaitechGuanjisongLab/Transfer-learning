Engram-based cross-modal transfer depends on temporal continuity
# Introduction

Transfer of learning describes the influence of previously acquired knowledge and skills on the acquisition of new ones (Thorndike and Woodworth, 1901). Prior frameworks have characterized transfer mainly at the behavioral and psychological levels (Perkins and Salomon, 1994), and even contemporary neural evidence on transfer itself has remained largely at brain-region resolution (Rasooli et al., 2024). A cellular account has to explain not only whether the benefit of a first task carries over, but also how long it survives: transfer must be carried by something the first task leaves behind, and that substrate can be used only while it persists.

Recent work has begun to approach this question at the level of neural populations. Mice can bidirectionally generalize sensorimotor task rules between touch and vision through abstract cortical representations, and silencing experiments indicate that congruent multimodal representations in associative cortex support such cross-modal generalization (Guyoton et al., 2025). At the representational level, cross-context decoder generalization has been used to define abstract coding geometry in hippocampus and prefrontal cortex (Bernardi et al., 2020). In humans, transfer of a motor adaptation from a trained to an untrained hand re-instantiates a large-scale activity pattern closely similar to that of the initial adaptation, and this re-expression occurs in distributed higher-order transmodal cortex, particularly the default mode network, rather than within sensorimotor regions (Rezaei et al., 2025). These studies establish that shared, abstract population codes, and the re-expression of prior activity patterns, can underlie transfer, but they leave open how previously recruited cell ensembles are reused at the onset of a new task, and how population organization evolves over subsequent training days.

Two long-standing literatures provide candidate mechanisms for these processes. In the engram literature, specific sparsely distributed cell assemblies are recruited during learning, and their tagging, inhibition, and reactivation causally control memory retrieval (Tonegawa et al., 2015), a framework consolidated in current reviews of engram cells (Josselyn and Tonegawa, 2020). Engrams of temporally proximate events tend to overlap through excitability-based competition (Rashid et al., 2016), providing a cellular substrate for linking related experiences (Choucry et al., 2024). The extent to which such ensemble reuse drives transfer of a sensorimotor association to a cue of a different modality, however, has not been tested directly. If transfer depends on the reuse of such ensembles, it should inherit their time dependence: because the overlap between engrams falls off as the interval between the experiences lengthens (Rashid et al., 2016; Choucry et al., 2024), the transfer advantage should be present when the two tasks are learned close in time and should disappear when they are separated by a longer interval.

In the population-dynamics literature, behavior is generated within low-dimensional neural manifolds whose structure constrains what can be learned (Sadtler et al., 2014), and population dynamics more generally serve as the computational substrate of behavior (Vyas et al., 2020). Short-timescale learning can proceed by reassociating population activity within the existing manifold (Golub et al., 2018), and changes within a preserved population structure can likewise enable rapid learning (Perich et al., 2018), while manifold stability across months maintains consistent behavior (Gallego et al., 2020). Learning in motor cortex refines population structure at fine spatial scales rather than uniformly elevating activity (Komiyama et al., 2010), and as training proceeds the response time of individual cells becomes more consistent across trials, the variance of these response times falls and the correlation of population activity between trials rises (Peters et al., 2014); its structural counterpart is the rapid formation and selective stabilization of motor-learning synapses (Xu et al., 2009), and cross-day imaging shows that learning also amplifies sensory representations in visual cortex (Poort et al., 2015). In addition, stimulus-driven engagement of cortex is accompanied by a widespread reduction of trial-to-trial variability (Churchland et al., 2010).

If a previous task leaves behind a reusable population geometry, its most direct signature should be a more repeatable population response: the same ensemble, engaged again, should vary less from trial to trial. We therefore measured trial-to-trial divergence — the across-trial spread of the population response relative to its mean — at the onset of the new task and over the course of learning.

A key open question is whether the initial advantage at transfer onset and the later advantage in learning speed rest on the same or on dissociable cellular signatures and circuits. Computational work provides one specific hypothesis for the latter: heterogeneity in intrinsic neuronal properties makes spiking network learning faster, more stable, and more robust in temporally structured tasks (Perez-Nieves et al., 2021), and theory for learning in networks likewise predicts that a population which begins differentiated converges faster than one whose cells all move together (Saxe et al., 2014). Relatedly, a network state that carries no information about the task itself can speed or slow learning depending on whether it happens to be aligned with what the task requires (Hennig et al., 2021). If response heterogeneity plays an analogous role in vivo, it should be elevated during transfer learning and should predict the speed of subsequent improvement, ideally with an identifiable upstream modulator.

The motor thalamus is a plausible candidate, because motor learning refines thalamic influence on primary motor cortex to enable reliable execution of learned movements (Ramot et al., 2025); moreover, higher-order thalamocortical motifs are positioned to modulate cortical processing in a state-dependent manner (Halassa and Sherman, 2019), within cortico-thalamo-cortical loops whose cellular composition supports flexible top-down control (Shepherd and Yamawaki, 2021). Within the motor thalamus, the posterior nucleus is a natural candidate: it relays ascending somatosensory input to motor cortex, and inactivating it with muscimol reduces the motor-cortical response to whisker stimulation (Casas-Torremocha et al., 2017). The posterior thalamus therefore sits where sensory input, cortical state and motor output meet.

We studied auditory-to-visual transfer in head-fixed mice trained on a cued licking task. Mice first learned an audio–water association and were then, after a variable interval, trained on a light–water association in which the same lick was required for a new cue; because the two tasks shared the response but not the cue, Task B measured what had carried over across modalities before any feedback from the new contingency.

We tracked the same neurons across training days in the tongue-related region of mouse primary motor cortex (MOp). This approach builds on our laboratory's earlier in vivo imaging of immediate early gene expression, which revealed layer-specific, sparsely coded long-term memory engram cells in the mammalian neocortex (Xie et al., 2014). MOp sits on the cue-to-lick sensorimotor pathway delineated by cortical activity flow in mice (Guo et al., 2014), and targeted stimulation of motor-cortical ensembles is sufficient to drive learned movements (Chen et al., 2026). Mouse motor-cortical populations exhibit low-dimensional, monotonic preparatory dynamics well suited to state-space analysis (Inagaki et al., 2018). Its output neurons are organized into projection classes with layer-specific functions (Oswald et al., 2013), and movement-specific signaling is distributed differentially across these classes (Currie et al., 2022), enabling a layered analysis of transfer.

Combining across-day two-photon imaging in layers 2/3 and 5 with chemogenetic inhibition of tagged ensembles and of posterior thalamus, we decomposed the cross-modal transfer advantage into an initial-performance component tied to reactivation of prior ensembles, a population-level repeatability that tracked performance across learning stages and sensory modalities (trial-to-trial divergence), and a subsequent-learning component tied to layer 5 response heterogeneity under thalamic modulation. The two components were dissociable experimentally: inhibiting the tagged ensemble removed the transfer advantage without preventing the animals from learning the task, whereas inhibiting the posterior thalamus left the layer 2/3 statistic intact and instead flattened layer 5 heterogeneity and the learning speed.

A one-week pause between tasks abolished both the reuse of prior ensembles and the transfer advantage, whereas a network simulation showed that the weight variability left by prior training is expressed as layer 5 response heterogeneity, which suppresses noise-triggered reverse learning and thereby accelerates transfer. Encoding and decoding analyses further characterize how cue and choice information is carried by MOp populations during transfer (Runyan et al., 2017), and how this relates to the reuse of prior-task cells. Together, these results show that the two advantages of transfer rest on different cellular signatures and circuits — ensemble reuse, which requires that the two tasks be close in time and sets where transfer starts, and thalamus-modulated layer 5 heterogeneity, which determines how fast it proceeds — offering a cell-ensemble-level account of how prior experience shapes new learning.

# Highlights
- Cross-modal transfer requires the two tasks to be close in time
- The learned layer 2/3 ensemble is reactivated by the new cue after 12 h
- Layer 5 response heterogeneity predicts the speed of new learning
- Thalamic inhibition lowers layer 5 heterogeneity and slows learning
- Silencing the tagged ensemble removes the transfer advantage

# References cited in the Introduction

Bernardi, S., Benna, M. K., Rigotti, M., Munuera, J., Fusi, S., & Salzman, C. D. (2020). The geometry of abstraction in the hippocampus and prefrontal cortex. *Cell, 183*(4), 954-967.e21. https://doi.org/10.1016/j.cell.2020.09.031

Casas-Torremocha, D., Clascá, F., & Núñez, Á. (2017). Posterior thalamic nucleus modulation of tactile stimuli processing in rat motor and primary somatosensory cortices. *Frontiers in Neural Circuits, 11*, 69. https://doi.org/10.3389/fncir.2017.00069

Chen, Q., Wu, A., Yu, B., et al. (2026). Targeted stimulation of motor cortex ensembles drives learned movements. *Nature*. https://doi.org/10.1038/s41586-026-11174-3

Choucry, A., Nomoto, M., & Inokuchi, K. (2024). Engram mechanisms of memory linking and identity. *Nature Reviews Neuroscience, 25*(6), 375-392. https://doi.org/10.1038/s41583-024-00814-0

Churchland, M. M., Yu, B. M., Cunningham, J. P., et al. (2010). Stimulus onset quenches neural variability: A widespread cortical phenomenon. *Nature Neuroscience, 13*(3), 369-378. https://doi.org/10.1038/nn.2501

Currie, S. P., Ammer, J. J., Premchand, B., et al. (2022). Movement-specific signaling is differentially distributed across motor cortex layer 5 projection neuron classes. *Cell Reports, 39*(6), 110801. https://doi.org/10.1016/j.celrep.2022.110801

Gallego, J. A., Perich, M. G., Chowdhury, R. H., Solla, S. A., & Miller, L. E. (2020). Long-term stability of cortical population dynamics underlying consistent behavior. *Nature Neuroscience, 23*(2), 260-270. https://doi.org/10.1038/s41593-019-0555-4

Golub, M. D., Sadtler, P. T., Oby, E. R., et al. (2018). Learning by neural reassociation. *Nature Neuroscience, 21*(4), 607-616. https://doi.org/10.1038/s41593-018-0095-3

Guo, Z. V., Li, N., Huber, D., Ophir, E., Gutnisky, D., Ting, J. T., Feng, G., & Svoboda, K. (2014). Flow of cortical activity underlying a tactile decision in mice. *Neuron, 81*(1), 179-194. https://doi.org/10.1016/j.neuron.2013.10.020

Guyoton, M., Matteucci, G., Foucher, C. G., Getz, M. P., Gjorgjieva, J., & El-Boustani, S. (2025). Cortical circuits for cross-modal generalization. *Nature Communications, 16*, 4230. https://doi.org/10.1038/s41467-025-59342-9

Halassa, M. M., & Sherman, S. M. (2019). Thalamocortical circuit motifs: A general framework. *Neuron, 103*(5), 762-770. https://doi.org/10.1016/j.neuron.2019.08.005

Hennig, J. A., Oby, E. R., Losey, D. M., Batista, A. P., Yu, B. M., & Chase, S. M. (2021). Learning is shaped by abrupt changes in neural engagement. *Nature Neuroscience, 24*(5), 727-736.

Inagaki, H. K., Inagaki, M., Romani, S., & Svoboda, K. (2018). Low-dimensional and monotonic preparatory activity in mouse anterior lateral motor cortex. *Journal of Neuroscience, 38*(17), 4163-4185. https://doi.org/10.1523/JNEUROSCI.3152-17.2018

Josselyn, S. A., & Tonegawa, S. (2020). Memory engrams: Recalling the past and imagining the future. *Science, 367*(6473), eaaw4325. https://doi.org/10.1126/science.aaw4325

Komiyama, T., Sato, T. R., O'Connor, D. H., Zhang, Y.-X., Huber, D., Hooks, B. M., Gabitto, M., & Svoboda, K. (2010). Learning-related fine-scale specificity imaged in motor cortex circuits of behaving mice. *Nature, 464*(7292), 1182-1186. https://doi.org/10.1038/nature08897

Oswald, M. J., Tantirigama, M. L. S., Sonntag, I., Hughes, S. M., & Empson, R. M. (2013). Diversity of layer 5 projection neurons in the mouse motor cortex. *Frontiers in Cellular Neuroscience, 7*, 174. https://doi.org/10.3389/fncel.2013.00174

Perich, M. G., Gallego, J. A., & Miller, L. E. (2018). A neural population mechanism for rapid learning. *Neuron, 100*(4), 964-976.e5. https://doi.org/10.1016/j.neuron.2018.09.030

Perkins, D. N., & Salomon, G. (1994). Transfer of learning. In *International Encyclopedia of Education* (2nd ed., Vol. 11, pp. 6452-6457). Pergamon.

Perez-Nieves, N., Leung, V. C. H., Dragotti, P. L., & Goodman, D. F. M. (2021). Neural heterogeneity promotes robust learning. *Nature Communications, 12*, 5791. https://doi.org/10.1038/s41467-021-26022-3

Peters, A. J., Chen, S. X., & Komiyama, T. (2014). Emergence of reproducible spatiotemporal activity during motor learning. *Nature, 510*(7504), 263-267. https://doi.org/10.1038/nature13235

Poort, J., Khan, A. G., Pachitariu, M., Nemri, A., Orsolic, I., Krupic, J., Bauza, M., Sahani, M., Keller, G. B., Mrsic-Flogel, T. D., & Hofer, S. B. (2015). Learning enhances sensory and multiple non-sensory representations in primary visual cortex. *Neuron, 86*(6), 1478-1490. https://doi.org/10.1016/j.neuron.2015.05.037

Ramot, A., Taschbach, F. H., Yang, Y. C., Hu, Y., et al. (2025). Motor learning refines thalamic influence on motor cortex. *Nature, 643*(8072), 725-734. https://doi.org/10.1038/s41586-025-08962-8

Rashid, A. J., Mercaldo, V., Gao, P., Park, A. J., et al. (2016). Competition between engrams influences fear memory formation and recall. *Science, 353*(6297), 383-387. https://doi.org/10.1126/science.aaf0594

Rasooli, A., Chalavi, S., Li, H., et al. (2024). Neural correlates of transfer of learning in motor coordination tasks: Role of inhibitory and excitatory neurometabolites. *Scientific Reports, 14*, 3251. https://doi.org/10.1038/s41598-024-53901-8

Rezaei, A., Areshenkoff, C. N., Gale, D. J., De Brouwer, A. J., Nashed, J. Y., Flanagan, J. R., & Gallivan, J. P. (2025). Transfer of motor learning is associated with patterns of activity in the default mode network. *PLoS Biology, 23*(8), e3003268. https://doi.org/10.1371/journal.pbio.3003268

Runyan, C. A., Piasini, E., Panzeri, S., & Harvey, C. D. (2017). Distinct timescales of population coding across cortex. *Nature, 548*(7665), 92-96. https://doi.org/10.1038/nature23020

Sadtler, P. T., Quick, K. M., Golub, M. D., et al. (2014). Neural constraints on learning. *Nature, 512*(7515), 423-426. https://doi.org/10.1038/nature13665

Saxe, A. M., McClelland, J. L., & Ganguli, S. (2014). Exact solutions to the nonlinear dynamics of learning in deep linear neural networks. *International Conference on Learning Representations (ICLR 2014)*. arXiv:1312.6120. https://doi.org/10.48550/arXiv.1312.6120

Shepherd, G. M. G., & Yamawaki, N. (2021). Untangling the cortico-thalamo-cortical loop: Cellular pieces of a knotty circuit puzzle. *Nature Reviews Neuroscience, 22*(7), 389-406. https://doi.org/10.1038/s41583-021-00459-3

Thorndike, E. L., & Woodworth, R. S. (1901). The influence of improvement in one mental function upon the efficiency of other functions. *Psychological Review, 8*(3), 247-261. https://doi.org/10.1037/h0074012

Tonegawa, S., Liu, X., Ramirez, S., & Redondo, R. (2015). Memory engram cells have come of age. *Neuron, 87*(5), 918-931. https://doi.org/10.1016/j.neuron.2015.08.002

Vyas, S., Golub, M. D., Sussillo, D., & Shenoy, K. V. (2020). Computation through neural population dynamics. *Annual Review of Neuroscience, 43*, 249-275. https://doi.org/10.1146/annurev-neuro-092619-094115

Xie, H., Liu, Y., Zhu, Y., Ding, X., et al. (2014). In vivo imaging of immediate early gene expression reveals layer-specific memory traces in the mammalian brain. *PNAS, 111*(7), 2788-2793. https://doi.org/10.1073/pnas.1316808111

Xu, T., Yu, X., Perlik, A. J., Tobin, W. F., Zweig, J. A., Tengvall, K., & Zuo, Y. (2009). Rapid formation and selective stabilization of synapses for enduring motor memories. *Nature, 462*(7275), 915-919. https://doi.org/10.1038/nature08389

## 未引用（候选，正文位置待定）

- Brynildsen, J. K., Fotiadis, P., Szymula, K. P., Kim, J. Z., Pasqualetti, F., Graybiel, A. M., Desrochers, T. M., & Bassett, D. S. (2026). Habit learning is associated with efficiently controlled network dynamics in naive macaque monkeys. *npj Complexity, 3*(1), 4. https://doi.org/10.1038/s44260-025-00066-8 【未引用】
- Enes, P. (2020). Neural network: Breaking the symmetry. *Towards Data Science*. 【未引用；非同行评议，建议不引】
- Frémaux, N., & Gerstner, W. (2016). Neuromodulated spike-timing-dependent plasticity, and theory of three-factor learning rules. *Frontiers in Neural Circuits, 9*, 85. https://doi.org/10.3389/fncir.2015.00085 【未引用】网络模拟部分引文，三因子学习。
- Gerstner, W., Lehmann, M., Liakoni, V., Corneil, D., & Brea, J. (2018). Eligibility traces and plasticity on behavioral time scales: Experimental support of neoHebbian three-factor learning rules. *Frontiers in Neural Circuits, 12*, 53. https://doi.org/10.3389/fncir.2018.00053 【未引用】计算神经科学，网络模拟部分引文
- Guenthner, C. J., Miyamichi, K., Yang, H. H., Heller, H. C., & Luo, L. (2013). Permanent genetic access to transiently active neurons via TRAP: Targeted recombination in active populations. *Neuron, 78*(5), 773-784. https://doi.org/10.1016/j.neuron.2013.03.025 【未引用】未找到
- Harlow, H. F. (1949). The formation of learning sets. *Psychological Review, 56*(1), 51-65. https://doi.org/10.1037/h0062474 【未引用】未找到
- He, J., Zhou, C., Ma, X., Berg-Kirkpatrick, T., & Neubig, G. (2022). Towards a unified view of parameter-efficient transfer learning. arXiv:2110.04366. https://arxiv.org/abs/2110.04366 【未引用；机器学习领域，酌情】机器学习领域也有许多优化迁移学习的方法，称为参数高效的学习
- Ko, S. Y., et al. (2025). Systems consolidation reorganizes hippocampal engram circuitry. *Nature, 643*(8072), 735-743. 【未引用】engram 层面的解释：近期记忆因较强的侧向抑制而不易泛化，远期记忆接入新生神经元因而更易泛化；与本文结论（7 d 后转移消失）方向相反，留待 Discussion 讨论。
- Masse, N. Y., Grant, G. D., & Freedman, D. J. (2018). Alleviating catastrophic forgetting using context-dependent gating and synaptic stabilization. *PNAS, 115*(44), E10467-E10475. https://doi.org/10.1073/pnas.1803839115 【未引用】（没找到）
- Mocle, A. J., Ramsaran, A. I., Jacob, A. D., Rashid, A. J., Luchetti, A., Tran, L. M., Richards, B. A., Frankland, P. W., & Josselyn, S. A. (2024). Excitability mediates allocation of pre-configured ensembles to a hippocampal engram supporting contextual conditioned threat in mice. *Neuron, 112*(9), 1487-1497.e1486. https://doi.org/10.1016/j.neuron.2024.02.007 【未引用】
- Papale, A. E., & Hooks, B. M. (2018). Circuit changes in motor cortex during motor skill learning. *Neuroscience, 368*, 283-297. https://doi.org/10.1016/j.neuroscience.2017.09.010 【未引用】（找不到）
- Thorndike, E. L. (1898). Animal intelligence: An experimental study of the associative processes in animals. *The Psychological Review: Monograph Supplements, 2*(4), i-109. https://doi.org/10.1037/h0092987 【未引用】【迁移学习实验起点】
- Wiltgen, B. J., & Silva, A. J. (2007). Memory for context becomes less specific with time. *Learning & Memory, 14*(4), 313-317. https://doi.org/10.1101/lm.430907 【未引用】场景恐惧学习的研究显示，（左）动物在Novel场景中的Freeze水平会随时间提高。