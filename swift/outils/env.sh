# Environnement Swift pour bash (Git Bash) : source swift/outils/env.sh
S="$LOCALAPPDATA/Programs/Swift"
export PATH="$S/Toolchains/6.4.3+Asserts/usr/bin:$S/Runtimes/6.4.3/usr/bin:$PATH"
export SDKROOT="$S/Platforms/6.4.3/Windows.platform/Developer/SDKs/Windows.sdk/"
