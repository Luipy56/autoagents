# Research PDF (Luipy Typst)

Source of the executive PDF summary:

- Brand helpers: `/root/outils/amvara-docs-typst/templates/luipy/common.typ`
- Compile tree: `amvara-docs-typst/output/AUTOAGENTS-HARNESS-2026-001/`
- Files here: `data.json` (facts), `AutoAgents-Harness-Engineering-Research.typ` (layout), compiled PDF
- QA: `scripts/validate_pdf_text.py`

The Markdown files in the parent folder are the full research documentation.
This PDF is a ≤4-page executive summary only.

Rebuild:

```bash
export PATH="/root/.local/bin:$PATH"
cd /root/outils/amvara-docs-typst/output/AUTOAGENTS-HARNESS-2026-001
typst compile --root /root/outils/amvara-docs-typst report.typ AutoAgents-Harness-Engineering-Research.pdf
python3 /root/outils/amvara-docs-typst/scripts/validate_pdf_text.py AutoAgents-Harness-Engineering-Research.pdf
```
