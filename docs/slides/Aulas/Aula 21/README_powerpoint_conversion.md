# Aula 21 PowerPoint conversion

This is a separate Quarto Reveal.js conversion of the revised `T21_ME_15Nov2026.pptx`.
It has not been merged with `aula21_course_synthesis.qmd`.

## Files

- `aula21_powerpoint_material.qmd`: 58-slide Quarto source.
- `aula21_powerpoint_material.html`: rendered Reveal.js presentation.
- `aula21-powerpoint.css`: full-slide image layout.
- `aula21_powerpoint_material_files/`: Quarto and Reveal.js runtime dependencies.
- `pptx_slide_renders/`: one high-resolution PNG for each original slide.
- `pptx_media/`: 75 original media files extracted from the PowerPoint package.
- `pptx_media_map.csv`: links between slide numbers and embedded media files.
- `extract_t21_media.ps1`: reproducible media-extraction script.

The conversion uses complete slide renders to preserve the revised PowerPoint's visual composition exactly. The separately extracted media make it possible to rebuild selected slides with native Quarto text and the original paper screenshots when material is merged into the course-synthesis deck.

The HTML is not self-contained. Keep `aula21_powerpoint_material_files/` and `pptx_slide_renders/` beside it.

