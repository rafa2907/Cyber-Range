#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' \
  '#!/usr/bin/env bash' \
  'df -h /' \
  > /usr/local/bin/chequeo_disco.sh

chmod 777 /usr/local/bin/chequeo_disco.sh
