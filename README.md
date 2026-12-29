# Modelação Ecológica course hub

This repository is the central entry point for the web-based material used in **Modelação Ecológica (ME2026)**. It connects the course lectures, R learning material, interactive applications, ecological datasets, student notes and model-review resources.

## Website

After GitHub Pages has deployed the repository, the course hub will be available at:

<https://tiagoamarques.github.io/EcologicalModellingHub/>

The publishable website is in [`docs/`](docs/). The late-course lecture bundles are in [`docs/slides/Aulas/`](docs/slides/Aulas/); each bundle contains the rendered HTML, Quarto source, data and supporting files.

## Included lecture material

- Aula 15 — Model selection and validation
- Aulas 16–17 — Generalized linear and additive models, plus worked solutions
- Aula 18 — Random effects: LMMs, GLMMs and GAMMs
- Aula 19 — Models for special types of data

Aulas 1–14 are represented on the lecture index as a planned second-stage migration from PowerPoint to Quarto.

## External course resources

- [Introduction to R tutorial](https://github.com/TiagoAMarques/AnIntro2RTutorial)
- [escapeR](https://github.com/TiagoAMarques/escapeR)
- [FAIR ecological datasets](https://tiagoamarques.github.io/FAIREcologicalDatasetsForRegressionModels/)
- [Ana Pedroso’s course notes](https://tiagoamarques.github.io/EcologicalModelling/)
- [Vincent Saflunds’ ecological model cards](https://github.com/vincentsaflunds/eco-model-cards)
- [Pedro Freitas’s Ecological Modelling Assistant](https://padf05.github.io/eco-stats-assistant/)
- [Catarina Silveira’s Ecological Modelling Glossary](https://catarinasilveira.github.io/ecological-modelling-glossary/) ([GitHub repository](https://github.com/catarinasilveira/ecological-modelling-glossary))
- [GAM basis-functions app](https://github.com/TiagoAMarques/GAMbasisfunctions)
- [Simple-regression app](https://github.com/TiagoAMarques/IllustratingSimpleRegression)
- [NHST app](https://github.com/TiagoAMarques/illustratingNHST)

## Publish with GitHub Pages

1. Copy the contents of this folder into the `TiagoAMarques/EcologicalModellingHub` repository.
2. Commit and push to the `main` branch.
3. In **Settings → Pages**, choose **Deploy from a branch**.
4. Select branch `main`, folder `/docs`, and save.
5. In **Settings → General → Features**, enable **Discussions** so the student feedback link works.

No local build is required: the site is plain HTML, CSS and JavaScript. The `.nojekyll` file ensures that GitHub Pages serves the lecture support folders unchanged.

## Updating lectures

Keep each lecture self-contained inside its existing folder under `docs/slides/Aulas/`. When a `.qmd` changes:

1. Render it in its own lecture folder.
2. Commit both the `.qmd` and the resulting `.html`.
3. Commit any new data, style or include files required by the source.
4. Check the links from `docs/lectures.html`.

## Contributions

Students and colleagues can use GitHub Discussions for questions and ideas, Issues for concrete corrections, and pull requests for direct improvements. See [`CONTRIBUTING.md`](CONTRIBUTING.md).

