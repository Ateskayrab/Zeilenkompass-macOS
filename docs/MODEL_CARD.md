# Zeilenkompass model card

The models suggest sections for German headlines. Training labels represent editorial decisions at derStandard.at. The source is the [One Million Posts corpus, release 1.0.0](https://github.com/OFAI/million-post-corpus/releases/tag/v1.0.0). The layout of [Tagesschau](https://www.tagesschau.de/) informed the topic menu. Its articles were not used for training.

## Evaluation at a glance

| Task | Full accuracy | Majority baseline | Filter cutoff | Accuracy after filtering | Coverage |
|---|---:|---:|---:|---:|---:|
| Nine topics | 1,439 / 1,921 (74.91%) | 17.44% | 90% | 511 / 527 (96.96%) | 27.43% |
| Three topics | 762 / 858 (88.81%) | 39.16% | 77.7% | 536 / 550 (97.45%) | 64.10% |

High confidence requires reaching the model cutoff. The nine-topic filter defers 1,394 cases and makes 16 errors on the 527 it accepts. The three-topic filter defers 308 cases and makes 14 errors on the 550 it accepts. Scores are uncalibrated.

With either model, a gap of less than 10 percentage points between the two leading scores always requires review. This is a fixed interface safeguard. With the optional filter off, the nine-topic model assigns 1,687 labels and defers 234. Of the assigned labels, 1,358 are correct. Full accuracy counts the leading prediction on every test item before either review rule.

**External check.** The nine-topic model correctly classified 53 of 90 headlines from three [Deutschlandfunk](https://www.deutschlandfunk.de/rss-angebot-102.html) sections in 2026. It identified 27/30 Sports, 15/30 Culture and 11/30 Economy headlines. Of 17 high-confidence predictions, 16 were correct. This sample covers only these three sections.

## Data boundaries and method

A stratified split with seed 42 reserves 20% of unique headlines in each task. The first occurrence of a normalized headline determines its label. Each task has its own split. Both tasks use text segments from training articles only. The cleaned passages are consecutive chunks of 71 to 180 characters. The classifier sees just the title when evaluated or used interactively.

Each model uses binary term presence for character sequences of lengths 3 to 5 inside words, TF-IDF weighting, L2 normalization and logistic regression (SAGA, C = 4). The downloadable coefficients include the inverse document frequencies. Topic scores are computed by applying softmax to the logits.

### Nine topics

A stratified split of 9,601 headlines reserves 1,921 for testing. The 7,680 training headlines are supplemented by 79 unique titles from the dieStandard and daStandard desks in the same corpus. The model uses 75,389 excerpts, at most twelve per original training title. Titles carry base weight 1.5 and excerpts 0.7. Each example is scaled by the inverse relative frequency of its class raised to 0.65. Whole words supplement the character features. The minimum document frequency is four. Macro F1 is 0.6852.

The training comparison reserved 20% of the original training portion for validation with seed 21, excluding excerpts from those validation stories. Eight configurations varied excerpt counts, whole words, regularization and class weighting. Selection considered accuracy and macro F1. The external sample was excluded from training and selection.

| Topic | Source | Correct / tested | Recall |
|---|---|---:|---:|
| Culture | Kultur | 71 / 107 | 66.36% |
| Economy | Wirtschaft | 211 / 282 | 74.82% |
| Nature | Wissenschaft/Natur, Panorama/Umwelt | 15 / 44 | 34.09% |
| Politics | Inland | 132 / 203 | 65.02% |
| Science | Other Wissenschaft | 42 / 89 | 47.19% |
| Society | Other Panorama | 232 / 318 | 72.96% |
| Sports | Sport | 212 / 240 | 88.33% |
| Technology | Web | 275 / 335 | 82.09% |
| World | International | 249 / 303 | 82.18% |

Politics largely reflects Austrian domestic news. The Web section includes games and internet policy. Nature takes precedence over its two parent sections. Differences between a publisher's section and a reader's interpretation are expected. See [nine-topic measurements](../expanded_metrics.json).

### Three topics

Of 4,288 titles, 3,430 went into training. Another 29,220 passages came from these training articles, at most ten per title. Passages receive one quarter of a title's weight. Features need three documents. Macro F1 is 0.8872. Rows below show true classes and columns show predictions.

| Reference | Economy | Sports | Technology |
|---|---:|---:|---:|
| Economy | 240 | 17 | 25 |
| Sports | 15 | 217 | 8 |
| Technology | 20 | 11 | 305 |

Five stratified training folds exclude passages associated with the validation titles. The threshold scan requires at least 30% coverage and looks first for 98% out-of-fold accuracy. The chosen value of 0.777 accepted 2,000 training-fold predictions, of which 1,960 were correct. See [three-topic measurements](../metrics.json) and [threshold selection](../selective.json).

## Limits

Both classifiers evaluate German headlines only. Switching the interface language leaves the input text and model unchanged.

These are development comparisons on repeatedly measured splits. Closely related stories may occur on both sides. The small external check leaves six topics untested outside the source publication. No classifier has an unrelated-topic class or verifies factual claims. Humans should review sensitive or ambiguous assignments.

[Licensing](../DATA_LICENSE.md) · [Technical notes](DEVELOPMENT.md)
