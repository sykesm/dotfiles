# vim: ft=sh

if [[ $OSTYPE == darwin* ]]; then
    flushdns() {
        sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder
    }
fi
