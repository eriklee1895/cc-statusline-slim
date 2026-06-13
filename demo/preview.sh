#!/bin/bash
# Preview the status line with the sample input — runs from any directory.
# Usage: ./demo/preview.sh
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cat "$here/sample-input.json" | "$here/../statusline.sh"
