#!/bin/sh

# The gate in front of Grist is reached on the proxy network under its swarm
# service name: the stack name (the app's domain with dots turned into
# underscores) followed by the service name "gate". Authentik is reached by
# its domain, because browsers are sent to the same addresses.
#
# Every command of the image goes through this script, so each one sees the
# same settings.

set -o errexit

stack_name() {
    printf '%s' "$1" | tr '.' '_'
}

PUBLIC_URL="https://${DOMAIN}"
OIDC_ISSUER_URL="https://${AUTHENTIK_DOMAIN}/application/o/${OIDC_CLIENT_ID}/"
AUTHENTIK_RECOVERY_URL="https://${AUTHENTIK_DOMAIN}/if/flow/default-recovery-flow/"
GRIST_URL="http://$(stack_name "${GRIST_DOMAIN}")_gate:8484"
export PUBLIC_URL OIDC_ISSUER_URL AUTHENTIK_RECOVERY_URL GRIST_URL

exec masterdata-onboarding "$@"
