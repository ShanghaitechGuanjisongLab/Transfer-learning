**Methods**

# KEY RESOURCES TABLE

| REAGENT or RESOURCE | SOURCE | IDENTIFIER |
| --- | --- | --- |
| **Bacterial and virus strains** | | |
| AAV2/9-hSyn-GCaMP6f-WPRE | OBiO Technology, Shanghai | Not reported |
| AAV2/9-hSyn-DIO-hM4D(Gi)-mCherry-WPRE | OBiO Technology, Shanghai | Not reported |
| AAV2/9-hSyn-hM4D(Gi)-mCherry-WPRE | OBiO Technology, Shanghai | Not reported |
| **Experimental models: Organisms/strains** | | |
| Mouse: C57BL/6J | Shanghai Jihui | Not reported |
| Mouse: Fos-CreER | Gift from a collaborating laboratory | Not reported |
| **Chemicals, peptides, and recombinant proteins** | | |
| Isoflurane | RWD Life Science | Not reported |
| Clozapine-N-oxide (CNO) | Macklin | Not reported |
| Tamoxifen in corn oil (20 mg/mL) | Beyotime | Not reported |
| Dulbecco's phosphate-buffered saline (D-PBS), calcium- and magnesium-free | Coolaber | Not reported |
| 2,2,2-Tribromoethanol | Bide Pharmatech | Not reported |
| Paraformaldehyde | Adamas Life | Not reported |
| Sucrose | Jizhi Biotechnology (吉至生物) | Not reported |
| Antifade mounting medium containing DAPI | Meilunbio | Not reported |
| **Software and algorithms** | | |
| MATLAB | MathWorks | Not reported |
| Fiji (ImageJ) | Fiji project | [Fiji](https://fiji.sc/) |
| FluoView microscope control software | Olympus | 31S-SW |
| OlyVIA slide viewing software | Olympus | Not reported |
| Arduino IDE | Arduino | Not reported |
| MATLAB code for imaging analysis, behavioural analysis and network simulations | This study | [Transfer-learning repository](https://github.com/ShanghaitechGuanjisongLab/Transfer-learning) |
| **Other** | | |
| Arduino Due microcontroller board | Arduino | A000062 |
| Momentary Capacitive Touch Sensor Breakout | Adafruit | Not reported |
| Lick spout (straight gavage needle) | Servicebio | No. 12, 65 mm |
| Peristaltic water pump | Yuse (昱瑟) | Not reported |
| Active piezoelectric buzzer | RunesKee | Model: 1407 |
| Blue light-emitting diode | Dayun (达运) | Not reported |
| Isoflurane anaesthesia system | RWD Life Science | Not reported |
| Stereotaxic injection system | RWD Life Science | Not reported |
| Two-photon laser-scanning microscope | Olympus | Not reported |
| Circular cranial-window coverslip | World Precision Instruments | Diameter: 5 mm |
| Dental acrylic (denture base polymer) | Maishang (脉尚) | Not reported |
| Tissue-Tek O.C.T. Compound | Tissue-Tek | Not reported |
| Positively charged microscope slides | Beyotime | Not reported |
| Cryostat | Thermo Fisher Scientific | Model: NX50 |
| Slide scanner | Olympus | Model: VS120-S6-W |

# Animals

Male and female C57BL/6J mice were obtained from Shanghai Jihui and housed in a specific pathogen-free facility. Mice in the behavioural comparison of auditory and visual learning were 3–6 months old, with equal numbers of males and females across that cohort. For this comparison, mice were assigned at random to auditory-first or visual-first training. Activity-dependent tagging experiments used Fos-CreER mice. Animal care and procedures followed ShanghaiTech University guidelines for laboratory animal welfare.

# Cue-guided licking and cross-modal transfer

Head-fixed mice licked a metal spout in response to an auditory or visual cue. An Arduino Due controlled cue presentation and the water pump and recorded contacts with the spout through a capacitive sensor. In the undelayed task, a trial began with a randomly selected 5–10 s period during which the mouse had to withhold licking. A lick restarted this interval. A 200㎳ tone (3㎑, 85㏈) or blue LED flash then signalled the start of a 1 s response window. A trial with at least one lick in the window was scored as a hit. All other trials were scored as misses. The pump delivered 15㎕ of water at the end of the window on both hit and miss trials. A fixed 20s interval preceded the next trial.

Water restriction began 36h before initial training. Mice were first familiarised with the spout and water delivery. Each undelayed training block comprised 30 trials with the same cue. Mice trained at 12h intervals until they licked within the response window on all 30 trials of a block. For audio-to-light transfer, mice first learned the auditory task and then learned the visual task under the same response and reward rules. Naive controls learned the visual task as their first association. In the reverse-transfer cohort, mice learned the visual task first and began auditory training 12h after reaching criterion. Some imaging blocks before training contained unrewarded cue-only probes. These provided the naive auditory responses used in the neural analyses.

The 12h cohort began visual training 12h after auditory criterion. The nominal 7d cohort had access to water during the break and resumed water restriction before visual training. A separate behavioural cohort performed a delayed task. An 1s cue was followed by a 0.5s delay, and water delivery required a lick during the ensuing 1s window (1.5–2.5s from cue onset). Timing comparisons used visual training after auditory criterion. The calcium imaging analyses used the undelayed task, in which hit and miss trials shared the same cue and water times.

# Two-photon calcium imaging and registration

We recorded from the tongue representation of right primary motor cortex (MOp) in awake, head-fixed mice. Neurons expressed GCaMP6f under the human synapsin promoter (AAV2/9, OBiO Technology, Shanghai). Cranial-window surgery was performed under isoflurane anaesthesia. The MOp site was centred 1.113㎜ anterior to bregma and 1.496㎜ right of the midline. The anteroposterior coordinate was scaled by the ratio of each mouse’s bregma–lambda distance to the 3.8㎜ reference distance. A 5㎜ glass coverslip sealed the window and a head plate was secured with dental acrylic. Mice recovered for at least three weeks before imaging.

An Olympus two-photon microscope under FluoView control recorded GCaMP6f fluorescence with 920㎚ excitation in resonant scanning mode. Axial objective oscillation alternated the focal plane between layers 2/3 and 5 (L2/3 and L5) during behaviour. The acquisition rate was 8 Hz. The lick sensor and Arduino cue command were recorded on separate acquisition channels to align calcium traces to behaviour. A galvanometer-scanned reference image acquired before training provided a common field of view across days.

Within each recording, custom MATLAB software estimated translational offsets by pairwise normalised cross-correlation in groups of 26 frames. After alignment, each group was averaged. The procedure was repeated on the group averages, and the offsets accumulated across levels were applied to the original frames. For registration across recordings, corresponding landmarks were marked in Fiji ImageJ on the reference and block images and used to estimate a two-dimensional geometric transformation in MATLAB. Somatic regions of interest were outlined manually on registered images. From each soma’s mean fluorescence we subtracted the mean fluorescence of a surrounding 30-pixel-wide annulus after excluding pixels belonging to other somata. Cross-block analyses matched regions by cell identity within each mouse.

# Chemogenetic inhibition and histology

To identify and inhibit neurons recruited during the learned auditory task, we used Fos-CreER mice expressing the Cre-dependent inhibitory receptor hM4D(Gi) fused to mCherry in bilateral MOp. After auditory criterion, the experimental group continued auditory training at 12h intervals during the tamoxifen tagging period. Controls were tagged in the home cage. Visual transfer began eight days after the first tamoxifen administration. Clozapine N-oxide (CNO, Macklin) was given intraperitoneally at approximately 1.8 ㎍/g body weight, 1h before transfer training. The behavioural comparison included three task-tagged mice and nine controls.

For regional inhibition, hM4D(Gi)–mCherry was expressed bilaterally in the posterior thalamus, centred on the posterior complex (PO). CNO was given 1h before each visual transfer block. We compared 12 mice in the thalamic-inhibition cohort with 22 mice in the standard 12 h transfer cohort for behaviour. MOp calcium activity was recorded in the imaging subset.

For histological verification, mice were deeply anaesthetised and perfused transcardially with phosphate-buffered saline followed by 4% paraformaldehyde. Brains were postfixed overnight at 4 °C, cryoprotected in 30% sucrose, embedded in optimal cutting temperature compound and sectioned at 50㎛. Sections were mounted with DAPI-containing antifade medium. Reporter expression and its anatomical extent were assessed on an Olympus VS120-S6 slide scanner using OlyVIA.

# Behavioural measures

Hit rate was the fraction of scored trials in which the mouse licked within the response window. Initial performance was the hit rate in the first block of the new task. The main visual learning curves pooled imaging and behaviour-only mice in the naive and 12 h groups and included 31 naive, 22 short-interval and six long-interval mice. To estimate the number of blocks required to reach a 50% hit rate, we interpolated linearly between the first block at or above 50% and the immediately preceding block. We assigned a value of one to mice already at criterion in block 1 and a value one greater than the last observed block to mice that stayed below criterion. For the first-block lick rasters, cue-aligned lick-sensor signals were averaged across mice at each trial number and displayed for both groups on a common 0–1 scale.

For the individual learning curves in Figs. 1C, 4C, 5F and Supplementary Fig. 1B,D, we fitted a binomial logistic regression to each mouse’s ordered hit and miss trials. For trial j in chronological order, the implemented predictor was $xⱼ = \frac{j − 1 + iⱼ}{m}$, where iⱼ is its recorded within-block trial index and m is the median number of eligible trials per block for that mouse. Learning speed was the coefficient k in logit P(hit) = α + kxⱼ, expressed on this block-scaled axis. Each mouse contributed one slope. We excluded mice whose misses all preceded their first hit, which yields complete separation. For the group curves in Fig. 1B, we calculated the mean and standard error of the mean (SEM) over mice contributing to each block and fitted a sigmoid by least squares to the observed mouse-by-block hit rates for blocks 1–7.

For the correlations with first-transfer-block reactivation and divergence in Supplementary Fig. 4A,B, learning speed was estimated with the same trial-order binomial logistic regression described above. Reactivation was analysed separately in MOp2/3 and MOp5 in Supplementary Fig. 4A; divergence was pooled across layers in Supplementary Fig. 4B.

# Cortical responses and ensemble reactivation

For the ensemble analyses, fluorescence was aligned to cue onset and represented by 48 samples spanning the 3s before and after the cue. For each cell and trial, we subtracted the mean of the first 24 samples and divided by their sample standard deviation. For activity classification, we took the median of these standardised traces across trials in the specified condition. A neuron was classified as active when its response at the sample nearest 1 s after cue onset exceeded the mean of its own pre-cue median trace by more than three pre-cue standard deviations. For the undelayed task this time point coincided with scheduled water delivery.

We identified the learned ensemble in the learned auditory block and assessed the same cells in the first visual transfer block. Within each mouse, the reactivation rate was the number of neurons active in both conditions divided by the number of learned-active neurons available in the comparison. Hit and miss trials were also evaluated separately against the same learned ensemble. Across-layer estimates pooled the cell counts before division. For the heat maps, learned-active cells common to the displayed conditions were ordered by the time of their peak response in the learned auditory condition, using peak amplitude to break ties.

# Trial-to-trial divergence and response heterogeneity

To measure how reproducibly an ensemble responded to the cue, we formed a cell-by-trial matrix from the responses at 1 s. For cell i, let x̄ᵢ and sᵢ² denote the mean and sample variance over trials within the block. Relative divergence was

$$
D = \sqrt{\frac{∑ᵢ sᵢ²}{∑ᵢ x̄ᵢ²}}.
$$

For the divergence analyses in Fig. 3C–G and Supplementary Fig. 4C, x was the baseline-standardised response at 1 s. The layer comparisons in Fig. 3C,D used cells with finite responses at 1 s on every selected trial. In the cell-removal analysis, we identified learned-active cells by applying the three-standard-deviation threshold to the trial-mean learned auditory trace. We calculated divergence on identical visual trials before and after removing these cells. The two values were paired within mouse and layer.

For Fig. 3E, we analysed the available imaging blocks in the 12h transfer cohort from the first light-water transfer block through the block at criterion. For Fig. 3E and Supplementary Fig. 4C, we pooled all eligible blocks within each analysis and tested the association between hit rate and divergence using two-sided Spearman rank correlation tests. We fitted ordinary least-squares regressions of divergence on hit rate, expressed as a proportion, and plotted the fitted mean and its pointwise 95% confidence interval over the observed hit-rate range. Both analyses treated blocks as independent observations.

Response heterogeneity (RH) quantified dispersion across cells within a mouse and layer. For Fig. 4C,D, we used all available visual training blocks preceding the first block with a 100% hit rate, or all available blocks if the mouse never reached criterion. For each cell, we pooled its available trials from these blocks and took the median response at 1 s. We calculated RH as the sample standard deviation across all cells with a finite median between −1 and +1. We correlated each mouse’s layer-specific RH with its learning slope in the 12 h cohort (Fig. 4C) and compared RH across all three cohorts (Fig. 4D). For the thalamic comparison (Fig. 5G), we first took each cell’s median within each eligible block and then averaged those medians across blocks before applying the same response range and calculating RH.

# Cue-state decoding

For each mouse we fitted two logistic classifiers with least absolute shrinkage and selection operator (LASSO) regularisation. One used naive audio-only trials and the other used learned audio–water trials. To compare training histories, we used cells identified in all three conditions (audio-only, learned auditory and visual transfer) and applied both decoders to the same visual transfer trials. Each trial contributed two population vectors. For each cell, we averaged its activity over −1.5 ≤ t < 0 for the pre-cue class and over 0 ≤ t ≤ 1.5 for the post-cue class, where t is time in seconds relative to cue onset.

We used an L1 penalty of $$λ = \frac{1}{50\sqrt{2n}}$$, where n is the number of trials in the training context. For within-context testing, we randomly assigned whole trials to five folds, keeping the two vectors from each trial together. For each fold and cell, we calculated the mean and standard deviation across the pooled pre-cue and post-cue features from training trials. We used these values to standardise both training and held-out features. For cross-context testing, we fitted the classifier to all trials in the training context and applied its coefficients, intercept and training standardisation to the test trials. We read out the classifier at each recorded sample within ±1.5 s of cue onset. Each input averaged the centre sample and up to two samples on either side (approximately 250 ms per side), using only samples within the readout window. We averaged the predicted probability of the post-cue state, P(cued), across trials within mouse and then across mice. The learned auditory test pooled the 12 h and 7 d cohorts (15 mice). The visual transfer tests used nine and six mice, respectively.

For Fig. 2B, the test statistic was the mean P(cued) over 0 ≤ t ≤ 1 minus the mean over −1 ≤ t < 0, with t in seconds. We shuffled training labels 200 times per mouse and refitted the decoder for each shuffle. To obtain the group null, we independently sampled one shuffled statistic per mouse and averaged across mice for each of 10⁶ draws. We calculated an upper-tail probability with a plus-one correction and applied Holm’s procedure across all eight training-by-test combinations, including the audio-only test condition. For Fig. 2C, we linearly interpolated P(cued) at −1 and +1 s and calculated the difference (post-cue minus pre-cue) for each mouse. We compared the two training histories within mouse using two-sided exact Wilcoxon signed-rank tests, with Holm correction across the learned auditory and 12 h visual test sets.

For Figs. 2D,E, we fitted separate classifiers to all eligible learned auditory trials using cells identified in both the learned and transfer blocks. We extended each end of the nominal 1 s pre-cue and post-cue windows by 250 ms and averaged each cell’s activity over −1.25 ≤ t ≤ 0.25 and −0.25 ≤ t ≤ 1.25, respectively. Positive coefficients favoured the cued class and negative coefficients favoured the pre-cue class. We plotted absolute coefficient distributions and paired the mean absolute coefficients of the two sign groups within mouse. For learned-active cells, we matched the signed coefficient to the cell’s reactivation status at 1 s after cue onset in the transfer block and normalised the histogram by the total number of learned-active decoder cells in that interval cohort.

# Recurrent network and training

The recurrent neural network comprised two model layers corresponding to cortical L2/3 and L5. Each contained 64 excitatory and 16 inhibitory units. We initialised synaptic strengths from a triangular distribution with lower bound and mode −5 and upper bound 0.7. Only positive values contributed to activity propagation, giving approximately 2% effective connectivity at initialisation. The sign of a synaptic input depended on its presynaptic cell type. Plasticity could move a stored weight across zero, adding or removing a functional connection. Recurrent excitatory self-connections were excluded.

Cue A activated 13 excitatory and three inhibitory L2/3 units. Cue B activated six excitatory and two inhibitory units. Four excitatory and one inhibitory unit received both cues. The L5 behavioural readout contained 32 excitatory and eight inhibitory units. Its binary target pattern labelled 16 randomly selected excitatory units and four randomly selected inhibitory units as 1 (high target activity) and the remaining 20 units as 0 (low target activity). On each cue iteration, the decision variable was the mean activity of the 1-labelled group minus that of the 0-labelled group, divided by the response scale. A trial was scored as a hit if this variable reached 0.6 on any of five recurrent iterations.

Each trial began with a noise-only input. The network evaluated this input for up to 20 recurrent iterations. If the noise drove the readout to threshold, the model reversed the sign of the learning rate, updated the synapses and drew a fresh noise pattern. Once the readout stayed below threshold, the resulting state was carried into the cue period. One teaching event occurred at the first cue-evoked threshold crossing, or after the fifth iteration on a miss. The teaching event set a target pattern in the L5 readout. In the simulated thalamic-inhibition condition, its amplitude during Cue B learning was 0.5 times the control amplitude. Cue A pretraining used the full teaching signal.

For each cell, the activity summary used for plasticity was $u = \max_{1 ≤ t ≤ T}(0.8^{T−t}a_t)$, where aₜ is activity at iteration t and T is the update time. The presynaptic trace retained the activity before teaching, and the postsynaptic trace incorporated the teaching event. For an excitatory synapse the update was $Δw_E = ηu_{\mathrm{pre}}(u_{\mathrm{post}} − 0.3)$. For an inhibitory projection to an excitatory unit it was $Δw_I = ηu_{\mathrm{post}}(u_{\mathrm{pre}} − u_{\mathrm{post}})$. The learning rate was 0.06 for cue learning and −0.06 for noise-triggered reverse learning. Stored weights were bounded between −5 and 0.7.

We simulated 50 networks per condition. Naive networks began with Cue B. Transfer and thalamic-inhibition networks first trained on Cue A to a block with 100% hits. Formal Cue B training comprised up to eight blocks of 30 trials.

# Network measurements

Before Cue B training, we grouped positive synaptic weights by presynaptic and postsynaptic type (E→E, E→I, I→E and I→I, where E and I denote excitatory and inhibitory units) and calculated the sample standard deviation within each class for each network. We used all stored weights, including negative values, to construct the histograms at initialisation and during pretraining. For the first-block heat maps, we took the median raw L5 excitatory response over trials at the two displayed time points (iterations 0 and 1) and sorted cells within each condition by their integrated response. For model RH, each cell’s response on a trial was its weighted mean activity over five cue iterations minus its activity at the start of the cue period. The relative iteration weights were 0.8⁴, 0.8³, 0.8², 0.8 and 1, normalised to sum to one. We averaged each cell’s responses over trials within each block and then across the eight blocks. If a network reached a 100% hit rate before block eight, training stopped after the first such block, and we used each cell’s mean response from that block for all remaining blocks in the average. We calculated the sample standard deviation across cells with values in [−1, 1] separately for each layer and cell type.

For the connection-specific analysis in Supplementary Fig. 3, each network contributed a mean inhibitory weight from L2/3 inhibitory units responsive to both cues to L5 excitatory units outside the behavioural readout, together with the mean cue-evoked activity of this L5 population in the first Cue B block. For each of the first three Cue B blocks, we counted the fraction of trials that triggered at least one noise-driven reverse update and calculated the net change in effective weight from Cue B-responsive L2/3 excitatory units to L5 readout units. Absent connections contributed zero to these pathway means. Networks contributed through their first perfect block. We fitted group sigmoid curves to simulated block hit rates by least squares with the upper asymptote fixed at one. For comparisons of fitted slopes, we permuted whole network trajectories between the two conditions 10,000 times and refitted the curves on each permutation.

# Statistical analysis and software

Behavioural and imaging data were analysed in MATLAB (MathWorks). Biological group comparisons used the mouse as the experimental unit. The corresponding unit for model comparisons was one independently initialised network. Group means are shown with SEM unless specified. Sample sizes refer to the mice or networks contributing to each analysis. Cell and trial counts describe the observations used to compute those estimates.

We compared independent groups using Wilcoxon rank-sum tests and paired measurements using Wilcoxon signed-rank tests. The paired reactivation comparison in Fig. 1I used a right-tailed test for greater reactivation on hit trials. The paired decoder comparisons were two-sided. For layer-by-stage or layer-by-cohort comparisons in Figs. 3C and 4D, we used two-way analysis of variance (ANOVA) followed by Tukey–Kramer comparisons within layer. The pathway comparisons in Supplementary Fig. 3A,B used one-way ANOVA with Tukey–Kramer comparisons. For the three-cohort learning curves (Fig. 1B), each pair of cohorts was tested across blocks 1–7 using a two-way ANOVA with group, block and their interaction. For the cortical and thalamic inhibition learning curves and the simulated learning curves, we tested the group effect with block and group as fixed effects and a random intercept for mouse or network over the first seven blocks. The delayed-versus-undelayed comparison used the first six blocks. Spearman correlations used blocks as observations for Figs. 3E and S4C and mice as observations for mouse-level associations. The significance threshold was 0.05. The figure-specific analysis and simulation scripts are maintained in the [Transfer-learning repository](https://github.com/ShanghaitechGuanjisongLab/Transfer-learning).
