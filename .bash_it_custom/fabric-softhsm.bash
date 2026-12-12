# shellcheck shell=bash
# vi: set ft=sh:

# Homebrew, Debian/Ubuntu/Alpine, Debian multiarch, Fedora/RHEL.
PKCS11_LIB=
for lib in "${HOMEBREW_PREFIX:-/nonexistent}/opt/softhsm/lib/softhsm/libsofthsm2.so" \
           /usr/lib/softhsm/libsofthsm2.so \
           /usr/lib/*/softhsm/libsofthsm2.so \
           /usr/lib64/pkcs11/libsofthsm2.so; do
    if [[ -f "$lib" ]]; then
        PKCS11_LIB=$lib
        break
    fi
done
unset lib

if [[ -n "$PKCS11_LIB" ]]; then
    export PKCS11_LIB
    export PKCS11_PIN="98765432"
    export PKCS11_LABEL="ForFabric"

    # Use the tracked config whose name matches $HOME (/Users/sykesm ->
    # users-sykesm.conf); leave SOFTHSM2_CONF unset when there isn't one.
    SOFTHSM2_CONF="$HOME/.config/softhsm2/$(echo "${HOME#/}" | tr '[:upper:]/' '[:lower:]-').conf"
    if [[ -r "$SOFTHSM2_CONF" ]]; then
        export SOFTHSM2_CONF
    else
        unset SOFTHSM2_CONF
    fi
fi
