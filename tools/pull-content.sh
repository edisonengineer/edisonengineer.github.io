#!/usr/bin/env bash
# Downloads only the content files the portfolio needs from the main site repo into _source/.
# The main repo is public, so no token is needed.
set -euo pipefail
cd "$(dirname "$0")/.."
REPO=$(node -p "require('./portfolio.config.json').sourceRepo")
BRANCH=$(node -p "require('./portfolio.config.json').sourceBranch || 'main'")
rm -rf _source
git clone --quiet --depth 1 --branch "$BRANCH" --filter=blob:none --sparse "https://github.com/$REPO.git" _source
git -C _source sparse-checkout set --no-cone \
  /content/cv.js /js/i18n.js '/js/i18n-*.js' /js/projects.js /js/sheet-works.js /js/certificates.js /js/sheet-data.js /js/config.js '/js/vendor/model-viewer-*.js' \
  '/images/engineering/' '/images/graphic/' '/images/works/' '/images/certificates/' '/images/profile/' \
  '/models/' '/pdfs/edison-ochieng-cv.pdf' '/pdfs/*report*.pdf' '/fonts/' /favicon.svg /favicon.ico
echo "Pulled $(git -C _source rev-parse --short HEAD) from $REPO"
# The CV PDF is made from the online CV by the Nexus CAD Studio site (tools/build-cv-pdf.js there):
# real text and clickable credential links. Use it; keep the old copy if it can't be fetched.
CV_PDF="https://raw.githubusercontent.com/nexuscadstudio/nexuscadstudio.github.io/main/pdfs/edison-ochieng-cv.pdf"
if curl -fsSL --retry 3 "$CV_PDF" -o _source/pdfs/edison-ochieng-cv.pdf.new; then
  mv _source/pdfs/edison-ochieng-cv.pdf.new _source/pdfs/edison-ochieng-cv.pdf
  echo "CV PDF from nexuscadstudio.github.io"
else
  rm -f _source/pdfs/edison-ochieng-cv.pdf.new
  echo "Could not fetch the CV PDF; keeping the one in $REPO"
fi
