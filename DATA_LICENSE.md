# Data, model and translation notices

The [MIT license](LICENSE) covers the project's source code and software documentation. The trained classifier and evaluation results have separate terms.

## News data and derived files

The files listed below are shared under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The project's non-commercial purpose leaves the MIT terms of the source code unchanged.

The app includes exported models. Original training CSV files are in the separate Web repository.

- `model.js` and `expanded.js` contain trained classifier weights and evaluation metadata. The macOS project keeps them under `Resources/`.
- `metrics.json`, `selective.json` and `expanded_metrics.json` contain measurements on stratified evaluation sets.

When sharing these files, retain the attribution and license link, identify any changes and keep use noncommercial. Distribute adaptations under the same license or a compatible license. See the [full license text](https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode).

### Attribution

Dietmar Schabus, Marcin Skowron and Martin Trapp (2017). [One Million Posts: A Data Set of German Online Discussions](https://doi.org/10.1145/3077136.3080711). SIGIR 2017, pp. 1241–1244. Original news publisher: derStandard.at.

[OFAI corpus page](https://ofai.github.io/million-post-corpus/) · [Original release v1.0.0](https://github.com/OFAI/million-post-corpus/releases/tag/v1.0.0)

## Interface translations

Machine-generated interface strings were translated with [Google Translate](https://translate.google.com/) and include editorial adjustments. All 249 interface languages are available offline. Automatic translations may contain errors. The classifiers analyze German headlines only and do not translate user input.
