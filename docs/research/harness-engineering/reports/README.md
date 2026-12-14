# Research PDF (AMVARA Investigation Report)

Executive summary PDF for Redmine #8571.

- Doc type: *Investigation Report* (AMVARA client report pattern)
- Brand helpers: `amvara-docs-typst/templates/amvara/common.typ`
- Compile tree: `amvara-docs-typst/output/AUTOAGENTS-HARNESS-2026-001/`
- Files: `data.json` (facts), `AutoAgents-Harness-Engineering-Research.typ` (from `investigation-report.typ`), compiled PDF
- QA: `scripts/validate_pdf_text.py`

Rebuild:

```bash
export PATH="/root/.local/bin:$PATH"
cd /root/outils/amvara-docs-typst/output/AUTOAGENTS-HARNESS-2026-001
typst compile --root /root/outils/amvara-docs-typst investigation-report.typ AutoAgents-Harness-Engineering-Research.pdf
python3 /root/outils/amvara-docs-typst/scripts/validate_pdf_text.py AutoAgents-Harness-Engineering-Research.pdf
```
