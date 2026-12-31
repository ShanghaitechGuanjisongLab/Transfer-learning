**Methods**

# KEY RESOURCES TABLE

| REAGENT or RESOURCE | SOURCE | IDENTIFIER |
| --- | --- | --- |
| **Bacterial and virus strains** | | |
| AAV2/9-hSyn-GCaMP6f-WPRE | OBiO Technology, Shanghai | N/A |
| AAV2/9-hSyn-DIO-hM4D(Gi)-mCherry-WPRE | OBiO Technology, Shanghai | N/A |
| AAV2/9-hSyn-hM4D(Gi)-mCherry-WPRE | OBiO Technology, Shanghai | N/A |
| AAV2/9-hSyn-mCherry-WPRE | OBiO Technology, Shanghai | N/A |
| **Experimental models: Organisms/strains** | | |
| Mouse: C57BL/6J | Shanghai Jihui | N/A |
| Mouse: Fos-CreER | Gift from a collaborating laboratory | N/A |
| **Chemicals, peptides, and recombinant proteins** | | |
| Isoflurane | RWD Life Science | N/A |
| Clozapine-N-oxide (CNO) | Macklin | N/A |
| Tamoxifen in corn oil (20 mg/mL) | Beyotime | N/A |
| Dulbecco's phosphate-buffered saline (D-PBS), calcium- and magnesium-free | Coolaber | N/A |
| 2,2,2-Tribromoethanol | Bide Pharmatech | N/A |
| Paraformaldehyde | Adamas Life | N/A |
| Sucrose | Jizhi Biotechnology (吉至生物) | N/A |
| Antifade mounting medium containing DAPI | Meilunbio | N/A |
| **Software and algorithms** | | |
| MATLAB | MathWorks | N/A |
| Fiji (ImageJ) | Fiji project | [Fiji](https://fiji.sc/) |
| FluoView microscope control software | Olympus | 31S-SW |
| OlyVIA slide viewing software | Olympus | N/A |
| Arduino IDE | Arduino | N/A |
| MATLAB code for imaging analysis, behavioral analysis and network simulations | This study | [Transfer-learning repository](https://github.com/ShanghaitechGuanjisongLab/Transfer-learning) |
| **Other** | | |
| Arduino Due microcontroller board | Arduino | A000062 |
| Momentary Capacitive Touch Sensor Breakout | Adafruit | N/A |
| Lick spout (straight gavage needle) | Servicebio | No. 12, 65㎜ |
| Peristaltic water pump | Yuse (昱瑟) | N/A |
| Active piezoelectric buzzer | RunesKee | Model: 1407 |
| Blue light-emitting diode | Dayun (达运) | N/A |
| Isoflurane anesthesia system | RWD Life Science | N/A |
| Stereotaxic injection system | RWD Life Science | N/A |
| Two-photon laser-scanning microscope | Olympus | N/A |
| Circular cranial-window coverslip | World Precision Instruments | Diameter: 5㎜ |
| Dental acrylic (denture base polymer) | Maishang (脉尚) | N/A |
| Tissue-Tek O.C.T. Compound | Tissue-Tek | N/A |
| Positively charged microscope slides | Beyotime | N/A |
| Cryostat | Thermo Fisher Scientific | Model: NX50 |
| Slide scanner | Olympus | Model: VS120-S6-W |

# Animals

Male and female C57BL/6J mice were obtained from Shanghai Jihui and housed in a specific pathogen-free facility. Mice in the behavioral comparison of auditory and visual learning were 3–6 months old, with equal numbers of males and females across that cohort. For this comparison, mice were assigned at random to auditory-first or visual-first training. Activity-dependent tagging experiments used Fos-CreER mice. Animal care and procedures followed ShanghaiTech University guidelines for laboratory animal welfare.

# Cue-guided licking and cross-modal transfer

Head-fixed mice licked a metal spout in response to an audio cue (3㎑, 85㏈) or a blue LED flash. An Arduino Due controlled cue presentation and the water pump and recorded contacts with the spout through a capacitive sensor. In both tasks, each trial began with a randomly selected 5–10s waiting period during which the mouse had to withhold licking. A lick restarted this interval. We scored a trial as a hit if the mouse licked at least once during the 1s response window and as a miss otherwise. A fixed 20s intertrial interval followed each trial. Water restriction began 36 h before initial training, and mice were familiarized with the spout and water delivery. Naive controls learned the light–water association as their first task.

In the undelayed task, the cue lasted 200㎳ and the response window opened at cue onset. The pump delivered 15㎕ of water at the end of the window, 1s after cue onset, on both hit and miss trials. Each block comprised 30 trials with the same cue. Training sessions were scheduled at 12 h intervals until mice licked within the response window on all 30 trials of a block. For audio-to-light transfer, mice first learned the auditory task and then learned the visual task under the same response and reward rules. The interval between reaching criterion on the auditory task and starting visual training was 12 h in the Transfer cohort and 7 days in the Gap7d cohort. These intervals are nominal; actual intervals varied across mice. Mice in the Gap7d cohort had access to water during the break and resumed water restriction before visual training. In the reverse-transfer cohort, mice learned the visual task first and began auditory training 12 h later. Some imaging blocks before training contained unrewarded auditory cue-only probes, which provided the naive auditory responses used in the neural analyses.

In the delayed task (Fig. 1A(i)), a 1s cue was followed by a 0.5s delay and a 1s response window (1.5–2.5s after cue onset). Each reward consisted of 3.6㎕ of water. Mice received water on the first five trials of each training session regardless of licking. On subsequent trials, the first lick within the response window triggered water delivery, and misses went unrewarded.

One day before delayed training began, mice completed a pretraining session of 40 trials, with 20 cue-only trials followed by 20 water-only trials. Training proceeded once daily, with 100 trials scheduled per session. For audio-to-light transfer, visual training began the day after the last auditory training session. We included all mice in both delayed cohorts regardless of learning performance and retained shorter sessions with scored trials.

We compared the delayed and undelayed tasks during light–water training in mice with prior audio–water training (Supplementary Fig. 1C, D). Within the delayed task, we compared the same auditory-trained mice with naive mice learning the visual task first (Supplementary Fig. 1E). We numbered blocks chronologically for each mouse and omitted missing hit rates without renumbering subsequent blocks or imputing values.

We restricted calcium imaging analyses to the undelayed task for two reasons. First, the pump delivered water 1s after cue onset on every trial, regardless of licking. We aligned calcium traces to cue onset (t = 0), so water delivery occurred at the same time in the traces for hit and miss trials. Second, the common endpoint of 100% hits matched the upper asymptote of the sigmoid fit, limiting the influence of differences in plateau height on estimates of learning speed.

# Two-photon calcium imaging and registration

We recorded from the tongue representation of right primary motor cortex (MOp) in awake, head-fixed mice. Neurons expressed GCaMP6f under the human synapsin promoter (AAV2/9, OBiO Technology, Shanghai). Cranial-window surgery was performed under isoflurane anesthesia. The MOp site was centered 1.113㎜ anterior to bregma and 1.496㎜ right of the midline. The anteroposterior coordinate was scaled by the ratio of each mouse’s bregma–lambda distance to the 3.8㎜ reference distance. A 5㎜ glass coverslip sealed the window and a head plate was secured with dental acrylic. Mice recovered for at least three weeks before imaging.

An Olympus two-photon microscope under FluoView control recorded GCaMP6f fluorescence with 920㎚ excitation in resonant scanning mode. Axial objective oscillation alternated the focal plane between layers 2/3 and 5 (L2/3 and L5) during behavior. The acquisition rate was 8㎐. The lick sensor and Arduino cue command were recorded on separate acquisition channels to align calcium traces to behavior. A galvanometer-scanned reference image acquired before training provided a common field of view across days. We excluded 11 trials from the imaging analyses because of incorrect acquisition settings in one Transfer block but retained their behavioral scores.

Within each recording, custom MATLAB software estimated translational offsets by pairwise normalized cross-correlation in groups of 26 frames. After alignment, each group was averaged. The procedure was repeated on the group averages, and the offsets accumulated across levels were applied to the original frames. For registration across recordings, corresponding landmarks were marked in Fiji ImageJ on the reference and block images and used to estimate a two-dimensional geometric transformation in MATLAB. Somatic regions of interest were outlined manually on registered images. From each soma’s mean fluorescence we subtracted the mean fluorescence of a surrounding 30-pixel-wide annulus after excluding pixels belonging to other somata. Cross-block analyses matched regions by cell identity within each mouse.

# Chemogenetic inhibition and histology

To identify and inhibit neurons recruited during the learned auditory task, we used Fos-CreER mice expressing the Cre-dependent inhibitory receptor hM4D(Gi) fused to mCherry in bilateral MOp. After auditory criterion, the experimental group continued auditory training at 12 h intervals during the tamoxifen tagging period. Controls were tagged in the home cage. Visual transfer began eight days after the first tamoxifen administration. Clozapine N-oxide (CNO) was given intraperitoneally at approximately 1.8㎍/g body weight, 1 h before transfer training.

For regional inhibition, hM4D(Gi)–mCherry was expressed bilaterally in the posterior thalamus, centered on the posterior complex (PO). Mice in the inhibition group received CNO 1 h before each visual transfer block. Behavioral controls (Fig. 5E–G) received the mCherry-only control virus in the posterior thalamus and were injected with CNO. For MOp calcium imaging (Fig. 5H), we compared thalamus-inhibited mice with a separate group from the standard Transfer cohort. These imaging controls received neither the mCherry control virus nor CNO.

For histological verification, mice were deeply anesthetized and perfused transcardially with phosphate-buffered saline followed by 4% paraformaldehyde. Brains were postfixed overnight at 4℃, cryoprotected in 30% sucrose, embedded in optimal cutting temperature compound and sectioned at 30㎛. Sections were mounted with DAPI-containing antifade medium. Reporter expression and its anatomical extent were assessed on an Olympus VS120-S6 slide scanner using OlyVIA.

# Behavioral measures

Hit rate was the fraction of scored trials in which the mouse licked within the response window. Initial performance was the hit rate in the first block of the new task. For the main visual learning curves, we pooled imaging and behavior-only mice within the naive and Transfer cohorts. To estimate the number of blocks required to reach a 50% hit rate, we interpolated linearly between the first block at or above 50% and the immediately preceding block. We assigned a value of one to mice already at criterion in block 1 and a value one greater than the last observed block to mice that stayed below criterion. For the first-block lick rasters, cue-aligned lick-sensor signals were averaged across mice at each trial number and displayed for both groups on a common 0~1 scale.

For the post-water licking control (Fig. 5C, bottom), we calculated the fraction of trials with at least one lick during the 2s after water delivery in each mouse's last light–water block. We included only trials with a complete observation window and compared the mouse-level fractions between the standard Transfer cohort and the MOp cFos-inhibited cohort.

For learning speed (Figs. 1C, 4D, 5F and Supplementary Figs. 1B, D and 4A, B), we numbered each mouse’s eligible trials consecutively from 1 across blocks in chronological order. We divided each trial number by the median number of eligible trials per block for that mouse. For each mouse, we fitted an unpenalized binomial logistic regression of hit or miss on this block-scaled trial index by maximum likelihood. The fitted sigmoid had lower and upper asymptotes of 0 and 1. Its slope parameter k measures the change in the log odds of a hit per unit of the index. We excluded mice whose misses all preceded their first hit because their outcomes were completely separated. This excluded one mouse from the undelayed group in Supplementary Fig. 1D. For Fig. 1C, we calculated first-block hit rate from light–water trials even when the block included other trial types. For learning speed, we excluded a mouse if any block in the analysis period contained more than one stimulus type, including blocks that interleaved light-only and light–water trials.

For Fig. 5F, G, we used only observed trials. We included behavior-only mCherry controls and pooled thalamus-inhibited mice from the imaging and behavior-only cohorts. After visual transfer, mice returned to the original audio–water task under the same conditions as during auditory training. For Fig. 5G, we calculated each mouse’s hit rate separately for the first light–water transfer block and for all scored audio–water recall trials. Mice without recall trials contributed only to the first-block comparison.

# Cortical responses and ensemble reactivation

For the ensemble analyses, fluorescence was aligned to cue onset and represented by 48 samples spanning the 3s before and after the cue. For each cell and trial, we subtracted the mean of the first 24 samples and divided by their sample standard deviation. For activity classification, we took the median of these standardized traces across trials in the specified condition. A neuron was classified as active when its response at the sample nearest 1 s after cue onset exceeded the mean of its own pre-cue median trace by more than three pre-cue standard deviations. For the undelayed task this time point coincided with scheduled water delivery.

We identified the learned ensemble in the learned auditory block and assessed the same cells in the first visual transfer block. Within each mouse, the reactivation rate was the number of neurons active in both conditions divided by the number of learned-active neurons available in the comparison. Hit and miss trials were also evaluated separately against the same learned ensemble. Across-layer estimates pooled the cell counts before division. For the first transfer block, we calculated reactivation separately in MOp2/3 and MOp5 (Supplementary Fig. 4A) and pooled cells across layers for divergence (Supplementary Fig. 4B). For the heat maps, learned-active cells common to the displayed conditions were ordered by the time of their peak response in the learned auditory condition, using peak amplitude to break ties.

# Trial-to-trial divergence and response heterogeneity

To measure how reproducibly an ensemble responded to the cue, we formed a cell-by-trial matrix from the responses at 1s. For cell i, let x̄ᵢ and sᵢ² denote the mean and sample variance over trials within the block. Relative divergence was

$$
D = \sqrt{\frac{∑ᵢ sᵢ²}{∑ᵢ x̄ᵢ²}}.
$$

For the divergence analyses in Fig. 3C–I and Supplementary Fig. 4B, C, x was the baseline-standardized response at 1s. In the cell-removal analysis (Fig. 3D), we applied the activity criterion described above to the trial-mean rather than the trial-median trace in the last learned audio–water block. For each mouse and layer in the Transfer cohort, we calculated divergence on identical trials in the first light–water block before and after excluding learned-active cells. The layer comparisons in Fig. 3F, H and I used cells with finite responses at 1s on every selected trial. In Fig. 3I, we paired divergence measurements from the first (Transfer) and last (Final) light–water blocks within each mouse and layer, separately for the Transfer and Gap7d cohorts.

For Fig. 3E, we analyzed available imaging blocks from the first naïve light–water block through the first learned block in the initial-learning cohort and from the first light–water block (Transfer) through the last (Final) in the Transfer cohort. For mice without a block in the specified end phase, we used available blocks through the last light–water block. We excluded blocks containing audio–water trials.

Response heterogeneity (RH) quantified dispersion across cells within a mouse and layer. For Figs. 4D and 4E, we used available visual training blocks before the first perfect-hit block; mice that never reached criterion contributed all available blocks. We pooled each cell’s trials across eligible blocks, took its median response at 1s, retained finite cell medians between −1 and +1, and calculated their sample standard deviation within each mouse and layer. For Fig. 5H, we instead calculated each cell’s median within each block and averaged these medians across eligible blocks before applying the same response range and RH calculation.

# Cue-state decoding

For each mouse, we fitted two logistic classifiers with least absolute shrinkage and selection operator (LASSO) regularization (Friedman et al., 2010), one on naive audio-only trials and the other on learned audio–water trials (Fig. 2A, B). We used cells identified in all three blocks (naive audio-only, learned audio–water and light–water transfer) and tested both decoders on the same trials in each test block. Each training trial contributed two population vectors. For each cell, we averaged its activity over −1.5≤t<0 for the pre-cue class (base) and over 0≤t≤1.5 for the post-cue class (cued), where t is time in seconds relative to cue onset.

We used an L1 penalty of $$λ = \frac{1}{50\sqrt{2n}}$$, where n is the number of trials in the training context. For testing within the training block, we randomly assigned whole trials to five folds, keeping both vectors from each trial together. We trained on four folds (80%) and tested on the remaining fold (20%). For each fold and cell, we calculated the mean and standard deviation across the pooled pre-cue and post-cue features from training trials. We used these values to standardize both training and held-out features. For testing on a different block, we fitted the classifier to all trials in the training block and applied its coefficients, intercept and training standardization to the test trials.

For Fig. 2B, we evaluated each decoder at every recorded sample within ±1.5s of cue onset. Each input averaged the center sample and up to two samples on either side (approximately 250㎳ per side), using only samples within the readout window. We averaged the predicted probability of the cued state, P(cued), across trials within each mouse and then across mice. We pooled the Transfer and Gap7d cohorts for the learned audio–water test and analyzed them separately for the light–water tests. For Fig. 2C, we used only the decoder trained on learned audio–water trials. For each mouse and test block, we linearly interpolated P(cued) at −1s and +1s and subtracted the former from the latter to obtain ΔP(cued).

For Fig. 2D, we fitted a separate classifier to each Transfer mouse’s eligible learned audio–water trials, using cells identified in both the learned and transfer blocks. We extended each end of the nominal 1s pre-cue and post-cue windows by 250㎳ and averaged each cell’s activity over −1.25≤t≤0.25 and −0.25≤t≤1.25, respectively. Negative coefficients favored the base class and positive coefficients favored the cued class. We pooled cells across mice and binned absolute coefficients separately by sign using common bin edges. We divided each bin count by the total number of decoder cells, including cells with zero coefficients, which contributed to neither curve. For the inset, we calculated the mean absolute coefficient for each sign within each mouse.

# Recurrent network and training

The recurrent neural network comprised two model layers corresponding to cortical L2/3 and L5. Each contained 64 excitatory and 16 inhibitory units. We initialized synaptic strengths from a triangular distribution with lower bound and mode −5 and upper bound 0.7. Only positive values contributed to activity propagation, giving approximately 2% effective connectivity at initialization. The sign of a synaptic input depended on its presynaptic cell type. Plasticity could move a stored weight across zero, adding or removing a functional connection. Recurrent excitatory self-connections were excluded.

Cue A activated 13 excitatory and three inhibitory L2/3 units. Cue B activated six excitatory and two inhibitory units. Four excitatory and one inhibitory unit received both cues. The L5 behavioral readout contained 32 excitatory and eight inhibitory units. Its binary target pattern labeled 16 randomly selected excitatory units and four randomly selected inhibitory units as 1 (high target activity) and the remaining 20 units as 0 (low target activity). On each cue iteration, the decision variable was the mean activity of the 1-labeled group minus that of the 0-labeled group, divided by the response scale. A trial was scored as a hit if this variable reached 0.6 on any of five recurrent iterations. Naive networks began with Cue B. Transfer and thalamic-inhibition networks first trained on Cue A to a block with 100% hits. Formal Cue B training comprised up to eight blocks of 30 trials.

Each trial began with a noise-only input. The network evaluated this input for up to 20 recurrent iterations. If the noise drove the readout to threshold, the model reversed the sign of the learning rate, updated the synapses and drew a fresh noise pattern. Once the readout stayed below threshold, the resulting state was carried into the cue period. One teaching event occurred at the first cue-evoked threshold crossing, or after the fifth iteration on a miss. The teaching event set a target pattern in the L5 readout. In the simulated thalamic-inhibition condition, its amplitude during Cue B learning was 0.5 times the control amplitude. Cue A pretraining used the full teaching signal.

For each cell, the activity summary used for plasticity was $u = \max_{1 ≤ t ≤ T}(0.8^{T−t}a_t)$, where aₜ is activity at iteration t and T is the update time. The presynaptic trace retained the activity before teaching, and the postsynaptic trace incorporated the teaching event. For an excitatory synapse the update was $Δw_E = ηu_{\mathrm{pre}}(u_{\mathrm{post}} − 0.3)$. For an inhibitory projection to an excitatory unit it was $Δw_I = ηu_{\mathrm{post}}(u_{\mathrm{pre}} − u_{\mathrm{post}})$. The learning rate was 0.06 for cue learning and −0.06 for noise-triggered reverse learning. Stored weights were bounded between −5 and 0.7.

# Network measurements

Before Cue B training, we grouped positive synaptic weights by presynaptic and postsynaptic type (E→E, E→I, I→E and I→I, where E and I denote excitatory and inhibitory units). We calculated their sample standard deviation within each class for each network in Fig. 4J and pooled the weights across networks for the histograms in Fig. 4K. The stage histograms in Supplementary Fig. 2C instead included all stored weights, including negative values. For the first-block heat maps (Fig. 4I), we took the median raw L5 excitatory activity over trials at cue onset (iteration 0) and after the first recurrent update (iteration 1). We sorted units separately in each condition by the trapezoidal integral of these two values.

For model RH, each cell’s response on a trial was its weighted mean activity over five cue iterations minus its activity at the start of the cue period. The relative iteration weights were 0.8⁴, 0.8³, 0.8², 0.8 and 1, normalized to sum to one. We averaged each cell’s responses over trials within each block and then across the eight blocks. If a network reached a 100% hit rate before block eight, training stopped after the first such block, and we used each cell’s mean response from that block for all remaining blocks in the average. We calculated the sample standard deviation across cells with values in [−1, 1] separately for each layer and cell type.

For the connection-specific analysis in Supplementary Fig.3, each network contributed a mean inhibitory weight from L2/3 inhibitory units receiving both cues to L5 excitatory readout units assigned low target activity, together with the mean activity of these L5 units across decision iterations and trials in the first Cue B block. For each of the first three Cue B blocks, we counted the fraction of trials that triggered at least one noise-driven reverse update and calculated the net change in effective weight from Cue B-responsive L2/3 excitatory units to L5 excitatory and inhibitory readout units assigned high target activity. Absent connections contributed zero to these pathway means. Networks contributed through their first perfect block.

# Statistical analysis

## Learning curves and behavioral measures

We fitted one sigmoid per cohort by least squares to the observed hit rates of individual mice in blocks 1–7 (Fig. 1B). For simulated Cue B learning, we fitted one sigmoid per condition by least squares with the upper asymptote fixed at one (Figs. 4H and 5J). These group curves are distinct from the trial-level fits used to estimate individual learning speed.

We tested group differences in block hit rates using linear mixed-effects models with block and group as fixed effects and a random intercept for each mouse or simulated network. We analyzed blocks 1–7 in Figs. 4H, 5B, 5E and 5J and Supplementary Fig. 1F, and blocks 1–6 in Supplementary Fig. 1C, E. The group effect tested differences in hit rate, not in fitted sigmoid slopes.

For Fig. 5E, we carried each mouse’s highest observed light–water hit rate forward after its last recorded block only when plotting the group curve. The model used only observed mouse–block hit rates. For Fig. 5E–H, we calculated the standard error of the mean (SEM) by dividing the standard deviation across contributing mice (computed with divisor n) by the square root of n.

When nearly all misses precede the first hit, logistic regression can yield very large positive slope estimates. The resulting long right tail and marked departure from normality make normality-based inference unreliable in small samples. We therefore compared learning speeds between groups using two-sided Wilcoxon rank-sum tests (Figs. 1C and 5F; Supplementary Fig. 1D).

For Fig. 1C, we analyzed first-block hit rate by one-way ANOVA with Tukey–Kramer adjustment for all three pairwise cohort comparisons. We used two-sided independent-samples t-tests assuming equal variances to compare first-block hit rates (Supplementary Fig. 1C and 1E insets and 1G) and the number of blocks required to reach a 50% hit rate (Figs. 5C, top, and 5F; Supplementary Fig. 1D and 1G).

## Neural responses and decoding

At 1s after cue onset, we compared learned-active neuron responses between hit and miss trials (Fig. 1G) and between the Transfer and Gap7d cohorts (Fig. 1H) in separate linear mixed-effects models with a random intercept for mouse. We compared reactivation rates on hit and miss trials within mice using a one-sided Wilcoxon signed-rank test (hit > miss; Fig. 1I). We compared reactivation rates between the Transfer and Gap7d cohorts using a two-sided independent-samples t-test assuming equal variances (Fig. 1J).

For the reference band in Fig. 2B, we shuffled the training labels 200 times per mouse and decoder, refitting the classifier after each shuffle. At each time point, we calculated the 2.5th and 97.5th percentiles of shuffled P(cued) for each mouse, then averaged each percentile across mice for each decoder. The band extended from the lower of the two lower bounds to the higher of the two upper bounds. We linearly interpolated the mean curves and band boundaries at +1s to determine whether each mean lay within the band.

For the direct comparison between decoders in the learned audio–water block (Fig. 2B, left), we linearly interpolated each mouse’s trial-averaged P(cued) at +1s for each decoder. We fitted a linear mixed-effects model with training condition as a fixed effect and a random intercept for mouse. We tested the fixed effect with an F test using Satterthwaite’s approximation for the denominator degrees of freedom. The two-sided t-tests in Fig. 2C were paired for the two test blocks in the same mice and assumed equal variances for the independent cohorts.

## Divergence and response heterogeneity

R denotes Spearman’s rank correlation coefficient (ρ) for comparisons across mice and the repeated-measures correlation coefficient for associations across blocks within mice (Fig. 3E and Supplementary Fig. 4C). For Fig. 3C, we pooled cells across layers within each mouse and tested the correlation between reactivation rate and divergence across Transfer mice using a two-sided test. For Fig. 3D, we compared divergence before and after excluding learned-active cells using a two-sided Wilcoxon signed-rank test within each layer.

We analyzed the Naive and Transfer cohorts separately for light–water learning (Fig. 3E) and pooled audio–water blocks across four cohorts (Supplementary Fig. 4C). We included mice with at least two blocks with finite hit rates and finite, positive divergence. We subtracted each mouse’s mean hit rate and mean divergence from its corresponding block values and calculated the Pearson correlation between the two centered variables across all included blocks. We tested the common slope in a linear model with a separate intercept for each mouse using a two-sided t-test with N − m − 1 degrees of freedom, where N is the number of blocks and m the number of mice. We averaged the parallel fitted lines in proportion to each mouse’s block count and calculated a pointwise 95% confidence interval for this weighted mean.

For Fig. 3F and each row of Fig. 3I, we fitted separate ANOVA models with stage, layer and their interaction as fixed effects and mouse as a random effect. Within each layer, we retained mice with observations in both stages. A missing pair in one layer did not exclude the mouse from the other layer. Post hoc comparisons treated mouse as a fixed blocking factor. We applied the Tukey–Kramer adjustment across all six pairwise comparisons of the four stage–layer combinations in each model and displayed the two within-layer stage contrasts.

We fitted separate linear mixed-effects models by restricted maximum likelihood for each comparison row in Figs. 3H and 4E and for each of Figs. 3G, 5G and 5H. For divergence (Figs. 3G, H) and RH (Figs. 4E, 5H), the fixed effects were group, layer and their interaction. For hit rate (Fig. 5G), the fixed effects were group, task (first light–water transfer block or audio–water recall) and their interaction. Each model included a random intercept for mouse and retained available observations from mice with data in only one layer or task.

We tested two-sided group contrasts within each layer or task and applied single-step max-T adjustment to the two contrasts in each model. For each contrast, the adjusted p value was the probability under the joint null hypothesis that either absolute t statistic would equal or exceed the observed absolute t statistic for that contrast. We approximated the joint null distribution by a bivariate t distribution with the model-estimated contrast correlation and the smaller of the two Satterthwaite degrees of freedom. We evaluated the tail probability by numerical integration.

In Fig. 4J, we analyzed weight variability and RH separately by two-way ANOVA with class, training condition and their interaction. We used Tukey–Kramer adjustment across all pairwise comparisons of factor combinations within each model and displayed training conditions within classes.

# Software and code availability

Behavioral and imaging data were analyzed in MATLAB (MathWorks). The figure-specific analysis and simulation scripts are maintained on https://github.com/ShanghaitechGuanjisongLab/Transfer-learning.