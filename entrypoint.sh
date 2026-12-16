#!/bin/sh
set -eu
rev="${GIT_SHA:-${APP_REVISION:-local}}"
printf '{"revision":"%s"}\n' "$rev" > /tmp/version.json
if [ "${APP_ENV:-production}" = "production" ]; then
  printf '# production indexable\n' > /tmp/robots.caddy
else
  printf 'header X-Robots-Tag "noindex, nofollow"\n' > /tmp/robots.caddy
fi
exec "$@"
