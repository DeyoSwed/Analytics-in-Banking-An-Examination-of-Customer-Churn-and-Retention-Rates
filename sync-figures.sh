#!/usr/bin/env bash
# Copy the figures this code makes into the paper's private Overleaf repo.
# Only generated files go one way, from here to the paper; the paper's text
# never comes into this repository.
#
# Usage: ./sync-figures.sh [path to a clone of the paper repo]
# (default: next to this repo; cloned there on first use)
# Then in Overleaf: Menu > GitHub > Pull changes.
set -euo pipefail

PAPER_REPO=git@github.com:DeyoSwed/Analysis-of-Bank-retention-rate.git
ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
PAPER_DIR="$(realpath -m "${1:-$ROOT/../Analysis-of-Bank-retention-rate}")"

# file here : path in the paper repo
FILES=(
  "Percentage of Customers Exited by Location.png:images/Percentage of Customers Exited by Location.png"
  "confusion_matrix.png:images/confusion_matrix.png"
  "correlation_matrix_complain.png:images/correlation_matrix_complain.png"
  "credit_score_distribution.png:images/credit_score_distribution.png"
  "feature_importance.png:images/feature_importance.png"
  "histogram_complain.png:images/histogram_complain.png"
  "median_points_earned_card_type_seaborn.png:images/median_points_earned_card_type_seaborn.png"
  "points_earned_distribution.png:images/points_earned_distribution.png"
  "t_distribution.png:images/t_distribution.png"
)

cd "$ROOT"
[ -d "$PAPER_DIR/.git" ] || git clone -q "$PAPER_REPO" "$PAPER_DIR"
if [ -n "$(git -C "$PAPER_DIR" status --porcelain)" ]; then
  echo "$PAPER_DIR has uncommitted changes; commit or stash them first." >&2
  exit 1
fi
git -C "$PAPER_DIR" pull -q --ff-only   # take in edits pushed from Overleaf first

for pair in "${FILES[@]}"; do
  src="${pair%%:*}"; dst="${pair#*:}"
  mkdir -p "$PAPER_DIR/$(dirname "$dst")"
  cp "$src" "$PAPER_DIR/$dst"
done

git -C "$PAPER_DIR" add -A
if git -C "$PAPER_DIR" diff --cached --quiet; then
  echo "The paper's figures are already up to date."
  exit 0
fi
git -C "$PAPER_DIR" commit -q -m "Update figures from $(basename "$ROOT") $(git rev-parse --short HEAD)"
git -C "$PAPER_DIR" push -q   # never force: that breaks Overleaf's sync
echo "Pushed. In Overleaf: Menu > GitHub > Pull changes."
